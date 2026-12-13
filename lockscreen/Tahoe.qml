import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import qs.Commons
import "../plugins/io.github.sirjul1337.lock-explorer/designs"

DesignBase {
    id: lock
    inputItem: field.input
    showMediaStrip: false
    readonly property string configDir: Quickshell.env("HOME") + "/.config/omarchy/"
    property var preferences: ({})
    function option(key, fallback) {
        var value = preferences[key]
        return value === undefined || value === null ? fallback : value
    }
    function bounded(value, fallback, minimum, maximum) {
        var n = Number(value)
        return isFinite(n) ? Math.max(minimum, Math.min(maximum, n)) : fallback
    }
    readonly property real clockScale: bounded(option("clockScale", 1), 1, 0.7, 1.3)
    readonly property real avatarSize: bounded(option("avatarSize", 72), 72, 48, 110)
    readonly property string profileName: String(option("displayName", displayName)).substring(0, 60)
    readonly property string wallpaperMode: String(option("wallpaper", "desktop"))
    readonly property string wallpaper: wallpaperMode === "desktop" ? backgroundPath
        : configDir + "backgrounds/tahoe/tahoe-" + (wallpaperMode === "dark" ? "dark" : "light") + ".jpg"
    FileView {
        path: lock.configDir + "tahoe-lock.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                var raw = text()
                if (raw.length > 16384) return
                var parsed = JSON.parse(raw)
                if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) lock.preferences = parsed
            } catch (e) { lock.preferences = ({}) }
        }
    }
    Rectangle { anchors.fill: parent; color: "#10204a" }
    Image {
        id: wallpaperImage
        anchors.fill: parent
        source: lock.loadBackground ? lock.fileUrl(lock.wallpaper) : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: Math.min(3840, lock.width)
        asynchronous: false
    }
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: lock.bounded(lock.option("dim", 0.08), 0.08, 0, 0.5) }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: { lock.wakeRequested(); lock.forcePasswordFocus() }
        onPositionChanged: lock.wakeRequested()
    }
    Column {
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.085
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.PlainText
            text: lock.date("ddd MMM d")
            color: "#F4F8FF"
            font.family: "Adwaita Sans"
            font.pixelSize: Math.max(20, lock.height * 0.027)
            font.weight: Font.DemiBold
        }
        Item {
            id: glassClock
            anchors.horizontalCenter: parent.horizontalCenter
            width: clockFace.implicitWidth
            height: clockFace.implicitHeight
            readonly property bool glass: lock.option("clockMaterial", "glass") === "glass"
            ShaderEffectSource {
                id: refractedWallpaper
                visible: false
                sourceItem: wallpaperImage
                sourceRect: {
                    var point = glassClock.mapToItem(wallpaperImage, 0, 0)
                    return Qt.rect(point.x - 14, point.y + 10, glassClock.width + 28, glassClock.height)
                }
                textureSize: Qt.size(Math.max(1, glassClock.width), Math.max(1, glassClock.height))
                live: lock.animating
            }
            Item {
                id: numeralMask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                Text {
                    anchors.fill: parent
                    textFormat: Text.PlainText
                    text: clockFace.text
                    font: clockFace.font
                    color: "white"
                }
            }
            MultiEffect {
                anchors.fill: parent
                visible: glassClock.glass
                source: refractedWallpaper
                maskEnabled: true
                maskSource: numeralMask
                maskThresholdMin: 0.3
                maskSpreadAtMin: 0.1
                brightness: 0.08
                contrast: 0.08
                saturation: 0.15
            }
            Text {
                id: clockFace
                textFormat: Text.PlainText
                text: lock.option("clockFormat", "h:mm") === "HH:mm" ? lock.clock("HH:mm")
                    : lock.now.toLocaleString(Qt.locale(I18n.formatLocale), "h:mm AP").replace(/\s*\S+$/, "")
                color: glassClock.glass ? "#30F2FAFF" : "#E6F3FF"
                style: glassClock.glass ? Text.Outline : Text.Normal
                styleColor: "#A0FFFFFF"
                font.family: "Adwaita Sans"
                font.pixelSize: Math.min(lock.width * 0.20, lock.height * 0.145) * lock.clockScale
                font.weight: lock.option("clockWeight", "bold") === "light" ? Font.Light : Font.Bold
                font.letterSpacing: -3
            }
        }
    }
    Row {
        anchors.top: parent.top; anchors.right: parent.right
        anchors.topMargin: 18; anchors.rightMargin: 28
        spacing: 16
        Text {
            textFormat: Text.PlainText
            text: lock.keyboardLayout || "US"
            color: "white"; font.family: "Adwaita Sans"; font.pixelSize: 13
        }
        Text {
            visible: lock.batteryPercent >= 0
            textFormat: Text.PlainText
            text: I18n.formatNumber(Math.max(0, lock.batteryPercent)) + "%"
            color: "white"; font.family: "Adwaita Sans"; font.pixelSize: 13
        }
    }
    Column {
        id: profile
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.max(32, parent.height * 0.055)
        spacing: 12
        Avatar {
            lock: lock
            anchors.horizontalCenter: parent.horizontalCenter
            width: lock.avatarSize
            shadow: false
            borderWidth: 1
            borderColor: "#80FFFFFF"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.PlainText
            text: lock.profileName
            color: "white"
            font.family: "Adwaita Sans"; font.pixelSize: 18; font.weight: Font.DemiBold
        }
        PasswordField {
            id: field
            lock: lock
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(290, lock.width - 40)
            height: 40
            radius: 20
            color: "#38FFFFFF"
            textColor: "white"
            mutedColor: "#DDE8FA"
            accentColor: "white"
            outlineColor: "#70FFFFFF"
            outlineThickness: 1
            showLockGlyph: false
            fontScale: 0.75
            placeholder: lock.tr("Enter Password")
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.PlainText
            width: Math.min(440, lock.width - 40)
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: lock.errorState ? lock.failureMessage : lock.authenticatingPassword ? lock.tr("Checking…")
                : lock.fingerprintConfigured ? lock.fingerprintHint(lock.tr("Touch sensor or press Enter")) : lock.tr("Press Enter to unlock")
            color: lock.errorState ? "#FFB6BD" : "#DDE8FA"
            font.family: "Adwaita Sans"; font.pixelSize: 13
        }
    }
}
