import QtQuick

// Press and hold a finger on the rectangle. It turns red when a mouse-only HoverHandler is hovered.
Window {
    width: 400
    height: 400
    visible: true

    Rectangle {
        anchors.fill: parent
        color: mouseOnly.hovered ? "red" : "lightgray"

        HoverHandler {
            id: mouseOnly
            acceptedDevices: PointerDevice.Mouse
        }

        Text {
            anchors.centerIn: parent
            font.pixelSize: 20
            text: "Press and hold here\nmouse-only hover: " + mouseOnly.hovered
                  + "\nQT_QUICK_FRAME_SYNCHRONOUS_HOVER_INTERVAL=" + interval
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
