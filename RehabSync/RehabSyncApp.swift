import SwiftUI

@main
struct RehabSyncApp: App {
    init() {
        ExerciseViewModel().seedIfNeeded()
        BluetoothViewModel().seedIfNeeded()
        NoteViewModel().seedIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            Home()
        }
    }
}
