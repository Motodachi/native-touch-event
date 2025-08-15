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

/**
 * Defines the contract for the `NativeTouchEvent` implementation to communicate
 * detected touch events back to the `NativeTouchEventPlugin`.
 * The plugin will then use this data to `notifyListeners` to the JavaScript side.
 */
@objc public protocol NativeTouchEventDelegate: AnyObject {
    func nativeTouchEvent(_ nativeTouchEvent: NativeTouchEvent, didReceiveTouchEvent eventData: NativeTouchEventData)
}

/**
 * Please read the Capacitor iOS Plugin Development Guide
 * here: https://capacitorjs.com/docs/plugins/ios
 */
@objc(NativeTouchEventPlugin)
public class NativeTouchEventPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "NativeTouchEventPlugin"
    public let jsName = "NativeTouchEvent"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "enable", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "disable", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "addListener", returnType: CAPPluginReturnCallback),
        CAPPluginMethod(name: "removeAllListeners", returnType: CAPPluginReturnNone)
    ]
    private var implementation: NativeTouchEvent?

    override public func load() {
        self.implementation = NativeTouchEvent()
        self.implementation?.delegate = self
    }

    @objc func enable(_ call: CAPPluginCall) {
        CAPLog.print("NativeTouchEventPlugin: `enable` command received from JS.")
        implementation?.enable(completion: { error in
            if let error = error {
                CAPLog.print("NativeTouchEventPlugin (Implementation):", error)
                call.reject(error)
                return
            }
            call.resolve()
        })
    }

    @objc func disable(_ call: CAPPluginCall) {
        CAPLog.print("NativeTouchEventPlugin: `disable` command received from JS.")
        implementation?.disable(completion: { error in
            if let error = error {
                CAPLog.print("NativeTouchEventPlugin (Implementation):", error)
                call.reject(error)
                return
            }
            call.resolve()
        })
    }
}

/**
 * Extends `NativeTouchEventPlugin` to conform to `NativeTouchEventDelegate`,
 * allowing it to receive callbacks from the `NativeTouchEvent` implementation.
 */
extension NativeTouchEventPlugin: NativeTouchEventDelegate {
    // Callback when NativeTouchEvent reports a new touch event
    @objc public func nativeTouchEvent(_ nativeTouchEvent: NativeTouchEvent, didReceiveTouchEvent eventData: NativeTouchEventData) {
        // Transform the Swift struct into a [String: Any] dictionary for JavaScript
        let jsData: [String: Any] = [
            "x": eventData.x,
            "y": eventData.y,
            "type": eventData.type,
            "timestamp": eventData.timestamp,
            "id": eventData.id,
            "pressure": eventData.pressure as Any,
            "radiusX": eventData.radiusX as Any,
            "radiusY": eventData.radiusY as Any,
            "rotationAngle": eventData.rotationAngle as Any,
            "force": eventData.force as Any
        ]
        
        // Emit the 'touch' event to all registered JavaScript listeners
        // The event name 'touch' must match what `addListener` expects in JS.
        self.notifyListeners("touch", data: jsData)
        CAPLog.print("NativeTouchEventPlugin: Emitted 'touch' event to JS.")
    }
}
