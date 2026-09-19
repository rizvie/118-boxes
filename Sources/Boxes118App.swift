import SwiftUI
import SwiftData

@main
struct Boxes118App: App {
    @AppStorage("soundOn") private var soundOn = true
    @AppStorage("speechOn") private var speechOn = true
    @AppStorage("hasSeenIntro") private var hasSeenIntro = false

    /// One container shared by every scene. On the Mac, Settings is a separate
    /// window, and giving it its own container would open a second context on
    /// the same store: "Reset progress" would then not reach the home screen.
    private let container: ModelContainer = {
        do {
            return try ModelContainer(for: ElementStat.self)
        } catch {
            fatalError("Could not open the progress store: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .intro(isPresented: !hasSeenIntro) {
                    IntroView { hasSeenIntro = true }
                }
                #if os(macOS)
                // Never so narrow that the quiz answers wrap or the art squashes.
                .frame(minWidth: 560, minHeight: 680)
                // The Mac counterpart of UIUserInterfaceStyle: Light in project.yml.
                // The palette is fixed, so dark-mode controls would sit on cream.
                .preferredColorScheme(.light)
                // Let the cream run up under the title bar, and drop the window
                // title: the home screen already says 118 Boxes in large type.
                .toolbarBackground(.hidden, for: .windowToolbar)
                .hidingWindowTitle()
                #endif
                .onAppear {
                    SoundEngine.shared.enabled = soundOn
                    Speaker.shared.enabled = speechOn
                }
                .onChange(of: soundOn) { _, on in SoundEngine.shared.enabled = on }
                .onChange(of: speechOn) { _, on in Speaker.shared.enabled = on }
        }
        .modelContainer(container)
        #if os(macOS)
        // Wide enough for all 18 columns of the table without scrolling.
        .defaultSize(width: 920, height: 820)
        .commands {
            // One window is plenty for a child's quiz, and a second one showing
            // the same progress would only confuse.
            CommandGroup(replacing: .newItem) { }
        }
        #endif

        #if os(macOS)
        // The standard Mac place for settings: the app menu, and Command-comma.
        Settings {
            SettingsView()
                .preferredColorScheme(.light)
        }
        .modelContainer(container)
        #endif
    }
}

private extension View {
    #if os(macOS)
    /// Removing the title needs macOS 15. On 14 it stays, which is harmless.
    @ViewBuilder
    func hidingWindowTitle() -> some View {
        if #available(macOS 15.0, *) {
            toolbar(removing: .title)
        } else {
            self
        }
    }
    #endif

    /// Once, on first launch. On iOS a full-screen cover rather than a sheet so
    /// it cannot be swiped away before it is read. The Mac has no full-screen
    /// cover, so there it is a sheet with dismissal switched off instead.
    @ViewBuilder
    func intro<Intro: View>(isPresented: Bool, @ViewBuilder content: @escaping () -> Intro) -> some View {
        #if os(macOS)
        sheet(isPresented: .constant(isPresented)) {
            content()
                .frame(width: 520, height: 620)
                .interactiveDismissDisabled()
        }
        #else
        fullScreenCover(isPresented: .constant(isPresented), content: content)
        #endif
    }
}
