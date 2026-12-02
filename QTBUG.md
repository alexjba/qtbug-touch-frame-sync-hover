Project: QTBUG
Component: Quick: Pointer Handlers / Input
Type: Bug
Affects versions: 6.12.0, 6.12.1
Platform: all (reproduced offscreen on macOS)

Summary:
Held finger is replayed as a core-pointer hover by the 6.12 frame-synchronous hover interval; mouse-only HoverHandlers become hovered during a long-press

Description:
Since 4c4e7bbfa7 ("Make the rate at which to update hover and cursor configurable", 6.12.0), QQuickDeliveryAgentPrivate::flushFrameSynchronousEvents() delivers the synthetic hover when (timerMature || dirtyItemList). Before, it required dirtyItemList. Once the interval (default 100 ms) has elapsed, the synthetic hover is delivered even when nothing in the scene changed.

handleTouchEvent() still stores the touch point in lastMousePosition ("TODO remove: touch and mouse should be independent until we come to touch->mouse synth"). So while a finger is held, the periodic hover replays the finger position via deliverHoverEvent() with QPointingDevice::primaryPointingDevice(). Hover consumers that only accept the mouse then report a mouse hover that no mouse produced:
- HoverHandler { acceptedDevices: PointerDevice.Mouse }
- QQuickItem::hoverMoveEvent() overrides that skip touchscreen hover (event->pointingDevice() is the core pointer)

On touch devices this shows hover-only UI (tooltips, highlights, hover menus) during a long-press. In 6.11, holding a finger on a static scene delivered no such hover.

The commit message and changelog describe the interval as a CPU optimization for items animating under a stationary cursor. Replaying a touch point when nothing is dirty looks like an unintended side effect.

Minimal reproducer: https://github.com/alexjba/qtbug-touch-frame-sync-hover
(one QtQuickTest file; run.sh runs it against several Qt versions with and without the interval; an interactive app for touch devices; logs included)

Steps:
1. Static scene: a Rectangle filling the window with HoverHandler { acceptedDevices: PointerDevice.Mouse }.
2. Touch press, wait 500 ms (more than the 100 ms interval), check HoverHandler.hovered, release.

Expected: hovered stays false (no mouse moved).
Actual: hovered becomes true during the hold.

Results:
- 6.11.1: pass
- 6.12.0: fail
- 6.12.1: fail
- 6.12.0 / 6.12.1 with QT_QUICK_FRAME_SYNCHRONOUS_HOVER_INTERVAL=-1: pass

qtdeclarative dev (2026-12-02) still has the (timerMature || dirtyItemList) condition and the lastMousePosition write in handleTouchEvent().

Workaround: QT_QUICK_FRAME_SYNCHRONOUS_HOVER_INTERVAL=-1. It also disables hover updates for content moving under a stationary cursor, so it is only acceptable where there is no mouse.

Suggested fix: stop touch events from setting lastMousePosition (the existing TODO). Or only replay when items are dirty, or when a delayed delivery is pending.
