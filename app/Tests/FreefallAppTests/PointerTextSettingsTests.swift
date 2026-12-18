import Foundation
import FreefallCore
import Testing
@testable import FreefallApp

@MainActor @Test func pointerTextPreferenceSurvivesMinimalViewAndRelaunch() throws {
    let suite = "ai.freefall.pointer-text-tests"
    let store = try #require(UserDefaults(suiteName: suite))
    store.removePersistentDomain(forName: suite)
    defer { store.removePersistentDomain(forName: suite) }
    let state = AppState(store: store)
    state.minimalView = true
    #expect(state.overlay.model.pinTextToPointer)
    state.pinTextToPointer = false
    #expect(!state.overlay.model.pinTextToPointer)
    let restored = AppState(store: store)
    #expect(restored.minimalView)
    #expect(!restored.overlay.model.pinTextToPointer)
}

@MainActor @Test func dismissPointerTextWithEscapeOrSavedKeyWithoutASession() throws {
    let suite = "ai.freefall.dismiss-\(UUID())"
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let extra = Shortcut(keyCode: 49, modifiers: [])
    let escape = Shortcut(keyCode: Shortcut.escapeKeyCode, modifiers: [])
    let initial = AppState(store: defaults)
    initial.dismissPointerShortcut = extra
    let state = AppState(store: defaults)
    let model = state.overlay.model
    model.say("Reply")
    state.dismissPointerText(for: Shortcut(keyCode: 49, modifiers: [.cmd]))
    #expect(model.bubble != nil)
    state.dismissPointerText(for: extra)
    #expect(model.bubble == nil)
    model.transcript("Next")
    state.dismissPointerText(for: escape)
    #expect(model.bubble == nil)
    state.dismissPointerShortcut = nil
    #expect(AppState(store: defaults).dismissPointerShortcut == nil)
    state.pinTextToPointer = false
    model.say("Unpinned")
    state.dismissPointerText(for: extra)
    #expect(model.bubble != nil)
    state.dismissPointerText(for: escape)
    #expect(model.bubble == nil)
}
