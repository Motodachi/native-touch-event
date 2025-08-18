import Foundation

/**
 * Defines the contract for the `NativeTouchEvent` implementation to communicate
 * detected touch events back to the `NativeTouchEventPlugin`.
 * The plugin will then use this data to `notifyListeners` to the JavaScript side.
 */
@objc public protocol NativeTouchEventDelegate: AnyObject {
    func nativeTouchEvent(_ nativeTouchEvent: NativeTouchEvent, didReceiveTouchEvent eventData: NativeTouchEventData)
}
