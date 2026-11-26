import QtQuick
import QtQuick.Effects

FocusScope
{
    id: root

    property var currentDate: new Date()
    property bool is24HourFormat: true
    property bool isOnline: true
    property bool isEthernet: true
    property bool isTelevision: true
    property alias running: updateTimer.running
    property bool showClock
    property alias showDate: date.visible
    property bool useShortDate: false
    property bool showIcons

    implicitHeight: childrenRect.height

    signal settingsClicked
    signal networkClicked
    signal tvInputClicked
    signal helpClicked

    // clock in locale format depending if 24 hour format is set in the system
    Text
    {
        id: time
        text: Qt.formatTime(root.currentDate, root.is24HourFormat ? "hh:mm" : "hh:mm ap")
        font.pixelSize: 22
        color: Qt.color("#ffffff")
        style: Text.Outline
        visible: showClock
    }

    Row
    {
        anchors.right: parent.right
        spacing: 15

        // these are top bar icons behaving like buttons
        Image
        {
            id: tvInputIcon
            source: "../../assets/tvinput.svg"
            scale: activeFocus ? 1.5 : 1
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.InOutQuad } }
            height: time.height - 10
            width: height
            visible: root.isTelevision && root.showIcons
            layer.enabled: activeFocus
            onStatusChanged: {
                if (status === Image.Ready) {
                    sourceSize.width = paintedWidth
                    sourceSize.height = paintedHeight
                }
            }
            anchors.verticalCenter: parent.verticalCenter

            Keys.onEnterPressed: root.tvInputClicked()

            layer.effect: MultiEffect
            {
                colorization: 1.0
                colorizationColor: "#663388FF"
            }

            enabled: visible
            KeyNavigation.right: networkIcon
        }

        Image
        {
            id: networkIcon
            source: "../../assets/%1.svg".arg(root.isOnline ? (root.isEthernet ? "ethernet-online" : "wifi-online") : "network-offline")
            scale: activeFocus ? 1.5 : 1
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.InOutQuad } }
            height: time.height - 10
            width: height
            visible: root.showIcons
            layer.enabled: visible && activeFocus
            onStatusChanged: {
                if (status === Image.Ready) {
                    sourceSize.width = paintedWidth
                    sourceSize.height = paintedHeight
                }
            }
            anchors.verticalCenter: parent.verticalCenter

            Keys.onEnterPressed: root.networkClicked()

            layer.effect: MultiEffect
            {
                colorization: 1.0
                colorizationColor: "#663388FF"
            }

            enabled: visible
            KeyNavigation.right: settingsIcon
        }

        Image
        {
            id: settingsIcon
            focus: true
            source: "../../assets/settings.svg"
            scale: activeFocus ? 1.5 : 1
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.InOutQuad } }
            height: time.height - 10
            width: height
            visible: root.showIcons
            layer.enabled: visible && activeFocus
            layer.effect: MultiEffect
            {
                colorization: 1.0
                colorizationColor: "#663388FF"
            }
            onStatusChanged: {
                if (status === Image.Ready) {
                    sourceSize.width = paintedWidth
                    sourceSize.height = paintedHeight
                }
            }
            anchors.verticalCenter: parent.verticalCenter

            Keys.onEnterPressed: root.settingsClicked()
            KeyNavigation.right: tvHelpIcon
        }

        Image
        {
            id: tvHelpIcon
            source: "../../assets/help.svg"
            scale: activeFocus ? 1.5 : 1
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.InOutQuad } }
            height: time.height - 10
            width: height
            visible: root.showIcons
            layer.enabled: visible && activeFocus
            onStatusChanged: {
                if (status === Image.Ready) {
                    sourceSize.width = paintedWidth
                    sourceSize.height = paintedHeight
                }
            }
            anchors.verticalCenter: parent.verticalCenter

            enabled: visible
            Keys.onEnterPressed: root.helpClicked()

            layer.effect: MultiEffect
            {
                colorization: 1.0
                colorizationColor: "#663388FF"
            }
        }

        // date in system locale format
        Text
        {
            id: date
            text: root.useShortDate ? root.currentDate.toLocaleDateString(Qt.locale(), Locale.ShortFormat)
                                    : root.currentDate.toLocaleDateString()
            font.pixelSize: 22
            color: Qt.color("#ffffff")
            style: Text.Outline
        }
    }

    // update in acceptable interval and ignore updates if application is not active (another app open)
    Timer
    {
        id: updateTimer
        running: root.showClock && Application.state == Qt.ApplicationActive
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.currentDate = new Date()
    }
}
