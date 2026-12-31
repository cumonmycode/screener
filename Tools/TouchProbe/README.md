# Проверка сенсорного ввода на Mac

TouchProbe — отдельная диагностическая программа для macOS 27. Она создаёт виртуальный экран с пятью контактами через CoreHID и выводит в консоль `NSScreen.touchCapabilities` до и после подключения. Программа не получает данные по сети и не генерирует касания.

Для запуска требуется [право HID Virtual Device](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.hid.virtual.device), одобренное Apple для отдельного идентификатора приложения Mac. Оно не нужно для сборки клиента iPad.

1. В корневом Local.xcconfig задайте DEVELOPMENT_TEAM и TOUCH_PROBE_BUNDLE_ID.
2. Запустите `xcodegen generate` в каталоге Tools/TouchProbe и откройте TouchProbe.xcodeproj.
3. Запустите программу на Mac в Xcode и сравните значения в консоли. Бит 0 означает поддержку нескольких контактов.

Само создание HID-устройства не доказывает, что AppKit сопоставит его с дисплеем. Для подтверждения нужны испытания с двумя контактами в NSGestureRecognizer, включая отмену и отрыв каждого пальца. Пока эти проверки не пройдены, Screener использует события указателя и прокрутки.
