pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Material
import QtQuick.Effects

import "components"

Popup
{
    id: r

    focus: true

    required property var settingsProvider
    required property var navigationProvider
    required property var appsProvider
    required property var platformProvider

    // Tab name to index mapping
    readonly property var tabIndices: { "general": 0, "wallpaper": 1, "apps": 2, "system": 3 }
    property string initialTab: "general"

    Component.onCompleted: tabBar.setCurrentIndex(-1) // start unloaded
    onOpened: {
        tabBar.setCurrentIndex(tabIndices[initialTab] ?? 0)
        initialTab = "general" // reset for next open
    }
    onClosed: tabBar.setCurrentIndex(-1) // unload

    padding: 0

    TabBar
    {
        id: tabBar

        width: parent.width
        height: 60

        onCurrentIndexChanged: switch (currentIndex)
        {
            case -1: contentLoader.sourceComponent = undefined; break
            case 0: contentLoader.sourceComponent = generalTab; generalTabButton.forceActiveFocus(); break
            case 1: contentLoader.sourceComponent = wallpaperTab; wallpaperTabButton.forceActiveFocus(); break
            case 2: contentLoader.sourceComponent = appsTab; appsTabButton.forceActiveFocus(); break
            case 3: contentLoader.sourceComponent = systemTab; systemTabButton.forceActiveFocus(); break
        }


        TabButton
        {
            id: generalTabButton
            text: qsTr("General")
        }

        TabButton
        {
            id: wallpaperTabButton
            text: qsTr("Wallpaper")
        }

        TabButton
        {
            id: appsTabButton
            text: qsTr("Apps")
        }

        TabButton
        {
            id: systemTabButton
            text: qsTr("System")
        }
    }

    Loader
    {
        id: contentLoader
        anchors.top: tabBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 20
        asynchronous: true
    }

    Component
    {
        id: generalTab
        GroupBox
        {
            Column
            {
                spacing: 20
                Switch
                {
                    id: showClockSwitch
                    text: qsTr("Show clock")
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.showClock
                    onCheckedChanged: settingsProvider.showClock = checked
                    KeyNavigation.up: generalTabButton
                }

                Switch
                {
                    id: showDateSwitch
                    text: qsTr("Show date")
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.showDate
                    onCheckedChanged: settingsProvider.showDate = checked
                    KeyNavigation.up: showClockSwitch
                    KeyNavigation.down: useShortDateSwitch
                }

                Switch
                {
                    id: useShortDateSwitch
                    text: qsTr("Use short date format")
                    enabled: settingsProvider.showDate
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.useShortDate
                    onCheckedChanged: settingsProvider.useShortDate = checked
                    KeyNavigation.up: showDateSwitch
                    KeyNavigation.down: showTopIconsSwitch
                }

                Switch
                {
                    id: showTopIconsSwitch
                    text: qsTr("Always show top icons")
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.showTopIcons
                    onCheckedChanged: settingsProvider.showTopIcons = checked

                    KeyNavigation.up: useShortDateSwitch
                }

                Switch
                {
                    id: playInaudibleNoiseSwitch
                    text: qsTr("Play inaudible noise (prevents HDMI device sleep)")
                    enabled: !settingsProvider.playWhiteNoise
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.playInaudibleNoise
                    onCheckedChanged: settingsProvider.playInaudibleNoise = checked

                    KeyNavigation.up: showTopIconsSwitch
                }

                Switch
                {
                    id: playWhiteNoiseSwitch
                    text: qsTr("Play white noise")
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.playWhiteNoise
                    onCheckedChanged: {
                        settingsProvider.playWhiteNoise = checked
                        if (checked) {
                            settingsProvider.playInaudibleNoise = false
                        }
                    }

                    KeyNavigation.up: playInaudibleNoiseSwitch
                }
            }

        }
    }

    Component 
    {
        id: wallpaperTab

        GroupBox
        {
            Column
            {
                width: parent.width
                spacing: 20

                Switch
                {
                    id: loremPicsumBackgroundSwitch
                    text: qsTr("Use Random Wallpaper from Lorem Picsum")
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.useLoremPicsumWallpaper
                    onCheckedChanged: 
                    {
                        // generate initial wallpaper url if not set
                        if (checked && !settingsProvider.wallpaperUrl)
                            refreshWallpaperButton.clicked() 

                        settingsProvider.useLoremPicsumWallpaper = checked
                    }

                    KeyNavigation.up: wallpaperTabButton
                    KeyNavigation.down: refreshWallpaperButton
                }

                Button
                {
                    id: refreshWallpaperButton
                    text: qsTr("Refresh Wallpaper")
                    height: 60
                    highlighted: activeFocus
                    visible: settingsProvider.useLoremPicsumWallpaper
                    Keys.onEnterPressed: clicked()
                    onClicked:
                    {
                        // ensure always a new image is loaded by adding a random query parameter to bypass any caching
                        r.settingsProvider.wallpaperUrl = "https://picsum.photos/%1/%2?%3"
                                                            .arg(r.platformProvider.screenWidth)
                                                            .arg(r.platformProvider.screenHeight)
                                                            .arg(Math.random())
                    }
                }

                Image
                {
                    id: imagePreview
                    width: parent.width / 2
                    height: width * 0.5625 // 16:9 aspect ratio
                    fillMode: Image.PreserveAspectCrop
                    visible: settingsProvider.useLoremPicsumWallpaper
                    source: settingsProvider.wallpaperUrl
                    asynchronous: true

                    // rounded corners
                    layer.enabled: visible
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: ShaderEffectSource {
                            sourceItem: Rectangle {
                                width: imagePreview.width
                                height: imagePreview.height
                                radius: 10
                            }
                            hideSource: true  // hides from scene but still renders to texture
                            live: false       // static mask, no need to update every frame
                        }
                    }
                }
            }
        }
    }

    Component
    {
        id: appsTab

        GroupBox
        {
            Column
            {
                width: parent.width
                height: parent.height
                spacing: 20

                Switch
                {
                    id: showAppLabelsSwitch
                    text: qsTr("Show app labels on selection")
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.showAppNames
                    onCheckedChanged: settingsProvider.showAppNames = checked
                    KeyNavigation.up: appsTabButton
                }

                Switch
                {
                    id: alignToBottomSwitch
                    text: qsTr("Align apps to bottom")
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.alignToBottom
                    onCheckedChanged: settingsProvider.alignToBottom = checked

                    KeyNavigation.up: showAppLabelsSwitch
                }

                Switch
                {
                    id: showAsListSwitch
                    text: qsTr("Show as list instead of a grid")
                    Keys.onEnterPressed: checked = !checked
                    Keys.onLeftPressed: checked = false
                    Keys.onRightPressed: checked = true
                    checked: settingsProvider.showAsList
                    onCheckedChanged: settingsProvider.showAsList = checked

                    KeyNavigation.up: alignToBottomSwitch
                    KeyNavigation.down: appsShownSpinBox
                }

                // Input field that allows to change the number of apps shown in the grid/list
                Row
                {
                    spacing: 10
                    SpinBox
                    {
                        id: appsShownSpinBox
                        height: showAsListSwitch.height
                        from: 3
                        to: 10
                        value: settingsProvider.appsShown
                        onValueChanged: settingsProvider.appsShown = value

                        Keys.onLeftPressed: value = Math.max(from, value - 1)
                        Keys.onRightPressed: value = Math.min(to, value + 1)
                        Keys.onUpPressed: { showAsListSwitch.focus = true; showAsListSwitch.focusReason = Qt.ShortcutFocusReason }
                        Keys.onDownPressed: { allAppsList.focus = true; allAppsList.focusReason = Qt.ShortcutFocusReason }
                    }
                    Label
                    {
                        text: qsTr("Apps per row (Press Left/Right to change)")
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Label
                {
                    text: qsTr("Hidden apps")
                    font.bold: true
                    font.pixelSize: 18
                }

                ListView
                {
                    id: allAppsList
                    width: parent.width
                    height: 56
                    spacing: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: appModel.count != 0

                    model: ListModel { id: appModel }

                    orientation: ListView.Horizontal
                    snapMode: ListView.SnapToItem

                    highlightMoveDuration: 150

                    function loadModel()
                    {
                        const apps = appsProvider.getAvailableApps();
                        for (let i = 0; i < apps.length; i++)
                            appModel.set(i, apps[i])
                    }

                    function addApp(packageName)
                    {
                        // add it to domain data model
                        appsProvider.addApp(packageName)

                        // update view data model
                        for (let i = 0; i < appModel.count; i++)
                            if (appModel.get(i).packageName === packageName)
                                return appModel.remove(i)
                    }

                    Component.onCompleted: loadModel()

                    Keys.onEnterPressed: addApp(appModel.get(currentIndex).packageName)
                    KeyNavigation.up: appsShownSpinBox

                    delegate: IconBanner
                    {
                        property bool isCurrentItem: ListView.isCurrentItem && activeFocus
                        required property var model
                        property string applicationName: model.applicationName
                        async: true

                        width: 100
                        height: 56

                        appPackage: model.packageName

                        scale: isCurrentItem ? 1.3 : 1
                        z: isCurrentItem ? 1 : 0
                        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.InOutQuad } }
                    }
                }

                Label
                {
                    text: qsTr("Press <strong>OK</strong> to unhide <strong>%1</strong>").arg(allAppsList.currentItem?.applicationName)
                    font.pixelSize: 18
                    visible: allAppsList.activeFocus && appModel.count != 0
                    width: parent.width
                    elide: Text.ElideRight
                }

                Label
                {
                    text: qsTr("All apps shown")
                    visible: appModel.count === 0
                    font.italic: true
                }
            }
        }
    }

    Component
    {
        id: systemTab

        GroupBox
        {
            Column
            {
                width: parent.width
                spacing: 20

                Label
                {
                    text: qsTr("TV Inputs")
                    font.bold: true
                    font.pixelSize: 18
                }

                ListView
                {
                    id: tvInputsListView
                    width: parent.width
                    height: 60
                    spacing: 10
                    clip: true
                    orientation: ListView.Horizontal

                    visible: tvInputsModel.count != 0

                    model: ListModel { id: tvInputsModel }

                    Component.onCompleted:
                    {
                        const inputs = platformProvider.getTvInputs()
                        for (let i = 0; i < inputs.length; i++)
                            tvInputsModel.append(inputs[i])
                    }

                    KeyNavigation.up: systemTabButton

                    delegate: Button
                    {
                        required property var model
                        height: ListView.view.height
                        text: model.inputLabel
                        highlighted: activeFocus
                        Keys.onEnterPressed: clicked()
                        onClicked: platformProvider.setTvInput(model.inputId)
                    }
                }

                Label
                {
                    text: qsTr("No TV inputs found")
                    visible: tvInputsModel.count === 0
                    font.italic: true
                }

                Label
                {
                    text: qsTr("System settings")
                    font.bold: true
                    font.pixelSize: 18
                }

                Button
                {
                    id: openSettingsButton
                    text: qsTr("Open")
                    height: 60
                    highlighted: activeFocus
                    Keys.onEnterPressed: clicked()
                    onClicked: navigationProvider.go("/systemsettings")
                    KeyNavigation.up: tvInputsListView
                }
            }
        }
    }
}
