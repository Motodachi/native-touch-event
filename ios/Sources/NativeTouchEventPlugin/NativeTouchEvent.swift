import Foundation
import UIKit
import Capacitor

/**
 * Protocol for `TouchInterceptingView` to communicate raw `UITouch` events back
 * to its delegate (which will be `NativeTouchEvent`).
 */
@objc public protocol TouchInterceptingViewDelegate: AnyObject {
    func touchInterceptingView(_ view: TouchInterceptingView, didReceiveTouch touch: UITouch, ofType type: String)
}

/**
 * A private, transparent `UIView` subclass designed to be placed over a `UIWindow`.
 * It overrides standard touch handling methods (`touchesBegan`, `touchesMoved`, etc.)
 * to intercept all touch events occurring within its bounds.
 * Crucially, it calls `super` to ensure that touch events continue to propagate
 * down the responder chain to underlying views, allowing normal UI interaction.
 */
@objc public class TouchInterceptingView: UIView {
    
    weak var touchDelegate: TouchInterceptingViewDelegate?
    
    // Override initializer to ensure basic setup
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.commonInit()
    }
    
    private func commonInit() {
        self.backgroundColor = .clear
        self.isUserInteractionEnabled = true
    }

    override public func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        for touch in touches {
            touchDelegate?.touchInterceptingView(self, didReceiveTouch: touch, ofType: "start")
        }
    }

    override public func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        for touch in touches {
            touchDelegate?.touchInterceptingView(self, didReceiveTouch: touch, ofType: "move")
        }
    }

    override public func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        for touch in touches {
            touchDelegate?.touchInterceptingView(self, didReceiveTouch: touch, ofType: "end")
        }
    }

    override public func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        for touch in touches {
            touchDelegate?.touchInterceptingView(self, didReceiveTouch: touch, ofType: "cancel")
        }
    }
}

/**
 * The core implementation for Native Touch Event on iOS.
 * This class manages a `TouchInterceptingView` to capture native touch events,
 * converts them into a standardized format, and dispatches them to its delegate.
 */
@objc public class NativeTouchEvent: NSObject {

    weak var delegate: NativeTouchEventDelegate?
    private var observerView: TouchInterceptingView?
    private var targetWindow: UIWindow?

    deinit {
        // Ensure observer is detached when manager is deallocated
        detachObserver()
        CAPLog.print("NativeTouchEvent (Implementation): Deallocated.")
    }

    /**
     * Enables native touch event observation.
     * This method attempts to find the application's key window and attach
     * a `TouchInterceptingView` to it.
     */
    @objc public func enable(completion: @escaping (String?) -> Void) {
        CAPLog.print("NativeTouchEvent (Implementation): `enable()` called. Attempting to start touch observation...")
        
        // Ensure this operation is performed on the main thread as it involves UI
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                completion("Self is nil during enable")
                return
            }
            
            // Check if observer is already attached
            if self.observerView != nil {
                completion("Observer already attached")
                return
            }

            // Find the key window to attach the observer view
            guard let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) else {
                completion("Could not find key window to attach observer")
                return
            }

            self.targetWindow = window

            // Create and configure the intercepting view
            let view = TouchInterceptingView(frame: window.bounds)
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.touchDelegate = self

            // Add the view to the window.
            // It's important to add it on top so it receives touches first,
            // but `super.touches...` ensures propagation.
            window.addSubview(view)

            self.observerView = view
            CAPLog.print("NativeTouchEvent (Implementation): Successfully attached touch observer to key window.")
            completion(nil)
        }
    }

    /**
     * Disables native touch event observation.
     * This method removes the `TouchInterceptingView` from its superview.
     */
    @objc public func disable(completion: @escaping (String?) -> Void) {
        CAPLog.print("NativeTouchEvent (Implementation): `disable()` called. Attempting to stop touch observation...")
        
        // Ensure this operation is performed on the main thread as it involves UI
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                completion("Self is nil during disable")
                return
            }
            
            self.detachObserver() // Call internal detach method
            CAPLog.print("NativeTouchEvent (Implementation): Successfully detached touch observer.")
            completion(nil)
        }
    }
    
    /**
     * Detaches the `TouchInterceptingView` from the window and releases its references.
     */
    @objc private func detachObserver() {
        guard let view = observerView else {
            CAPLog.print("NativeTouchEvent (Implementation): No observer view to detach.")
            return
        }

        view.removeFromSuperview()
        self.observerView = nil
        self.targetWindow = nil
    }

    /**
     * Converts a raw `UITouch` object into the standardized `NativeTouchEventData` class format.
     *
     * @param touch The `UITouch` object received from the system.
     * @param type The string representation of the touch event type ("start", "move", "end", "cancel").
     * @return A `NativeTouchEventData` CLASS instance containing normalized touch information.
     */
    @objc private func convertToNativeTouchEventData(touch: UITouch, type: String) -> NativeTouchEventData {
        let location = touch.location(in: targetWindow ?? touch.window)

        // Handle optional numeric values by converting CGFloat to NSNumber?
        var pressure: NSNumber? = nil
        if #available(iOS 9.0, *), touch.force > 0 {
            pressure = NSNumber(value: Float(touch.force))
        }

        var radiusX: NSNumber? = nil
        if #available(iOS 8.0, *), touch.majorRadius > 0 {
            radiusX = NSNumber(value: Float(touch.majorRadius))
        }

        var radiusY: NSNumber? = nil
        if #available(iOS 8.0, *), touch.majorRadius > 0 {
            radiusY = NSNumber(value: Float(touch.majorRadius))
        }

        var rotationAngle: NSNumber? = nil
        if #available(iOS 9.0, *), let view = targetWindow ?? touch.window {
            rotationAngle = NSNumber(value: Float(touch.azimuthAngle(in: view)))
        }

        var force: NSNumber? = nil
        if #available(iOS 9.0, *), touch.force > 0 {
            force = NSNumber(value: Float(touch.force))
        }

        let eventData = NativeTouchEventData(
            x: location.x,
            y: location.y,
            type: type,
            timestamp: touch.timestamp * 1000,
            id: touch.hash,
            pressure: pressure,
            radiusX: radiusX,
            radiusY: radiusY,
            rotationAngle: rotationAngle,
            force: force
        )

        return eventData
    }
}

/**
 * Extends `NativeTouchEvent` to conform to `TouchInterceptingViewDelegate`,
 * allowing it to receive raw `UITouch` events from the `TouchInterceptingView`.
 */
extension NativeTouchEvent: TouchInterceptingViewDelegate {
    @objc public func touchInterceptingView(_ view: TouchInterceptingView, didReceiveTouch touch: UITouch, ofType type: String) {
        // Convert the raw UITouch into our standardized data format
        let eventData = convertToNativeTouchEventData(touch: touch, type: type)
        
        // Pass the standardized data to the NativeTouchPlugin via the delegate
        delegate?.nativeTouchEvent(self, didReceiveTouchEvent: eventData)
    }
}
