import SwiftUI

struct EditPlanView: View {
    let plan: LaundryPlan
    @ObservedObject var plans: PlanViewModel

    @State private var selectedCity: String
    @State private var selectedDate: Date
    @State private var note: String
    @State private var isCompleted: Bool
    @State private var isVisible = true
    @Environment(\.dismiss) private var dismiss

    init(plan: LaundryPlan, plans: PlanViewModel) {
        self.plan = plan
        self.plans = plans
        _selectedCity = State(initialValue: plan.city)
        _selectedDate = State(initialValue: LaundryPlan.date(from: plan.date) ?? Date())
        _note = State(initialValue: plan.note)
        _isCompleted = State(initialValue: plan.isCompleted)
    }

    private var formattedDate: String {
        LaundryPlan.string(from: selectedDate)
    }

    private var hasChanges: Bool {
        selectedCity != plan.city
            || formattedDate != plan.date
            || note.trimmingCharacters(in: .whitespacesAndNewlines) != plan.note
            || isCompleted != plan.isCompleted
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("City") {
                    Picker("City", selection: $selectedCity) {
                        ForEach(City.cities) { city in
                            Text(city.name).tag(city.name)
                        }
                    }
                    .disabled(plans.isSaving)
                }

                Section("Laundry date") {
                    DatePicker(
                        "Date",
                        selection: $selectedDate,
                        displayedComponents: .date
                    )
                    .disabled(plans.isSaving)
                }

                Section("Optional note") {
                    TextField("For example, bedsheets and towels", text: $note, axis: .vertical)
                        .lineLimit(3...5)
                        .disabled(plans.isSaving)
                }

                Section("Status") {
                    Toggle("Completed", isOn: $isCompleted)
                        .disabled(plans.isSaving)
                }

                if let errorMessage = plans.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                if plans.isSaving {
                    Section {
                        ProgressView("Saving changes…")
                        Text("If offline, saving may wait until you reconnect. Cancel closes this form but cannot cancel a submitted write.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button {
                        Task {
                            let updated = await plans.updatePlan(
                                plan,
                                city: selectedCity,
                                date: formattedDate,
                                note: note,
                                isCompleted: isCompleted
                            )
                            if updated && isVisible {
                                dismiss()
                            }
                        }
                    } label: {
                        Label(plans.isSaving ? "Saving changes…" : "Save changes", systemImage: "checkmark")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(plans.isLoading || !hasChanges)
                }
            }
            .navigationTitle("Edit Plan")
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden)
            .background(Color.blue.opacity(0.06))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isVisible = false
                        dismiss()
                    }
                }
            }
            .onAppear {
                isVisible = true
                plans.errorMessage = nil
            }
            .onDisappear {
                isVisible = false
            }
        }
    }
}
