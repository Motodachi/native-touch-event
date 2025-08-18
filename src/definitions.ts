import type { PluginListenerHandle } from '@capacitor/core';

/**
 * @public
 * Configuration options for touch event monitoring.
 * Allows you to specify which types of touch events to listen for.
 */
export interface TouchEventConfig {
  /**
   * Whether to listen for touch start events.
   * Default: true
   */
  listenToStart?: boolean;
  /**
   * Whether to listen for touch move events.
   * Default: true
   */
  listenToMove?: boolean;
  /**
   * Whether to listen for touch end events.
   * Default: true
   */
  listenToEnd?: boolean;
  /**
   * Whether to listen for touch cancel events.
   * Default: true
   */
  listenToCancel?: boolean;
}

/**
 * @public
 * Represents the data associated with a native touch event.
 * This structure aims to provide common touch properties across platforms.
 */
export interface NativeTouchEventData {
  /**
   * The X-coordinate of the touch event relative to the view's origin.
   */
  x: number;
  /**
   * The Y-coordinate of the touch event relative to the view's origin.
   */
  y: number;
  /**
   * The type of touch event.
   * - 'start': A touch point is placed on the surface.
   * - 'move': A touch point is moved along the surface.
   * - 'end': A touch point is removed from the surface.
   * - 'cancel': A touch point has been disrupted (e.g., system interrupt, multi-touch limit reached).
   */
  type: 'start' | 'move' | 'end' | 'cancel';
  /**
   * The timestamp of the event in milliseconds since the Unix epoch.
   */
  timestamp: number;
  /**
   * A unique identifier for the touch point, which remains consistent for the duration
   * of the touch across multiple events. Useful for tracking individual fingers in multi-touch.
   */
  id: number;
  /**
   * The pressure applied for the touch (0.0 to 1.0, if available).
   * Only applicable on devices that support pressure sensitivity (e.g., iOS with 3D Touch/Haptic Touch).
   * Undefined if not supported or not applicable.
   */
  pressure?: number;
  /**
   * The radius of the touch area along the X-axis in pixels (if available).
   */
  radiusX?: number;
  /**
   * The radius of the touch area along the Y-axis in pixels (if available).
   */
  radiusY?: number;
  /**
   * The rotation angle of the touch ellipse in radians (if available), representing the orientation of the touch.
   */
  rotationAngle?: number;
  /**
   * The normalized force of the touch (0.0 to 1.0, if available), an alternative to `pressure`
   * or a more generic force measurement.
   */
  force?: number;
}

/**
 * @public
 * Defines the listener function signature for native touch events.
 * This is the type of function you'll pass to `addListener`.
 */
export type NativeTouchEventListener = (event: NativeTouchEventData) => void;

/**
 * @public
 * Interface for the Native Touch Event plugin, allowing your Capacitor app to
 * interact with and listen for native touch events on iOS and Android.
 */
export interface NativeTouchEventPlugin {
  /**
   * Enables the plugin to start listening for and emitting native touch events.
   * Call this when you want to begin receiving touch events.
   * 
   * @param options Configuration to specify which touch events to listen for. If not provided, all touch events will be listened for by default.
   * @since 1.0.0
   */
  enable(options?: { config: TouchEventConfig }): Promise<void>;

  /**
   * Disables the plugin from listening for and emitting native touch events.
   * Call this when you no longer need to receive touch events to conserve resources.
   * @since 1.0.0
   */
  disable(): Promise<void>;

  /**
   * Adds a listener for native touch events.
   *
   * @param eventName The name of the event to listen for. Currently, only 'touch' is supported.
   * @param listenerFunc The function to be called when a touch event occurs.
   * @returns A promise that resolves with a `PluginListenerHandle`. You can use this handle
   *          to later remove the specific listener with `handle.remove()`.
   * @since 1.0.0
   */
  addListener(eventName: 'touch', listenerFunc: NativeTouchEventListener): Promise<PluginListenerHandle>;

  /**
   * Removes all listeners previously registered for this plugin.
   * Useful for cleanup, for example, when a component unmounts.
   * @since 1.0.0
   */
  removeAllListeners(): Promise<void>;
}
