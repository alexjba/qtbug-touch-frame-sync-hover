import QtQuick
import QtTest

// Holding a finger on a static scene must not make a mouse-only HoverHandler hovered.
Item {
    id: root
    width: 200
    height: 200

    Rectangle {
        anchors.fill: parent
        color: mouseOnly.hovered ? "red" : "lightgray"

        HoverHandler {
            id: mouseOnly
            acceptedDevices: PointerDevice.Mouse
        }
    }

    TestCase {
        name: "TouchHold"
        when: windowShown

        function test_mouseOnlyHoverHandler() {
            const touch = touchEvent(root)
            touch.press(0, root, 50, 50).commit()
            wait(500) // longer than the default 100 ms frame-synchronous hover interval
            const hovered = mouseOnly.hovered
            touch.release(0, root, 50, 50).commit()
            verify(!hovered, "mouse-only HoverHandler became hovered while a finger was held")
        }
    }
}
