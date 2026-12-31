import SwiftData
import SwiftUI

/// Add / edit / connect form for a Mac (Task 18).
///   new        "+": type an address; Connect (and save it, if "Save to Hosts" is on)
///   discovered a Bonjour Mac: its address is looked up; Connect (and save)
///   edit       an existing saved host; Save
struct ConnectSheet: View {
    let connector: HostConnector
    /// The host being edited (edit mode only).
    var existing: SavedHost?
    @State private var editor: HostEditorModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var saveError: String?

    init(connector: HostConnector, editor: HostEditorModel, existing: SavedHost? = nil) {
        self.connector = connector
        self.existing = existing
        _editor = State(initialValue: editor)
    }

    private var model: SessionCoordinator { connector.model }

    var body: some View {
        NavigationStack {
            Form {
                Section("Mac") {
                    TextField("Имя", text: $editor.name, prompt: Text(editor.effectiveName))
                        .textInputAutocapitalization(.words)
                    if let service = editor.discoveredService {
                        LabeledContent("Адрес") {
                            if editor.trimmedHost.isEmpty {
                                if connector.isResolving { ProgressView() } else { Text(service.name + " (Bonjour)") }
                            } else {
                                Text(editor.trimmedHost).textSelection(.enabled)
                            }
                        }
                    } else {
                        TextField("Имя компьютера или IP-адрес", text: $editor.host)
                            .textContentType(.URL)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        TextField("Порт", text: $editor.port)
                            .keyboardType(.numberPad)
                    }
                }
                Section {
                    TextField("Имя пользователя", text: $editor.username)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Пароль", text: $editor.password)
                        .textContentType(.password)
                } header: {
                    Text("Учётная запись")
                } footer: {
                    if editor.isEditing || editor.saveToHosts {
                        Text("Пароль хранится только в Связке ключей этого iPad.")
                    }
                }
                if !editor.isEditing {
                    Section {
                        Toggle("Сохранить в списке", isOn: $editor.saveToHosts)
                    }
                } else {
                    SessionOverridesSection(overrides: $editor.overrides, macName: editor.effectiveName)
                    Section {
                        Toggle("Разрешить устаревший способ входа", isOn: $editor.allowLegacyAuth)
                    } header: {
                        Text("Безопасность")
                    } footer: {
                        Text("Только для Mac без поддержки современного способа входа. Злоумышленник в той же сети может "
                             + "выдать себя за этот Mac и узнать ваш пароль. Screener прервёт подключение, "
                             + "если ключ Mac отличается от сохранённого."
                             + (editor.hasPinnedIdentity ? "" : "\nScreener запомнит ключ Mac после "
                                + "первого успешного входа."))
                    }
                }
                statusSection
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отменить") {
                        Task { if connector.isBusy { await connector.cancel() } }
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if editor.isEditing {
                        Button("Сохранить") { save() }.disabled(!editor.canSave)
                    } else {
                        Button("Подключиться") { connect() }.disabled(!editor.canConnect || connector.isBusy)
                    }
                }
            }
            // On success the sheet closes and HostListView presents the
            // SessionView full-screen (it follows model.isSessionActive).
            .onChange(of: model.state) { _, new in
                if case .connected = new { dismiss() }
            }
            .task {
                if !connector.isBusy { connector.error = nil }   // not a previous attempt's
                // Show the Bonjour Mac's address up front.
                if let service = editor.discoveredService, editor.trimmedHost.isEmpty, !connector.isBusy {
                    if let r = try? await connector.resolve(service) {
                        editor.host = r.address
                        editor.port = String(r.port)
                    }
                }
            }
        }
    }

    private var title: String {
        switch editor.mode {
        case .new: "Подключение к Mac"
        case .edit: "Изменить Mac"
        case .discovered(let d): d.name
        }
    }

    @ViewBuilder private var statusSection: some View {
        Section {
            if connector.isResolving {
                HStack { ProgressView(); Text("Поиск Mac…") }
            } else if let error = saveError ?? connector.error {
                Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.red)
            } else if !editor.isEditing {
                switch model.state {
                case .connecting:
                    HStack { ProgressView(); Text("Подключение…") }
                case .failed(let message):
                    Label(message, systemImage: "exclamationmark.triangle").foregroundStyle(.red)
                    // The Mac asked for legacy sign-in: allowing it is a per-Mac
                    // choice made in Edit Mac, so offer to save it without connecting.
                    if model.legacyAuthRequested, editor.saveToHosts, editor.canSave {
                        Button("Сохранить без подключения") { saveWithoutConnecting() }
                    }
                default:
                    EmptyView()
                }
            }
        }
    }

    /// Edit mode's "Save". A password left as typed (not yet verified) is
    /// tested with a connect before it's written to the Keychain, so a
    /// mistyped password never overwrites a working one — the old stored
    /// password is kept until a connect with the new one succeeds. Other
    /// field edits (name, address, username) save immediately either way.
    private func save() {
        guard let existing else { return }
        saveError = nil
        if editor.passwordChanged, !editor.password.isEmpty, editor.canConnect {
            let editor = editor, connector = connector, context = context
            Task {
                // The edited host's pin and legacy setting (as being saved) apply.
                let policy = AuthPolicy(pinnedKeySHA256: existing.pinnedKeySHA256,
                                        allowLegacy: editor.allowLegacyAuth)
                let r = await connector.connect(host: editor.trimmedHost, port: editor.portValue ?? 5900,
                                                username: editor.username, password: editor.password,
                                                authPolicy: policy, savedHostID: existing.id)
                do {
                    try editor.save(existing: existing, context: context, passwords: connector.passwords,
                                    persistPassword: r.connected)
                } catch {
                    Log.hosts.error("save host failed: \(error)")
                    saveError = "Не удалось сохранить этот Mac."
                    return
                }
                if r.connected {
                    connector.markConnected(existing, resolvedAddress: r.resolvedAddress, username: editor.username,
                                            rememberPassword: nil, context: context)
                    dismiss()
                } else {
                    saveError = connector.error ?? "Не удалось подключиться с этим паролем. Прежний пароль сохранён."
                }
            }
        } else {
            do {
                try editor.save(existing: existing, context: context, passwords: connector.passwords)
                dismiss()
            } catch {
                Log.hosts.error("save host failed: \(error)")
                saveError = "Не удалось сохранить этот Mac."
            }
        }
    }

    /// After a "Mac asked for legacy sign-in" failure: keep the Mac (without
    /// its unverified password) so legacy sign-in can be allowed in Edit Mac.
    private func saveWithoutConnecting() {
        do {
            _ = try editor.save(context: context, passwords: connector.passwords, persistPassword: false)
            Task { await connector.cancel() }
            dismiss()
        } catch {
            Log.hosts.error("save host failed: \(error)")
            saveError = "Не удалось сохранить этот Mac."
        }
    }

    /// "+" / discovered mode's "Connect". The host (and, if typed, its
    /// password) is saved to Hosts only after the connect actually succeeds —
    /// a mistyped password must never land in the Keychain, and a failed
    /// attempt leaves no host entry behind at all.
    private func connect() {
        guard let port = editor.portValue else { return }
        saveError = nil
        let editor = editor, connector = connector, context = context
        Task {
            // A Bonjour Mac is resolved to its IPv4 (usually already done when
            // the sheet opened) before it's saved; that literal is what connects.
            if let s = editor.discoveredService, editor.trimmedHost.isEmpty {
                do {
                    let r = try await connector.resolve(s)
                    editor.host = r.address
                    editor.port = String(r.port)
                } catch {
                    connector.error = (error as? LocalizedError)?.errorDescription ?? "Не удалось найти \(s.name)."
                    return
                }
            }
            let r = await connector.connect(host: editor.trimmedHost, port: editor.portValue ?? port,
                                            username: editor.username, password: editor.password)
            guard r.connected else { return }
            do {
                if let saved = try editor.save(context: context, passwords: connector.passwords) {
                    connector.markConnected(saved, resolvedAddress: r.resolvedAddress, rememberPassword: nil, context: context)
                }
            } catch {
                Log.hosts.error("save host failed: \(error)")
                saveError = "Не удалось сохранить этот Mac."
            }
        }
    }
}

/// Asks for the password of a saved host that has none in the Keychain.
struct PasswordPromptView: View {
    let host: SavedHost
    /// (username, password, remember)
    let onConnect: (String, String, Bool) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var username: String
    @State private var password = ""
    @State private var remember = true

    init(host: SavedHost, onConnect: @escaping (String, String, Bool) -> Void) {
        self.host = host
        self.onConnect = onConnect
        _username = State(initialValue: host.username)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Имя пользователя", text: $username)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Пароль", text: $password)
                        .textContentType(.password)
                        .onSubmit(go)
                } header: {
                    Text(host.displayAddress)
                }
                Section {
                    Toggle("Запомнить пароль", isOn: $remember)
                } footer: {
                    Text("После успешного подключения пароль сохранится в Связке ключей этого iPad.")
                }
            }
            .navigationTitle(host.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отменить") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Подключиться", action: go).disabled(username.isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func go() {
        guard !username.isEmpty else { return }
        onConnect(username, password, remember)
        dismiss()
    }
}
