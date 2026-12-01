//
//  NewProject.swift
//  projet-construction
//
//  Created by Julien on 2026-12-01.
//

import SwiftUI

struct NewProject: View {
    let session: SessionViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var projectTitle = ""
    @State private var isCreating = false
    @State private var errorMessage: String?
    @FocusState private var isTitleFocused: Bool

    var body: some View {
        VStack {
            Text("Nouveau projet")
                .bold()
                .font(.largeTitle)

            TextField("Titre du projet", text: $projectTitle)
                .focused($isTitleFocused)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .padding(.horizontal)
                .submitLabel(.done)
                .onSubmit {
                    isTitleFocused = false
                }
                .disabled(isCreating)

            if isCreating {
                ProgressView()
            } else {
                Button("Créer") {
                    isCreating = true
                    isTitleFocused = false
                    Task {
                        do {
                            try await session.CreateProject(title: projectTitle)
                            dismiss()
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                        isCreating = false
                    }
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.roundedRectangle(radius: 12))
                .tint(.blue)
            }
        }
        .navigationBarBackButtonHidden(isCreating)
        .alert("Impossible de créer le projet", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
        .onAppear {
            isTitleFocused = true
        }
    }
}

#Preview {
    NewProject(session: SessionViewModel())
}
