import Foundation
import GRDB
import Observation

private enum ProjectCreationError: LocalizedError {
    case invalidName
    case duplicateName

    var errorDescription: String? {
        switch self {
        case .invalidName:
            return "Le nom du projet doit contenir au moins une lettre."
        case .duplicateName:
            return "Un projet porte déjà ce nom."
        }
    }
}

private enum JournalError: LocalizedError {
    case unsavedProject

    var errorDescription: String? {
        switch self {
        case .unsavedProject:
            return "Le projet doit être enregistré avant de gérer ses journaux."
        }
    }
}

@Observable
class SessionViewModel {
    private(set) var projects: [Project] = []
    var errorMessage: String?
    private var database: DatabaseQueue?

    init() {
        do {
            let directory = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            ).appendingPathComponent(Bundle.main.bundleIdentifier ?? "projet-construction", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            var configuration = Configuration()
            configuration.busyMode = .timeout(5)
            let database = try DatabaseQueue(
                path: directory.appendingPathComponent("projects.sqlite").path,
                configuration: configuration
            )
            var migrator = DatabaseMigrator()
            migrator.registerMigration("createProjects") { database in
                try database.create(table: "project") { table in
                    table.autoIncrementedPrimaryKey("id")
                    table.column("name", .text).notNull()
                }
            }
            migrator.registerMigration("createCompaniesAndSpecialties") { database in
                try database.create(table: "company") { table in
                    table.autoIncrementedPrimaryKey("id")
                    table.column("name", .text).notNull()
                    table.column("email", .text)
                    table.column("address", .text)
                    table.column("phoneNumber", .text)
                }
                try database.create(table: "specialty") { table in
                    table.autoIncrementedPrimaryKey("id")
                    table.column("name", .text).notNull().unique()
                }
                try database.create(table: "companySpecialty") { table in
                    table.column("companyId", .integer)
                        .notNull()
                        .references("company", onDelete: .cascade)
                    table.column("specialtyId", .integer)
                        .notNull()
                        .references("specialty", onDelete: .cascade)
                    table.primaryKey(["companyId", "specialtyId"])
                }
                try database.create(
                    index: "companySpecialty_specialtyId",
                    on: "companySpecialty",
                    columns: ["specialtyId"]
                )
            }
            migrator.registerMigration("createCompanyPresences") { database in
                try database.create(table: "companyPresence") { table in
                    table.autoIncrementedPrimaryKey("id")
                    table.column("companyId", .integer)
                        .notNull()
                        .references("company", onDelete: .cascade)
                    table.column("projectId", .integer)
                        .notNull()
                        .references("project", onDelete: .cascade)
                    table.column("workforce", .integer).notNull()
                    table.column("workDescription", .text)
                }
                try database.create(
                    index: "companyPresence_companyId",
                    on: "companyPresence",
                    columns: ["companyId"]
                )
                try database.create(
                    index: "companyPresence_projectId",
                    on: "companyPresence",
                    columns: ["projectId"]
                )
            }
            migrator.registerMigration("createJournals") { database in
                try database.create(table: "journal") { table in
                    table.autoIncrementedPrimaryKey("id")
                    table.column("projectId", .integer)
                        .notNull()
                        .references("project", onDelete: .cascade)
                    table.column("date", .datetime).notNull()
                    table.column("meteo", .text).notNull()
                }
                try database.create(
                    index: "journal_projectId",
                    on: "journal",
                    columns: ["projectId"]
                )
            }
            try migrator.migrate(database)
            projects = try database.read { database in
                try Project.fetchAll(database)
            }
            self.database = database
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    func CreateProject(title: String) async throws {
        let name = title.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard name.unicodeScalars.contains(where: { CharacterSet.letters.contains($0) }) else {
            throw ProjectCreationError.invalidName
        }
        guard let database else {
            throw NSError(domain: "SessionViewModel", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "La base de données n'est pas disponible."
            ])
        }
        let updatedProjects = try await database.write { database in
            let existingProjects = try Project.fetchAll(database)
            guard !existingProjects.contains(where: {
                $0.name.split(whereSeparator: \.isWhitespace).joined(separator: " ") == name
            }) else {
                throw ProjectCreationError.duplicateName
            }
            try Project(id: nil, name: name).insert(database)
            return try Project.fetchAll(database)
        }
        projects = updatedProjects
    }

    @MainActor
    func addJournal(_ journal: Journal, for project: Project) async throws {
        guard let projectId = project.id else {
            throw JournalError.unsavedProject
        }
        guard let database else {
            throw NSError(domain: "SessionViewModel", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "La base de données n'est pas disponible."
            ])
        }
        try await database.write { database in
            try JournalRecord(
                id: nil,
                projectId: projectId,
                date: journal.date,
                weather: journal.weather
            ).insert(database)
        }
    }

    @MainActor
    func getJournals(for project: Project) async throws -> [Journal] {
        guard let projectId = project.id else {
            throw JournalError.unsavedProject
        }
        guard let database else {
            throw NSError(domain: "SessionViewModel", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "La base de données n'est pas disponible."
            ])
        }
        return try await database.read { database in
            try JournalRecord
                .filter(Column("projectId") == projectId)
                .order(Column("date").desc, Column("id").desc)
                .fetchAll(database)
                .map { Journal(date: $0.date, weather: $0.weather) }
        }
    }

    @MainActor
    func getTodayJournalStatus(for project: Project) async throws -> JournalStatus {
        let today = Date()
        let calendar = Calendar.current
        let journals = try await getJournals(for: project)
        return journals.contains { calendar.isDate($0.date, inSameDayAs: today) } ? .draft : .missing
    }

    @MainActor
    func getOrCreateTodayJournal(for project: Project) async throws -> Journal {
        guard let projectId = project.id else {
            throw JournalError.unsavedProject
        }
        guard let database else {
            throw NSError(domain: "SessionViewModel", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "La base de données n'est pas disponible."
            ])
        }
        let calendar = Calendar.current
        return try await database.write { database in
            let today = Date()
            let records = try JournalRecord
                .filter(Column("projectId") == projectId)
                .order(Column("date").desc, Column("id").desc)
                .fetchAll(database)
            if let record = records.first(where: { calendar.isDate($0.date, inSameDayAs: today) }) {
                return Journal(date: record.date, weather: record.weather)
            }

            let journal = Journal(
                date: today,
                weather: Meteo(temperature: nil, windSpeed: nil, precipitation: nil)
            )
            let record = try JournalRecord(
                id: nil,
                projectId: projectId,
                date: journal.date,
                weather: journal.weather
            ).insertAndFetch(database)
            return Journal(date: record.date, weather: record.weather)
        }
    }
}
