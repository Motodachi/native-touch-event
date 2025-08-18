import Foundation
import UIKit
import Capacitor

/**
 * The core implementation for Native Touch Event on iOS.
 * This class manages touch event monitoring by adding gesture recognizers
 * directly to the window to capture native touch events without interfering
 * with UI interaction.
 */
@objc public class NativeTouchEvent: NSObject {

    weak var delegate: NativeTouchEventDelegate?
    private var targetWindow: UIWindow?
    private var gestureRecognizer: TouchGestureRecognizer?
    private var config: TouchEventConfig = TouchEventConfig()

    deinit {
        // Ensure gesture recognizer is removed when manager is deallocated
        removeGestureRecognizer()
    }

    /**
     * Enables native touch event observation.
     * This method adds a gesture recognizer directly to the provided window.
     */
    @objc public func enable(window: UIWindow?, config: TouchEventConfig? = nil, completion: @escaping (String?) -> Void) {
        // Store the configuration
        if let config = config {
            self.config = config
        }
        
        // Ensure this operation is performed on the main thread as it involves UI
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                CAPLog.print("NativeTouchEvent (Implementation): Self is nil during enable")
                completion("Self is nil during enable")
                return
            }
            
            // Check if gesture recognizer is already attached
            if self.gestureRecognizer != nil {
                CAPLog.print("NativeTouchEvent (Implementation): Gesture recognizer already attached")
                completion("Gesture recognizer already attached")
                return
            }

            // Use the provided window
            guard let targetWindow = window else {
                CAPLog.print("NativeTouchEvent (Implementation): No window provided")
                completion("No window provided")
                return
            }

            self.targetWindow = targetWindow
            
            // Create and configure the gesture recognizer
            let gesture = TouchGestureRecognizer(target: self, action: #selector(handleGesture(_:)))
            gesture.delegate = self
            gesture.cancelsTouchesInView = false
            gesture.delaysTouchesBegan = false
            gesture.delaysTouchesEnded = false

            // Add the gesture recognizer to the window
            targetWindow.addGestureRecognizer(gesture)
            self.gestureRecognizer = gesture

            CAPLog.print("NativeTouchEvent (Implementation): Enabled with config - start: \(self.config.listenToStart), move: \(self.config.listenToMove), end: \(self.config.listenToEnd), cancel: \(self.config.listenToCancel)")

            completion(nil)
        }
    }

    /**
     * Disables native touch event observation.
     * This method removes the gesture recognizer from the window.
     */
    @objc public func disable(completion: @escaping (String?) -> Void) {
        // Ensure this operation is performed on the main thread as it involves UI
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                CAPLog.print("NativeTouchEvent (Implementation): Self is nil during disable")
                completion("Self is nil during disable")
                return
            }
            
            self.removeGestureRecognizer()
            
            CAPLog.print("NativeTouchEvent (Implementation): Disabled")
            
            completion(nil)
        }
    }
    
    /**
     * Removes the gesture recognizer from the window and releases its references.
     */
    @objc private func removeGestureRecognizer() {
        guard let gesture = gestureRecognizer, let window = targetWindow else {
            CAPLog.print("NativeTouchEvent (Implementation): No gesture recognizer to remove.")
            return
        }

        window.removeGestureRecognizer(gesture)
        self.gestureRecognizer = nil
        self.targetWindow = nil
    }
    
    /**
     * Handles gesture events from the gesture recognizer.
     */
    @objc private func handleGesture(_ gesture: TouchGestureRecognizer) {
        let location = gesture.location(in: gesture.view)
        let type = gesture.touchType

        guard (type == "start" && self.config.listenToStart) ||
              (type == "move" && self.config.listenToMove) ||
              (type == "end" && self.config.listenToEnd) ||
              (type == "cancel" && self.config.listenToCancel)
        else {
            return
        }
        
        // Create a mock touch for our delegate
        let mockTouch = MockTouch(location: location, timestamp: gesture.timestamp)
        
        // Convert the mock touch into our standardized data format
        let eventData = convertToNativeTouchEventData(touch: mockTouch, type: type)
        
        // Pass the standardized data to the NativeTouchPlugin via the delegate
        delegate?.nativeTouchEvent(self, didReceiveTouchEvent: eventData)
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

extension NativeTouchEvent: UIGestureRecognizerDelegate {
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        return true
    }
}
