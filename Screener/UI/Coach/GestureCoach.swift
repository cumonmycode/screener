// First-run gesture coach: what each finger gesture does, for the touch mode
// currently selected (TouchInputMode). Shown once automatically on the first
// session that reaches its first picture (SessionView, "coach.seen"), and
// reopened any time from the floating menu's "?" tile or the Help screen's
// Gestures section.
//
// Pure data here (GestureCoach.cards); GestureCoachView draws and animates
// the cards.
import Foundation

/// One gesture, as a card: an icon (animated per `kind`), what it does, and
/// a short instruction.
struct CoachCard: Identifiable, Equatable {
    let id: String
    let systemImage: String
    let title: String
    let subtitle: String
    let kind: CoachAnimationKind
}

/// How a card's icon animates (GestureCoachView); static under Reduce Motion.
enum CoachAnimationKind: Equatable {
    case moveTrackpad
    case moveDirect
    case tap
    case twoFingerTap
    case drag
    case longPress
    case scroll
    /// Three-finger swipe (side to side).
    case swipe
    case pinch
    case shake
    case menu
}

enum GestureCoach {
    /// UserDefaults key: the coach has been shown once (set when it's first
    /// presented, whether or not it was dismissed). Gated by
    /// `markSeenIfFirstTime`, not read/written directly, so "shown once ever
    /// per install" holds regardless of how many times SessionView itself is
    /// torn down and recreated (a reconnect, a display-mode resize that
    /// restarts the stream, Picture in Picture restoring, the card→session
    /// zoom transition, an iPhone/iPad layout swap, or a second window/Mac) —
    /// every one of those re-reads live from UserDefaults instead of trusting
    /// a value a View's own @State captured earlier.
    static let seenKey = "coach.seen"

    /// Atomically checks and marks "seen": returns `true` — meaning "present
    /// the automatic coach now" — at most once per install. The first caller
    /// to ask (across any number of reconnects, resizes, or SessionView
    /// instances, in this run or a past one) wins; every later caller gets
    /// `false`. A plain `UserDefaults` read-then-write, not `@AppStorage`'s
    /// View-bound cache, so the check is always against the live value.
    @discardableResult
    static func markSeenIfFirstTime(defaults: UserDefaults = .standard) -> Bool {
        guard !defaults.bool(forKey: seenKey) else { return false }
        defaults.set(true, forKey: seenKey)
        return true
    }

    /// The cards for the touch mode currently in effect.
    static func cards(for mode: TouchInputMode) -> [CoachCard] {
        switch mode {
        case .trackpad: trackpadCards
        case .direct: directCards
        }
    }

    static let trackpadCards: [CoachCard] = [
        CoachCard(id: "move", systemImage: "hand.point.up.left.fill",
                  title: "Перемещение указателя", subtitle: "Ведите пальцем по экрану, как по трекпаду.",
                  kind: .moveTrackpad),
        CoachCard(id: "click", systemImage: "hand.tap.fill",
                  title: "Щелчок", subtitle: "Коснитесь экрана одним пальцем для левого щелчка, двумя — для правого, "
                     + "тремя — для среднего.",
                  kind: .tap),
        CoachCard(id: "drag", systemImage: "hand.draw.fill",
                  title: "Перетаскивание", subtitle: "Удерживайте палец до появления синего кольца и ведите по экрану. "
                     + "Два пальца (красный) — правая кнопка, три (зелёный) — средняя.",
                  kind: .longPress),
        CoachCard(id: "scrollZoom", systemImage: "hand.draw",
                  title: "Прокрутка и масштаб", subtitle: "Для прокрутки проведите двумя пальцами. Сведите или разведите их для изменения масштаба. "
                     + "Дважды коснитесь двумя пальцами для сброса.",
                  kind: .pinch),
        CoachCard(id: "swipe", systemImage: "hand.raised.fingers.spread.fill",
                  title: "Рабочие столы", subtitle: "Смахните тремя пальцами вбок для смены рабочего стола, "
                     + "вверх для Mission Control, вниз для просмотра окон приложения.",
                  kind: .swipe),
        CoachCard(id: "menu", systemImage: "circle.grid.2x2.fill",
                  title: "Меню управления", subtitle: "Нажмите плавающую кнопку или ⌘⌥M. "
                     + "Встряхните iPad, чтобы найти указатель.",
                  kind: .menu),
    ]

    static let directCards: [CoachCard] = [
        CoachCard(id: "move", systemImage: "hand.point.up.left",
                  title: "Касание", subtitle: "Коснитесь нужного места, чтобы переместить указатель и щёлкнуть.",
                  kind: .moveDirect),
        CoachCard(id: "rightClick", systemImage: "hand.tap",
                  title: "Правая и средняя кнопки", subtitle: "Коснитесь двумя пальцами для правого щелчка, "
                     + "тремя — для среднего.",
                  kind: .twoFingerTap),
        CoachCard(id: "drag", systemImage: "hand.draw.fill",
                  title: "Перетаскивание", subtitle: "Удерживайте палец до появления кольца и ведите по экрану. "
                     + "Синее кольцо — левая кнопка, красное (два пальца) — правая, зелёное (три) — средняя.",
                  kind: .drag),
        CoachCard(id: "scrollZoom", systemImage: "hand.draw",
                  title: "Прокрутка и масштаб", subtitle: "Для прокрутки проведите двумя пальцами. Сведите или разведите их для изменения масштаба. "
                     + "Дважды коснитесь двумя пальцами для сброса.",
                  kind: .pinch),
        CoachCard(id: "swipe", systemImage: "hand.raised.fingers.spread.fill",
                  title: "Рабочие столы", subtitle: "Смахните тремя пальцами вбок для смены рабочего стола, "
                     + "вверх для Mission Control, вниз для просмотра окон приложения.",
                  kind: .swipe),
        CoachCard(id: "menu", systemImage: "circle.grid.2x2.fill",
                  title: "Меню управления", subtitle: "Нажмите плавающую кнопку или ⌘⌥M. "
                     + "Встряхните iPad, чтобы найти указатель.",
                  kind: .menu),
    ]
}
