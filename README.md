# Qt Quick 6.12: held finger replayed as mouse hover

A minimal QML test and a minimal app. Holding a finger on a static scene makes a mouse-only `HoverHandler` (`acceptedDevices: PointerDevice.Mouse`) hovered, although no mouse moved.

## Problem

qtdeclarative `4c4e7bbfa7` ("Make the rate at which to update hover and cursor configurable", 6.12.0) limits the frame-synchronous hover to every `QT_QUICK_FRAME_SYNCHRONOUS_HOVER_INTERVAL` ms (default 100). In `QQuickDeliveryAgentPrivate::flushFrameSynchronousEvents()`, the delivery condition became:

```cpp
} else if (!win->mouseGrabberItem() && !lastMousePosition.isNull() &&
           (timerMature || QQuickWindowPrivate::get(win)->dirtyItemList)) {
    ...
    deliverHoverEvent(lastMousePosition, lastMousePosition, QGuiApplication::keyboardModifiers(), 0)
```

Before, it required `dirtyItemList`. Now, once the interval has passed, the synthetic hover is delivered even when nothing moved.

`handleTouchEvent()` still writes the touch point into `lastMousePosition` (`// TODO remove: touch and mouse should be independent until we come to touch->mouse synth`). So while a finger is down, the periodic hover replays the finger position as a hover from `QPointingDevice::primaryPointingDevice()` (the core pointer, a mouse). Mouse-only `HoverHandler`s and `QQuickItem::hoverMoveEvent()` overrides that skip touchscreen hover see a mouse hover at the finger.

On a phone, this means a long-press shows hover-only UI (tooltips, highlights, hover menus).

## Results (`./run.sh`, offscreen, macOS)

| Qt | default interval | `QT_QUICK_FRAME_SYNCHRONOUS_HOVER_INTERVAL=-1` |
|---|---|---|
| 6.11.1 | pass | pass |
| 6.12.0 | **fail**: hovered during the hold | pass |
| 6.12.1 | **fail**: hovered during the hold | pass |

Logs are in `logs/`. qtdeclarative `dev` still has the same condition and the same TODO, as of 2026-12-02.

## Run

```
./run.sh ~/Qt/6.11.1/macos ~/Qt/6.12.1/macos
```

Interactive app, for a touch device (Android, iOS or a touchscreen): press and hold the rectangle. It turns red when the mouse-only hover is active.

```
<Qt>/bin/qt-cmake -S . -B build && cmake --build build
```

## Workaround

`QT_QUICK_FRAME_SYNCHRONOUS_HOVER_INTERVAL=-1` disables the frame-synchronous hover. It also drops hover updates for content moving under a stationary cursor, so it's only safe where there is no mouse (mobile).
