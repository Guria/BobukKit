import AppKit
import SwiftUI
import Testing
@testable import BobukUI

@MainActor @Suite(.serialized) struct FullRowDisclosureStyleTests {
    @Observable final class Model { var isExpanded = false }

    private struct Sample: View {
        @Bindable var model: Model
        var body: some View {
            DisclosureGroup("More colors", isExpanded: $model.isExpanded) {
                Color.clear.frame(height: 40)
            }
            .disclosureGroupStyle(.fullRow)
            .frame(width: 300)
            .frame(height: 100, alignment: .top)
        }
    }

    /// The chevron, the title and the empty end of the row all open and close the group; a click on
    /// the content does neither.
    @Test func everyPointOfTheHeaderRowTogglesTheGroup() {
        _ = NSApplication.shared
        let model = Model()
        let window = NSWindow(contentRect: NSRect(x: -30_000, y: -30_000, width: 300, height: 100),
                              styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        let host = ChromeWindow.hosting(Sample(model: model))
        window.contentView = host
        // Events reach only ordered-in windows; this one is outside every display and never key.
        window.orderFrontRegardless()
        host.layoutSubtreeIfNeeded()

        for x in [5.0, 50, 290] {
            click(window, at: CGPoint(x: x, y: 93))
            #expect(model.isExpanded, "a click at x=\(x) opens the group")
            host.layoutSubtreeIfNeeded()
            click(window, at: CGPoint(x: x, y: 60))
            #expect(model.isExpanded, "a click on the content keeps the group open")
            click(window, at: CGPoint(x: x, y: 93))
            #expect(!model.isExpanded, "a second click at x=\(x) closes the group")
            host.layoutSubtreeIfNeeded()
        }
        #expect(!window.isKeyWindow)
    }

    private func click(_ window: NSWindow, at point: CGPoint) {
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let event = NSEvent.mouseEvent(with: type, location: point, modifierFlags: [], timestamp: 0,
                                           windowNumber: window.windowNumber, context: nil, eventNumber: 0,
                                           clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0)!
            window.sendEvent(event)
        }
    }
}
