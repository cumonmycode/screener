import SwiftUI

/// Edit Mac → Session: this Mac's overrides of the Settings defaults
/// (HostSessionSettings.swift). Each picker offers "Default (<current
/// default>)" or a specific value.
struct SessionOverridesSection: View {
    @Binding var overrides: SessionOverrides
    let macName: String

    @AppStorage(DisplayMode.defaultsKey) private var displayModeRaw = DisplayMode.default.rawValue
    @AppStorage(TouchInputMode.defaultsKey) private var touchModeRaw = TouchInputMode.default.rawValue
    @AppStorage(AudioPlayer.mutedDefaultsKey) private var audioMuted = false
    @AppStorage(ClipboardSyncMode.defaultsKey) private var clipboardModeRaw = ClipboardSyncMode.default.rawValue
    @AppStorage(PacingConfig.defaultsKey) private var smoothPlayback = false

    var body: some View {
        Section {
            Picker("Экран", selection: $overrides.displayMode) {
                Text(defaultLabel((DisplayMode(rawValue: displayModeRaw) ?? .default).title))
                    .tag(DisplayMode?.none)
                ForEach(DisplayMode.allCases) { Text($0.title).tag(DisplayMode?.some($0)) }
            }
            Picker("Режим касаний", selection: $overrides.touchMode) {
                Text(defaultLabel((TouchInputMode(rawValue: touchModeRaw) ?? .default).title))
                    .tag(TouchInputMode?.none)
                ForEach(TouchInputMode.allCases, id: \.self) { Text($0.title).tag(TouchInputMode?.some($0)) }
            }
            Picker("Звук", selection: $overrides.audioMuted) {
                Text(defaultLabel(Self.audioTitle(muted: audioMuted))).tag(Bool?.none)
                Text(Self.audioTitle(muted: false)).tag(Bool?.some(false))
                Text(Self.audioTitle(muted: true)).tag(Bool?.some(true))
            }
            Picker("Буфер обмена", selection: $overrides.clipboardMode) {
                Text(defaultLabel(Self.clipboardTitle(ClipboardSyncMode(rawValue: clipboardModeRaw) ?? .default)))
                    .tag(ClipboardSyncMode?.none)
                ForEach(ClipboardSyncMode.allCases, id: \.self) {
                    Text(Self.clipboardTitle($0)).tag(ClipboardSyncMode?.some($0))
                }
            }
            Picker("Плавное видео", selection: $overrides.smoothPlayback) {
                Text(defaultLabel(smoothPlayback ? "Вкл." : "Выкл.")).tag(Bool?.none)
                Text("Вкл.").tag(Bool?.some(true))
                Text("Выкл.").tag(Bool?.some(false))
            }
        } header: {
            Text("Сеанс")
        } footer: {
            Text("По умолчанию действуют общие настройки. Изменения из меню управления при подключении к "
                 + "\(macName) сохраняются только для этого компьютера.")
        }
    }

    private func defaultLabel(_ value: String) -> String { "По умолчанию (\(value))" }

    static func audioTitle(muted: Bool) -> String { muted ? "Выключен" : "Вкл." }

    static func clipboardTitle(_ mode: ClipboardSyncMode) -> String {
        switch mode {
        case .automatic: "Автоматически"
        case .manual: "Вручную"
        }
    }
}
