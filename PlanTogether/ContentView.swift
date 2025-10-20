//
//  ContentView.swift
//  PlanTogether
//
//  Created by Nick Gordon on 10/18/25.
//


/*
 get interests
 get
 */

import SwiftUI
import Foundation
import Observation

import FoundationModels

@Generable
struct UserInterests: Identifiable, Hashable {
    let id = UUID()
    @Guide(description: "Name of Place")
    var name: String
    @Guide(description: "Full Address of Place")
    var address: String
    @Guide(description: "Detailed Information of Place")
    var detailedInformation: String
    @Guide(description: "Cost of Place with $ being budget friendly and $$$ being expensive")
    var costRange: String
}




struct ContentView: View {
    @State private var interestInput: String = ""
    @State private var isGenerating: Bool = false
    @State private var generatedIdeas: [UserInterests] = []
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
              
                VStack(alignment: .leading, spacing: 8) {
                    Text("What are you into?")
                        .font(.headline)
                    TextField("e.g. coffee, live music, biking", text: $interestInput)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                }

                Button {
                    Task {
                       try await generatePlans()
                    }
                } label: {
                    HStack {
                        if isGenerating { ProgressView() }
                        Text(isGenerating ? "Generating…" : "Generate Date Ideas")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            //    .disabled(isGenerating || interestInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
             

          
                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Results
                Group {
                    if generatedIdeas.isEmpty {
                        ContentUnavailableView(
                            "No ideas yet",
                            systemImage: "sparkles",
                            description: Text("Type one or more interests and tap Generate.")
                        )
                    } else {
                        List {
                            Section("Date Ideas") {
                                ForEach(generatedIdeas, id: \.self) { idea in
                                    VStack(alignment: .leading) {
                                            Text(idea.name)
                                            Text(idea.address)
                                            Text(idea.costRange)
                                        }
                                    
                                    .listRowSeparator(.visible)
                                }
                            }
                        }
                        .listStyle(.insetGrouped)
                    }
                }
                .animation(.default, value: generatedIdeas)

                Spacer(minLength: 0)
            }
            .padding()
            .navigationTitle("PlanTogether")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !generatedIdeas.isEmpty {
                        Button("Clear") { generatedIdeas.removeAll() }
                            .disabled(isGenerating)
                    }
                }
            }
        }
    }

    func generatePlans() async throws  {
        print("starting recommendations")
            let instructions = "Act as a Detroit-based date and experience planner. Recommend creative ideas for things to do in Detroit, whether solo or with another person. Include a variety of options—restaurants, museums, parks, seasonal events, and offbeat local experiences. Each suggestion should include a short description and why it’s worth checking out."
            let session = LanguageModelSession(instructions: instructions)
        
            let placeInfo = try await session.respond(
                to: "Please suggest a date or event idea in the Metro Detroit area thats not already listed in \(generatedIdeas)",
                generating: UserInterests.self
            )
        print(" this places are \(placeInfo.content)")
        generatedIdeas.append(placeInfo.content)
            
    }

    
}

#Preview {
    ContentView()
}


