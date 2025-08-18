import Foundation
import UIKit

/**
 * Custom Touch Gesture Recognizer
 */
@objc public class TouchGestureRecognizer: UIGestureRecognizer {
    var touchType: String = "start"
    var timestamp: TimeInterval = 0
    
    public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchType = "start"
        timestamp = touches.first?.timestamp ?? CACurrentMediaTime()
        state = .began
    }
    
    public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchType = "move"
        timestamp = touches.first?.timestamp ?? CACurrentMediaTime()
        state = .changed
    }
    
    public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchType = "end"
        timestamp = touches.first?.timestamp ?? CACurrentMediaTime()
        state = .ended
    }
    
    public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchType = "cancel"
        timestamp = touches.first?.timestamp ?? CACurrentMediaTime()
        state = .cancelled
    }
}
