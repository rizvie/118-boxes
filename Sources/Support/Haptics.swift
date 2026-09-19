#if os(iOS)
import UIKit
#endif

/// Feedback for taps and answers. The sound plays everywhere; the haptic half
/// only exists on iPhone and iPad, since a Mac has nothing to vibrate.
@MainActor
enum Haptics {
    static func tap() {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
        SoundEngine.shared.tap()
    }
    static func right() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
        SoundEngine.shared.right()
    }
    static func wrong() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        #endif
        SoundEngine.shared.wrong()
    }
    static func finish() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
        SoundEngine.shared.finish()
    }
}
