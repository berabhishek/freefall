import AppKit
import Testing
@testable import FreefallClient

@MainActor @Test func stopPillStaysReachableThenResumesFollowing() {
    let model = BuddyModel()
    model.set(state: .listening)
    let start = model.pose.pointer
    let tip = model.pose.tip
    let pill = CGRect(x: tip.x + 13 - 55, y: tip.y + 13 + 22 + 15 - 13, width: 110, height: 26)
    model.pillRect = pill
    let now = BuddyModel.now
    var heldTip = tip
    for frame in 1...70 {
        let fraction = min(1, CGFloat(frame) / 35)
        let point = CGPoint(x: start.x + (pill.maxX - 13 - start.x) * fraction,
                            y: start.y + (pill.midY - start.y) * fraction)
        model.advance(pointer: point, now: now + Double(frame) / 60)
        if frame == 4 { heldTip = model.pose.tip }
    }
    #expect(abs(heldTip.x - tip.x) < 1 && abs(heldTip.y - tip.y) < 1)
    #expect(model.pose.tip == heldTip)
    #expect(pill.contains(model.pose.pointer))
    model.advance(pointer: CGPoint(x: pill.maxX + 50, y: pill.midY), now: now + 1.2)
    #expect(model.pose.tip.x > heldTip.x)
}

@MainActor @Test func overlayAcceptsFirstClickWhileAnotherAppIsActive() {
    let model = BuddyModel()
    model.set(state: .listening)
    let root = OverlayRootView(model: model, origin: .zero, size: CGSize(width: 900, height: 600))
    let host = FirstClickHostingView(rootView: root)
    #expect(host.acceptsFirstMouse(for: nil))
}
