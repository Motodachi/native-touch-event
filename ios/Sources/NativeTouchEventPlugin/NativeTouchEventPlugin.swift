import Foundation
import Capacitor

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
        let configData = call.getObject("config") ?? [:]
        
        let listenToStart = configData["listenToStart"] as? Bool ?? true
        let listenToMove = configData["listenToMove"] as? Bool ?? true
        let listenToEnd = configData["listenToEnd"] as? Bool ?? true
        let listenToCancel = configData["listenToCancel"] as? Bool ?? true
        
        let config = TouchEventConfig(
            listenToStart: listenToStart,
            listenToMove: listenToMove,
            listenToEnd: listenToEnd,
            listenToCancel: listenToCancel
        )
        
        guard let impl = implementation else {
            CAPLog.print("NativeTouchEventPlugin: Implementation is nil, cannot enable")
            call.reject("Plugin implementation not initialized")
            return
        }
        
        DispatchQueue.main.async {
            guard let bridge = self.bridge, let webView = bridge.webView, let window = webView.window else {
                CAPLog.print("NativeTouchEventPlugin: Could not get bridge window")
                call.reject("Could not get bridge window")
                return
            }
            
            impl.enable(window: window, config: config, completion: { error in
                if let error = error {
                    CAPLog.print("NativeTouchEventPlugin (Implementation): Error enabling - \(error)")
                    call.reject(error)
                    return
                }
                CAPLog.print("NativeTouchEventPlugin: Successfully enabled touch detection")
                call.resolve()
            })
        }
    }

    @objc func disable(_ call: CAPPluginCall) {
        guard let impl = implementation else {
            CAPLog.print("NativeTouchEventPlugin: Implementation is nil, cannot disable")
            call.reject("Plugin implementation not initialized")
            return
        }

        impl.disable(completion: { error in
            if let error = error {
                CAPLog.print("NativeTouchEventPlugin (Implementation): Error disabling - \(error)")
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
    }
}
