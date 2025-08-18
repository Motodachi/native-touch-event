import Foundation
import UIKit

/**
 * Mock Touch Class
 */
@objc public class MockTouch: UITouch {
    private var _location: CGPoint
    private var _timestamp: TimeInterval
    private var _hash: Int
    
    init(location: CGPoint, timestamp: TimeInterval) {
        self._location = location
        self._timestamp = timestamp
        self._hash = Int.random(in: 1...1000000)
        super.init()
    }
    
    var location: CGPoint {
        return _location
    }
    
    public override var timestamp: TimeInterval {
        return _timestamp
    }
    
    public override var hash: Int {
        return _hash
    }
    
    public override func location(in view: UIView?) -> CGPoint {
        return _location
    }
}
