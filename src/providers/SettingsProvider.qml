pragma ComponentBehavior: Bound
import QtCore

Settings
{
    id: settings
    property bool showAppNames: false
    property bool alignToBottom: true
    property bool showClock: true
    property bool showDate: true
    property bool useShortDate: false
    property bool useLoremPicsumWallpaper: false
    property string wallpaperUrl: ""
    property bool showAsList: true
    property bool showTopIcons: true
    property bool playWhiteNoise: false
    property bool playInaudibleNoise: false
    property int appsShown: 7
    property bool isFirstRun: true

    function init()
    {
        console.info("settingsProvider initialized", showAppNames, alignToBottom)
    }
}
