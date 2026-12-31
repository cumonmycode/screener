// Help: how to set up the Mac, use the gestures and keyboard, reach it away
// from home, what Screener does for privacy, and the usual things to check
// when a connection won't come up. Opened from Settings and from the empty
// host list (HostsEmptyState).
import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showCoach = false

    var body: some View {
        NavigationStack {
            Form {
                setupSection
                gesturesSection
                keyboardSection
                awaySection
                privacySection
                troubleshootingSection
            }
            .navigationTitle("Справка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Готово") { dismiss() } }
            }
        }
        .fullScreenCover(isPresented: $showCoach) {
            GestureCoachOverlay { showCoach = false }
                .background(Color.black.opacity(0.001))
        }
    }

    private var setupSection: some View {
        Section("Настройка Mac") {
            helpRow("1. Включите общий экран",
                    "На Mac откройте **Системные настройки › Основные › Общий доступ** и включите **Общий экран**.")
            helpRow("2. Высокая производительность",
                    "На Mac с чипом Apple приложение автоматически использует режим высокой производительности "
                    + "для лучшего качества изображения и минимальной задержки.")
            helpRow("3. Одна сеть Wi-Fi",
                    "Подключите iPad к той же сети Wi-Fi, что и Mac. Компьютер появится автоматически.")
        }
    }

    private var gesturesSection: some View {
        Section("Жесты") {
            VStack(alignment: .leading, spacing: 6) {
                Text(LocalizedStringKey("Касания позволяют щёлкать, перетаскивать, прокручивать и менять масштаб. "
                     + "Выберите **Трекпад** или **Касание** в настройках ввода. Коснитесь одним пальцем для левого щелчка, "
                     + "двумя — для правого, тремя — для среднего. В режиме «Касание» можно включить прокрутку одним пальцем. "
                     + "Для перетаскивания удерживайте один, два или три пальца до появления **синего**, "
                     + "**красного** или **зелёного** кольца. Смахните тремя пальцами вбок для смены рабочего стола, вверх для "
                     + "Mission Control, вниз для просмотра окон приложения."))
                    .font(.subheadline)
                Button("Показать обучение жестам") { showCoach = true }
                    .buttonStyle(.bordered)
                    .padding(.top, 4)
            }
            .padding(.vertical, 2)
        }
    }

    private var keyboardSection: some View {
        Section("Клавиатура") {
            helpRow("Дополнительный ряд клавиш", "Нажмите кнопку клавиатуры внизу экрана или в меню управления. Над клавиатурой доступны Esc, Tab, стрелки "
                    + "и команды редактирования. Прокрутите ряд вбок, чтобы увидеть остальные кнопки.")
            helpRow("Фиксация модификаторов", "Нажмите ⌘, ⌥, ⌃ или ⇧ в меню управления, затем нужную клавишу. "
                    + "Двойное нажатие фиксирует модификатор до следующего касания.")
            helpRow("Открытие меню управления", "Нажмите **⌘⌥M** на внешней клавиатуре или коснитесь плавающей кнопки.")
            helpRow("Сочетания клавиш iPadOS", "Некоторые сочетания, например ⌘Пробел и ⌘Tab, обрабатывает сама iPadOS. "
                    + "Чтобы отправить их на Mac, выберите «Команды Mac» в меню управления.")
        }
    }

    private var awaySection: some View {
        Section("Вне дома") {
            helpRow("Используйте VPN", "Screener находит компьютеры через Bonjour только в локальной сети. "
                    + "Для удалённого доступа установите **Tailscale** или другой VPN на Mac "
                    + "и iPad. Добавьте Mac вручную по его имени или IP-адресу в сети Tailscale. "
                    + "Поиск Bonjour за пределами локальной сети недоступен.")
            helpRow("Скорость сети", "Для лучшего качества нужна быстрая сеть с низкой задержкой. При работе через VPN, "
                    + "мобильную или медленную сеть чёткость может снизиться, а задержка — вырасти.")
        }
    }

    private var privacySection: some View {
        Section("Конфиденциальность и безопасность") {
            helpRow("Пароли", "Пароли хранятся только в Связке ключей iPad.")
            helpRow("Ключ Mac", "При первом успешном входе Screener запоминает ключ Mac. "
                    + "При смене ключа приложение остановится до отправки пароля и попросит подтвердить, "
                    + "что это действительно ваш Mac.")
            helpRow("Устаревший способ входа", "На старых Mac без поддержки обычного входа откройте «Изменить Mac» "
                    + "и включите «Разрешить устаревший способ входа» для этого компьютера.")
            helpRow("Буфер обмена", "Общий буфер обмена синхронизирует скопированный текст между устройствами. "
                    + "Данные, помеченные менеджером паролей как скрытые или временные, автоматически не передаются. "
                    + "Текст с Mac остаётся на этом iPad.")
            helpRow("Прямое подключение", "Screener подключается к Mac по вашей сети или VPN "
                    + "без промежуточного сервера.")
        }
    }

    private var troubleshootingSection: some View {
        Section("Устранение неполадок") {
            helpRow("Компьютеры не найдены", "Разрешите Screener доступ к **локальной сети** в настройках iPadOS "
                    + "и убедитесь, что на Mac включён общий экран.")
            helpRow("Отказ в подключении", "Проверьте общий экран на Mac, имя пользователя и пароль. "
                    + "При неверном пароле Screener запросит его снова.")
            helpRow("Подключение зависло", "Брандмауэр может блокировать порт общего экрана Mac или трафик UDP "
                    + "для передачи видео. Если раньше соединение работало, проверьте настройки маршрутизатора "
                    + "и брандмауэра.")
        }
    }

    private func helpRow(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline.weight(.semibold))
            Text(LocalizedStringKey(body)).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

#if DEBUG
#Preview {
    HelpView()
}
#endif
