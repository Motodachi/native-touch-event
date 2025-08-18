import Foundation

/**
 * Configuration options for touch event monitoring.
 */
@objc public class TouchEventConfig: NSObject {
    @objc public var listenToStart: Bool
    @objc public var listenToMove: Bool
    @objc public var listenToEnd: Bool
    @objc public var listenToCancel: Bool
    
    @objc public init(listenToStart: Bool = true, listenToMove: Bool = true, listenToEnd: Bool = true, listenToCancel: Bool = true) {
        self.listenToStart = listenToStart
        self.listenToMove = listenToMove
        self.listenToEnd = listenToEnd
        self.listenToCancel = listenToCancel
        super.init()
    }
}
