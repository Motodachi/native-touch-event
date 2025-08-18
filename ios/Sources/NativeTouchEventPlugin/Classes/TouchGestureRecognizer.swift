import Foundation
import UIKit

/**
 * Custom Touch Gesture Recognizer
 */
@objc public class TouchGestureRecognizer: UIGestureRecognizer {
    var touchType: String = "start"
    var timestamp: TimeInterval = 0
    weak var config: TouchEventConfig?
    
    public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Only process if we're listening to start events
        guard let config = config, config.listenToStart else {
            state = .failed
            return
        }
        
        touchType = "start"
        timestamp = touches.first?.timestamp ?? CACurrentMediaTime()
        state = .began
    }
    
    public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Only process if we're listening to move events
        guard let config = config, config.listenToMove else {
            state = .failed
            return
        }
        
        touchType = "move"
        timestamp = touches.first?.timestamp ?? CACurrentMediaTime()
        state = .changed
    }
    
    public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Only process if we're listening to end events
        guard let config = config, config.listenToEnd else {
            state = .failed
            return
        }
        
        touchType = "end"
        timestamp = touches.first?.timestamp ?? CACurrentMediaTime()
        state = .ended
    }
    
    public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Only process if we're listening to cancel events
        guard let config = config, config.listenToCancel else {
            state = .failed
            return
        }
        
        touchType = "cancel"
        timestamp = touches.first?.timestamp ?? CACurrentMediaTime()
        state = .cancelled
    }
}
