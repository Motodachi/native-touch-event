# native-touch-event

Capacitor plugin to listen for touch events on the native layer

Currently only Web and iOS are implemented.

## Install

```bash
npm install native-touch-event
npx cap sync
```

## API

<docgen-index>

* [`enable(...)`](#enable)
* [`disable()`](#disable)
* [`addListener('touch', ...)`](#addlistenertouch-)
* [`removeAllListeners()`](#removealllisteners)
* [Interfaces](#interfaces)
* [Type Aliases](#type-aliases)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

### enable(...)

```typescript
enable(options?: { config: TouchEventConfig; } | undefined) => Promise<void>
```

Enables the plugin to start listening for and emitting native touch events.
Call this when you want to begin receiving touch events.

| Param         | Type                                                                       | Description                                                                                                                   |
| ------------- | -------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| **`options`** | <code>{ config: <a href="#toucheventconfig">TouchEventConfig</a>; }</code> | Configuration to specify which touch events to listen for. If not provided, all touch events will be listened for by default. |

**Since:** 1.0.0

--------------------


### disable()

```typescript
disable() => Promise<void>
```

Disables the plugin from listening for and emitting native touch events.
Call this when you no longer need to receive touch events to conserve resources.

**Since:** 1.0.0

--------------------


### addListener('touch', ...)

```typescript
addListener(eventName: 'touch', listenerFunc: NativeTouchEventListener) => Promise<PluginListenerHandle>
```

Adds a listener for native touch events.

| Param              | Type                                                                          | Description                                                                |
| ------------------ | ----------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| **`eventName`**    | <code>'touch'</code>                                                          | The name of the event to listen for. Currently, only 'touch' is supported. |
| **`listenerFunc`** | <code><a href="#nativetoucheventlistener">NativeTouchEventListener</a></code> | The function to be called when a touch event occurs.                       |

**Returns:** <code>Promise&lt;<a href="#pluginlistenerhandle">PluginListenerHandle</a>&gt;</code>

**Since:** 1.0.0

--------------------


### removeAllListeners()

```typescript
removeAllListeners() => Promise<void>
```

Removes all listeners previously registered for this plugin.
Useful for cleanup, for example, when a component unmounts.

**Since:** 1.0.0

--------------------


### Interfaces


#### TouchEventConfig

| Prop                 | Type                 | Description                                              |
| -------------------- | -------------------- | -------------------------------------------------------- |
| **`listenToStart`**  | <code>boolean</code> | Whether to listen for touch start events. Default: true  |
| **`listenToMove`**   | <code>boolean</code> | Whether to listen for touch move events. Default: true   |
| **`listenToEnd`**    | <code>boolean</code> | Whether to listen for touch end events. Default: true    |
| **`listenToCancel`** | <code>boolean</code> | Whether to listen for touch cancel events. Default: true |


#### PluginListenerHandle

| Prop         | Type                                      |
| ------------ | ----------------------------------------- |
| **`remove`** | <code>() =&gt; Promise&lt;void&gt;</code> |


#### NativeTouchEventData

| Prop                | Type                                                | Description                                                                                                                                                                                                                                                                           |
| ------------------- | --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`x`**             | <code>number</code>                                 | The X-coordinate of the touch event relative to the view's origin.                                                                                                                                                                                                                    |
| **`y`**             | <code>number</code>                                 | The Y-coordinate of the touch event relative to the view's origin.                                                                                                                                                                                                                    |
| **`type`**          | <code>'start' \| 'move' \| 'end' \| 'cancel'</code> | The type of touch event. - 'start': A touch point is placed on the surface. - 'move': A touch point is moved along the surface. - 'end': A touch point is removed from the surface. - 'cancel': A touch point has been disrupted (e.g., system interrupt, multi-touch limit reached). |
| **`timestamp`**     | <code>number</code>                                 | The timestamp of the event in milliseconds since the Unix epoch.                                                                                                                                                                                                                      |
| **`id`**            | <code>number</code>                                 | A unique identifier for the touch point, which remains consistent for the duration of the touch across multiple events. Useful for tracking individual fingers in multi-touch.                                                                                                        |
| **`pressure`**      | <code>number</code>                                 | The pressure applied for the touch (0.0 to 1.0, if available). Only applicable on devices that support pressure sensitivity (e.g., iOS with 3D Touch/Haptic Touch). Undefined if not supported or not applicable.                                                                     |
| **`radiusX`**       | <code>number</code>                                 | The radius of the touch area along the X-axis in pixels (if available).                                                                                                                                                                                                               |
| **`radiusY`**       | <code>number</code>                                 | The radius of the touch area along the Y-axis in pixels (if available).                                                                                                                                                                                                               |
| **`rotationAngle`** | <code>number</code>                                 | The rotation angle of the touch ellipse in radians (if available), representing the orientation of the touch.                                                                                                                                                                         |
| **`force`**         | <code>number</code>                                 | The normalized force of the touch (0.0 to 1.0, if available), an alternative to `pressure` or a more generic force measurement.                                                                                                                                                       |


### Type Aliases


#### NativeTouchEventListener

<code>(event: <a href="#nativetoucheventdata">NativeTouchEventData</a>): void</code>

</docgen-api>
