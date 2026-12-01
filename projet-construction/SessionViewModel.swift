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
            let database = try DatabaseQueue(path: directory.appendingPathComponent("projects.sqlite").path)
            var migrator = DatabaseMigrator()
            migrator.registerMigration("createProjects") { database in
                try database.create(table: "project") { table in
                    table.autoIncrementedPrimaryKey("id")
                    table.column("name", .text).notNull()
                }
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
}

