import Foundation
import Capacitor

/**
 * @public
 * Represents the data associated with a native touch event.
 * This Swift class mirrors the `NativeTouchEventData` interface defined
 * in the plugin's `definition.ts` file, ensuring type consistency
 * between native and JavaScript layers.
 */
@objc(NativeTouchEventData)
public class NativeTouchEventData: NSObject {
    @objc public var x: CGFloat
    @objc public var y: CGFloat
    @objc public var type: String
    @objc public var timestamp: TimeInterval
    @objc public var id: Int
    @objc public var pressure: NSNumber?
    @objc public var radiusX: NSNumber?
    @objc public var radiusY: NSNumber?
    @objc public var rotationAngle: NSNumber?
    @objc public var force: NSNumber?

    /**
     * Initializes a new NativeTouchEventData object.
     *
     * @param x The X-coordinate of the touch event.
     * @param y The Y-coordinate of the touch event.
     * @param type The type of touch event (e.g., "start", "move", "end", "cancel").
     * @param timestamp The timestamp of the event in milliseconds.
     * @param id A unique identifier for the touch point.
     * @param pressure The pressure applied for the touch (optional).
     * @param radiusX The radius of the touch area along the X-axis (optional).
     * @param radiusY The radius of the touch area along the Y-axis (optional).
     * @param rotationAngle The rotation angle of the touch ellipse (optional).
     * @param force The normalized force of the touch (optional).
     */
    @objc public init(x: CGFloat, y: CGFloat, type: String, timestamp: TimeInterval, id: Int,
                      pressure: NSNumber? = nil, radiusX: NSNumber? = nil, radiusY: NSNumber? = nil,
                      rotationAngle: NSNumber? = nil, force: NSNumber? = nil) {
        self.x = x
        self.y = y
        self.type = type
        self.timestamp = timestamp
        self.id = id
        self.pressure = pressure
        self.radiusX = radiusX
        self.radiusY = radiusY
        self.rotationAngle = rotationAngle
        self.force = force
        super.init() 
    }
}
