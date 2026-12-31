// Settings (the gear in the host list toolbar): the session defaults the
// control menu also changes during a session, plus a few app-wide ones.
// Everything is @AppStorage (keys: ScreenerSettings and the owning types).
//
// The main screen holds the everyday choices (touch mode, pointer and scroll
// speeds, scroll direction, visual feedback, display, session behaviour);
// Advanced (AdvancedSettingsView) holds fine-tuning — the tap-to-click and
// touch-and-hold delays — and diagnostics (Keyboard Tester, Share Log).
import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage(ScreenerSettings.visualFeedbackKey) private var visualFeedback = ScreenerSettings.visualFeedbackDefault
    @AppStorage(PacingConfig.defaultsKey) private var smoothPlayback = false
    @AppStorage(TouchInputMode.defaultsKey) private var touchModeRaw = TouchInputMode.default.rawValue
    @AppStorage(DisplayMode.defaultsKey) private var displayModeRaw = DisplayMode.default.rawValue
    @AppStorage(ClipboardSyncMode.defaultsKey) private var clipboardModeRaw = ClipboardSyncMode.default.rawValue
    @AppStorage(AudioPlayer.mutedDefaultsKey) private var audioMuted = false
    @AppStorage(ScreenerSettings.scrollSpeedKey) private var scrollSpeed = ScreenerSettings.scrollSpeedDefault
    @AppStorage(ScreenerSettings.keepAwakeKey) private var keepAwake = ScreenerSettings.keepAwakeDefault
    @AppStorage(ScrollDirection.defaultsKey) private var scrollDirectionRaw = ScrollDirection.default.rawValue
    @AppStorage(PointerScaling.pointerSpeedKey) private var pointerSpeed = PointerScaling.defaultSpeed
    @AppStorage(PointerScaling.touchPointerSpeedKey) private var touchPointerSpeed = PointerScaling.defaultSpeed
    @AppStorage(ResumeOnLaunch.enabledKey) private var reconnectOnLaunch = ResumeOnLaunch.enabledDefault
    @AppStorage(ScreenerSettings.pipAutoStartKey) private var pipAutoStart = ScreenerSettings.pipAutoStartDefault
    @AppStorage(ScreenerSettings.swipeToScrollKey) private var swipeToScroll = true
    @AppStorage(ScreenerSettings.quickKeyboardKey) private var quickKeyboard = true
    @AppStorage(ScreenerSettings.autoKeyboardKey) private var autoKeyboard = false
    @AppStorage(ScreenerSettings.fitKeyboardKey) private var fitKeyboard = true
    @AppStorage(ScreenerSettings.editKeysKey) private var editKeys = true
    @State private var showAcknowledgements = false
    @State private var showHelp = false

    private var displayMode: DisplayMode { DisplayMode(rawValue: displayModeRaw) ?? .default }

    private var autoClipboard: Binding<Bool> {
        Binding {
            (ClipboardSyncMode(rawValue: clipboardModeRaw) ?? .default) == .automatic
        } set: { on in
            clipboardModeRaw = (on ? ClipboardSyncMode.automatic : .manual).rawValue
        }
    }

    /// A 0.25×–3× speed slider (PointerScaling.speedRange) with its value.
    private func speedSlider(_ title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            LabeledContent(title) {
                Text(String(format: "%.2g×", value.wrappedValue)).monospacedDigit()
            }
            Slider(value: value, in: PointerScaling.speedRange) {
                Text(title)
            } minimumValueLabel: {
                Image(systemName: "tortoise").accessibilityLabel("Медленнее")
            } maximumValueLabel: {
                Image(systemName: "hare").accessibilityLabel("Быстрее")
            }
            .accessibilityValue(String(format: "В %.2g раза", value.wrappedValue))
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Режим касаний", selection: $touchModeRaw) {
                        ForEach(TouchInputMode.allCases, id: \.self) { mode in
                            Text(mode.title).tag(mode.rawValue)
                        }
                    }
                    if touchModeRaw == TouchInputMode.direct.rawValue {
                        Toggle("Прокрутка одним пальцем", isOn: $swipeToScroll)
                    } else {
                        speedSlider("Скорость в режиме трекпада", value: $touchPointerSpeed)
                    }
                    speedSlider("Скорость указателя", value: $pointerSpeed)
                    VStack(alignment: .leading, spacing: 6) {
                        LabeledContent("Скорость прокрутки") {
                            Text(String(format: "%.1f×", scrollSpeed)).monospacedDigit()
                        }
                        Slider(value: $scrollSpeed, in: ScreenerSettings.scrollSpeedRange) {
                            Text("Скорость прокрутки")
                        } minimumValueLabel: {
                            Image(systemName: "tortoise").accessibilityLabel("Медленнее")
                        } maximumValueLabel: {
                            Image(systemName: "hare").accessibilityLabel("Быстрее")
                        }
                        .accessibilityValue(String(format: "В %.1f раза", scrollSpeed))
                    }
                    Picker("Направление прокрутки", selection: $scrollDirectionRaw) {
                        ForEach(ScrollDirection.allCases, id: \.self) { d in
                            Text(d.title).tag(d.rawValue)
                        }
                    }
                    Toggle("Показывать касания", isOn: $visualFeedback)
                } header: {
                    Text("Ввод")
                } footer: {
                    Text("«Трекпад» перемещает указатель движением пальца. «Касание» ставит его прямо под палец. Mac получает события мыши и прокрутки. "
                         + "Если включена прокрутка одним пальцем, для перетаскивания сначала удерживайте объект. "
                         + "Скорость указателя относится к мыши и внешнему трекпаду в полноэкранном режиме. "
                         + "Естественная прокрутка повторяет поведение iPad.")
                }

                Section {
                    Toggle("Быстрый вызов клавиатуры", isOn: $quickKeyboard)
                    Toggle("Открывать при подключении", isOn: $autoKeyboard)
                    Toggle("Вписывать экран над клавиатурой", isOn: $fitKeyboard)
                    Toggle("Команды редактирования", isOn: $editKeys)
                } header: {
                    Text("Экранная клавиатура")
                } footer: {
                    Text("Кнопка внизу экрана открывает клавиатуру. Смахните по ряду клавиш влево, чтобы увидеть все команды. Они используют буфер обмена Mac. Язык ввода меняется на клавиатуре iPad.")
                }

                Section {
                    Picker("Экран", selection: $displayModeRaw) {
                        ForEach(DisplayMode.allCases) { mode in
                            Text(mode.title).tag(mode.rawValue)
                        }
                    }
                    Toggle("Плавное видео", isOn: $smoothPlayback)
                } header: {
                    Text("Экран")
                } footer: {
                    Text(displayMode.detail + " Плавное видео выравнивает интервалы между кадрами ценой небольшой задержки. Изменение "
                         + "вступит в силу при следующем подключении.")
                }

                Section {
                    Toggle("Общий буфер обмена", isOn: autoClipboard)
                    Toggle("Выключить звук", isOn: $audioMuted)
                    Toggle("Не гасить экран", isOn: $keepAwake)
                    Toggle("Открывать последний Mac при запуске", isOn: $reconnectOnLaunch)
                    Toggle("Картинка в картинке при выходе", isOn: $pipAutoStart)
                } header: {
                    Text("Сеанс")
                } footer: {
                    Text("Общий буфер обмена синхронизирует текст между iPad и Mac. iPadOS может запросить разрешение на вставку. "
                         + "Скрытые данные из менеджера паролей не передаются. Текст с Mac остаётся на этом iPad. "
                         + "Для автоматического подключения сохраните пароль. "
                         + "«Картинка в картинке» сохраняет изображение Mac в плавающем окне при смене приложения. "
                         + "Если функция выключена, сеанс завершится и возобновится при возврате.")
                }

                Section {
                    NavigationLink("Дополнительно") { AdvancedSettingsView() }
                    Button("Справка") { showHelp = true }
                    Button("Благодарности и лицензии") { showAcknowledgements = true }
                } footer: {
                    Text("Эти настройки можно изменить для каждого Mac в разделе «Изменить Mac → Сеанс». "
                         + "Изменения из меню управления сохраняются для текущего Mac.")
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Готово") { dismiss() } }
            }
            .sheet(isPresented: $showAcknowledgements) { AcknowledgementsView() }
            .sheet(isPresented: $showHelp) { HelpView() }
        }
    }
}

