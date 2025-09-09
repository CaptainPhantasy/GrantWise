import SwiftUI

struct NewProposalView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var organizationName = ""
    @State private var selectedGrant: Grant?
    @State private var showGrantPicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Proposal Details") {
                    TextField("Proposal Title", text: $title)
                    TextField("Organization Name", text: $organizationName)
                }
                
                Section("Grant Information") {
                    Button("Select Grant") {
                        showGrantPicker = true
                    }
                    .foregroundColor(.blue)
                    
                    if let grant = selectedGrant {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(grant.title)
                                .font(.headline)
                            Text(grant.organization)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("Deadline: \(grant.deadline.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }
            .navigationTitle("New Proposal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createProposal()
                    }
                    .disabled(title.isEmpty || organizationName.isEmpty || selectedGrant == nil)
                }
            }
        }
        .sheet(isPresented: $showGrantPicker) {
            GrantPickerView(selectedGrant: $selectedGrant)
        }
    }
    
    private func createProposal() {
        // Create new proposal logic here
        dismiss()
    }
}

struct GrantPickerView: View {
    @Binding var selectedGrant: Grant?
    @Environment(\.dismiss) private var dismiss
    @State private var grants: [Grant] = []
    
    var body: some View {
        NavigationStack {
            List(grants, id: \.id) { grant in
                VStack(alignment: .leading, spacing: 4) {
                    Text(grant.title)
                        .font(.headline)
                    Text(grant.organization)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Amount: \(grant.amount.displayString)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedGrant = grant
                    dismiss()
                }
            }
            .navigationTitle("Select Grant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadMockGrants()
        }
    }
    
    private func loadMockGrants() {
        grants = [
            Grant(
                title: "Community Health Initiative",
                organization: "Health Foundation",
                amount: GrantAmount(min: 50000, max: 100000, average: 75000),
                deadline: Date().addingTimeInterval(60*60*24*30),
                category: .health,
                description: "Supporting community health programs",
                applicationURL: "https://example.com/apply"
            ),
            Grant(
                title: "Youth Education Program",
                organization: "Education First",
                amount: GrantAmount(min: 25000, max: 50000, average: 37500),
                deadline: Date().addingTimeInterval(60*60*24*45),
                category: .education,
                description: "Funding for youth education initiatives",
                applicationURL: "https://example.com/apply"
            )
        ]
    }
}

#Preview {
    NewProposalView()
}
