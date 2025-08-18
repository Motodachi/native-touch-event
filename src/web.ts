import { WebPlugin } from '@capacitor/core';

import type { NativeTouchEventPlugin, NativeTouchEventData, TouchEventConfig } from './definitions';

export class NativeTouchEventWeb extends WebPlugin implements NativeTouchEventPlugin {
  private _isListening = false;
  private _touchStartListener: ((this: Window, ev: TouchEvent) => any) | null = null;
  private _touchMoveListener: ((this: Window, ev: TouchEvent) => any) | null = null;
  private _touchEndListener: ((this: Window, ev: TouchEvent) => any) | null = null;
  private _touchCancelListener: ((this: Window, ev: TouchEvent) => any) | null = null;
  private _config: TouchEventConfig = {
    listenToStart: true,
    listenToMove: true,
    listenToEnd: true,
    listenToCancel: true
  };

  constructor() {
    super();
  }

  /**
   * Enables the plugin to start listening for and emitting native-like touch events
   * on the web using standard browser TouchEvents.
   */
  async enable(options?: { config: TouchEventConfig }): Promise<void> {
    if (this._isListening) {
      console.log('NativeTouchWeb: Already listening for touch events.');
      return;
    }

    this._config = options?.config ?? {
      listenToStart: true,
      listenToMove: true,
      listenToEnd: true,
      listenToCancel: true
    };

    // Bind event handlers to maintain 'this' context
    this._touchStartListener = this._handleTouchStart.bind(this);
    this._touchMoveListener = this._handleTouchMove.bind(this);
    this._touchEndListener = this._handleTouchEnd.bind(this);
    this._touchCancelListener = this._handleTouchCancel.bind(this);

    // Add event listeners to the window. Using { passive: true } for performance,
    // indicating that the listener won't call preventDefault().
    if (this._config.listenToStart) {
      window.addEventListener('touchstart', this._touchStartListener, { passive: true });
    }
    if (this._config.listenToMove) {
      window.addEventListener('touchmove', this._touchMoveListener, { passive: true });
    }
    if (this._config.listenToEnd) {
      window.addEventListener('touchend', this._touchEndListener, { passive: true });
    }
    if (this._config.listenToCancel) {
      window.addEventListener('touchcancel', this._touchCancelListener, { passive: true });
    }

    this._isListening = true;
    console.log('NativeTouchWeb: Enabled touch event listening.');
  }

  /**
   * Disables the plugin from listening for touch events on the web.
   */
  async disable(): Promise<void> {
    if (!this._isListening) {
      console.log('NativeTouchWeb: Not currently listening for touch events.');
      return;
    }

    // Remove all previously added event listeners
    if (this._touchStartListener) {
      window.removeEventListener('touchstart', this._touchStartListener);
    }
    if (this._touchMoveListener) {
      window.removeEventListener('touchmove', this._touchMoveListener);
    }
    if (this._touchEndListener) {
      window.removeEventListener('touchend', this._touchEndListener);
    }
    if (this._touchCancelListener) {
      window.removeEventListener('touchcancel', this._touchCancelListener);
    }

    // Clear references to listeners
    this._touchStartListener = null;
    this._touchMoveListener = null;
    this._touchEndListener = null;
    this._touchCancelListener = null;

    this._isListening = false;
    console.log('NativeTouchWeb: Disabled touch event listening.');
  }

  /**
   * Handler for 'touchstart' browser events.
   * Processes each touch and notifies Capacitor listeners.
   */
  private _handleTouchStart(event: TouchEvent): void {
    console.log('NativeTouchWeb: Start detected', event);
    // For 'start' and 'move', `event.touches` contains all active touches.
    this._processTouches(event.touches, 'start', event.timeStamp);
  }

  /**
   * Handler for 'touchmove' browser events.
   * Processes each touch and notifies Capacitor listeners.
   */
  private _handleTouchMove(event: TouchEvent): void {
    console.log('NativeTouchWeb: Move detected', event);
    this._processTouches(event.touches, 'move', event.timeStamp);
  }

  /**
   * Handler for 'touchend' browser events.
   * Processes each touch that ended and notifies Capacitor listeners.
   */
  private _handleTouchEnd(event: TouchEvent): void {
    console.log('NativeTouchWeb: End detected', event);
    // For 'end' and 'cancel', `event.changedTouches` contains only the touches that have changed state.
    this._processTouches(event.changedTouches, 'end', event.timeStamp);
  }

  /**
   * Handler for 'touchcancel' browser events.
   * Processes each touch that was cancelled and notifies Capacitor listeners.
   */
  private _handleTouchCancel(event: TouchEvent): void {
    console.log('NativeTouchWeb: Cancel detected', event);
    this._processTouches(event.changedTouches, 'cancel', event.timeStamp);
  }

  /**
   * Helper function to convert browser Touch objects into NativeTouchEventData
   * and then notify all registered Capacitor listeners.
   */
  private _processTouches(
    touches: TouchList,
    type: 'start' | 'move' | 'end' | 'cancel',
    timestamp: DOMHighResTimeStamp
  ): void {
    for (let i = 0; i < touches.length; i++) {
      const touch = touches[i];
      const nativeEventData: NativeTouchEventData = {
        x: touch.clientX, // X-coordinate relative to the viewport
        y: touch.clientY, // Y-coordinate relative to the viewport
        type: type,
        timestamp: Math.floor(timestamp), // Convert to milliseconds (Capacitor prefers integers)
        id: touch.identifier, // Unique ID for the touch point
        // Optional properties. Browser support for these might vary,
        // and they are often specific to advanced hardware capabilities.
        pressure: touch.force || undefined, // Standard browser 'force' property for pressure
        radiusX: touch.radiusX || undefined,
        radiusY: touch.radiusY || undefined,
        rotationAngle: touch.rotationAngle || undefined,
        force: touch.force || undefined, // Mapping browser touch.force to both pressure and force fields
      };
      // Notify any listeners registered via `addListener('touch', ...)`
      this.notifyListeners('touch', nativeEventData);
    }
  }
}