/// Settings → Advanced: gesture timing and diagnostics.
struct AdvancedSettingsView: View {
    @AppStorage(TapClickDelay.defaultsKey) private var tapDelayRaw = TapClickDelay.default.rawValue
    @AppStorage(HoldDragDelay.defaultsKey) private var holdDelayRaw = HoldDragDelay.default.rawValue
    @AppStorage(InputPreferences.keyboardTesterKey) private var keyboardTester = false

    var body: some View {
        Form {
            Section {
                Picker("Задержка щелчка", selection: $tapDelayRaw) {
                    ForEach(TapClickDelay.allCases, id: \.self) { d in
                        Text(d.title).tag(d.rawValue)
                    }
                }
                Picker("Задержка перетаскивания", selection: $holdDelayRaw) {
                    ForEach(HoldDragDelay.allCases, id: \.self) { d in
                        Text(d.title).tag(d.rawValue)
                    }
                }
            } header: {
                Text("Жесты")
            } footer: {
                Text("Задержка щелчка даёт время распознать двойное касание или перетаскивание. "
                     + "Задержка перетаскивания определяет, как долго удерживать один, два или три пальца "
                     + "до появления синего, красного или зелёного кольца для левой, правой или средней кнопки. "
                     + "Короткая — 0,3 с, обычная — 0,45 с, долгая — 0,6 с.")
            }

            Section {
                Toggle("Проверка клавиатуры", isOn: $keyboardTester)
                ShareLogButton()
            } header: {
                Text("Диагностика")
            } footer: {
                Text("Проверка клавиатуры показывает последние нажатия физических клавиш во время сеанса. "
                     + "В журнале для диагностики имена и адреса скрыты.")
            }
        }
        .navigationTitle("Дополнительно")
        .navigationBarTitleDisplayMode(.inline)
    }
}
