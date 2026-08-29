import SwiftUI

/// First-launch setup intentionally asks only for information that makes an
/// emergency escalation useful. Medical details remain optional in Profile.
public struct EmergencySetupView: View {
    @ObservedObject private var profileStore = ProfileStore.shared
    @ObservedObject private var contactsStore = ContactsStore.shared

    @State private var fullName = ""
    @State private var contactName = ""
    @State private var relationship = "Family"
    @State private var phoneNumber = ""

    public init() {}

    private var canContinue: Bool {
        !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !contactName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        Image(systemName: "cross.case.fill")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.red)
                        Text("Set up Sahaay")
                            .font(.system(size: 30, weight: .black, design: .rounded))
                        Text("Add the minimum information needed to identify you and contact someone you trust during an emergency.")
                            .font(.system(size: 16, design: .rounded))
                            .foregroundColor(.secondary)
                    }

                    setupSection(title: "ABOUT YOU") {
                        TextField("Your full name", text: $fullName)
                            .textContentType(.name)
                            .autocorrectionDisabled()
                    }

                    setupSection(title: "PRIMARY TRUSTED CONTACT") {
                        TextField("Name", text: $contactName)
                            .textContentType(.name)
                        TextField("Relationship (e.g. Parent, Partner)", text: $relationship)
                        TextField("Phone number with country code", text: $phoneNumber)
                            .textContentType(.telephoneNumber)
                            .keyboardType(.phonePad)
                    }

                    Text("You can add medical details and more trusted contacts later in your Emergency Profile. Sahaay keeps this information on your device.")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(.secondary)

                    Button(action: completeSetup) {
                        Text("CONTINUE TO SAHAAY")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .background(Color.red)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(!canContinue)
                    .opacity(canContinue ? 1 : 0.45)
                }
                .padding(24)
            }
            .interactiveDismissDisabled()
        }
    }

    private func setupSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundColor(.secondary)
            VStack(spacing: 0) { content() }
                .textFieldStyle(.roundedBorder)
        }
    }

    private func completeSetup() {
        profileStore.profile.fullName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        contactsStore.addContact(
            TrustedContact(
                name: contactName.trimmingCharacters(in: .whitespacesAndNewlines),
                relationship: relationship.trimmingCharacters(in: .whitespacesAndNewlines),
                phoneNumber: phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines),
                isPrimary: true
            )
        )
        HapticManager.shared.confirmation()
    }
}
