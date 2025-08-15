import Foundation

@objc public class NativeTouchEvent: NSObject {
    @objc public func echo(_ value: String) -> String {
        print(value)
        return value
    }
}
