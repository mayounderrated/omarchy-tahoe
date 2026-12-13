import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Menu.js" as Menu

BarWidget {
    id: root
    moduleName: "mayounderrated.tahoe"
    property bool popupOpen: false
    property string selectedTab: "desktop"
    property string statusKey: ""
    readonly property var toplevel: ToplevelManager.activeToplevel
    readonly property string appName: {
        if (!toplevel) return strings.t("desktop")
        var id = String(toplevel.appId || "")
        var entry = DesktopEntries.heuristicLookup(id)
        if (entry && entry.name) return String(entry.name)
        var known = { "com.mitchellh.ghostty": "Ghostty", "org.omarchy.agent": "Work", "folio": "Finder" }
        if (known[id]) return known[id]
        var simple = id.replace(/\.desktop$/, "").split(".").pop().replace(/[-_]+/g, " ")
        return simple ? simple.charAt(0).toUpperCase() + simple.slice(1) : strings.t("desktop")
    }
    readonly property var tabs: ["desktop", "window", "control", "appearance", "lockscreen"]
    readonly property bool opened: popupOpen
    implicitWidth: row.implicitWidth
    implicitHeight: barSize
    function close() { popupOpen = false }
    function open() { popupOpen = true }
    function toggle() { popupOpen = !popupOpen }
    function execute(action) {
        if (actionProcess.running) return
        if (action.indexOf("lock-") === 0) close()
        if (["network", "bluetooth", "sound", "display", "power", "notifications", "glass", "wallpaper", "theme", "settings", "apps", "files", "lock"].indexOf(action) >= 0) close()
        statusKey = "working"
        actionProcess.command = ["bash", Qt.resolvedUrl("actions.sh").toString().replace("file://", ""), action]
        actionProcess.running = true
    }
    Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
    Process {
        id: actionProcess
        onExited: function(exitCode, exitStatus) { root.statusKey = exitCode === 0 ? "done" : "failed" }
    }
    ShellIpc {
        target: "mayounderrated.tahoe"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
    }
    Row {
        id: row
        height: parent.height
        spacing: Style.space(4)
        WidgetButton {
            bar: root.bar
            text: ""
            fontFamily: "Font Awesome 7 Brands"
            tooltipText: strings.t("title")
            onPressed: root.toggle()
        }
        Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Style.space(150))
            text: root.appName
            elide: Text.ElideRight
            color: root.bar ? root.bar.barForeground : Commons.Color.foreground
            font.family: "Adwaita Sans"; font.pixelSize: Style.font.body; font.bold: true
        }
        Repeater {
            model: ["window", "control", "appearance", "lockscreen"]
            WidgetButton {
                required property string modelData
                bar: root.bar
                text: strings.t(modelData)
                fontFamily: "Adwaita Sans"
                onPressed: { root.selectedTab = modelData; root.popupOpen = true }
            }
        }
    }
    PopupCard {
        id: popup
        anchorItem: root
        bar: root.bar
        owner: root
        open: root.popupOpen
        contentWidth: fittedContentWidth(Style.space(520))
        contentHeight: fittedContentHeight(column.implicitHeight)
        Column {
            id: column
            width: parent.width
            spacing: Style.space(8)
            Text {
                textFormat: Text.PlainText
                text: strings.t("title")
                color: Commons.Color.popups.text
                font.family: "Adwaita Sans"; font.pixelSize: Style.font.subtitle; font.bold: true
            }
            Text {
                textFormat: Text.PlainText
                text: strings.t("subtitle")
                color: Commons.Color.popups.text; opacity: 0.65
                font.family: "Adwaita Sans"; font.pixelSize: Style.font.body
            }
            Row {
                width: parent.width
                Repeater {
                    model: root.tabs
                    Button {
                        required property string modelData
                        width: column.width / root.tabs.length
                        text: strings.t(modelData)
                        selected: root.selectedTab === modelData
                        fontFamily: "Adwaita Sans"
                        horizontalPadding: Style.space(4)
                        onClicked: { root.selectedTab = modelData; root.statusKey = "" }
                    }
                }
            }
            Rectangle { width: parent.width; height: 1; color: Commons.Color.popups.text; opacity: 0.12 }
            Repeater {
                model: Menu.sections[root.selectedTab]
                Button {
                    required property var modelData
                    width: column.width
                    text: strings.t(modelData[0])
                    fontFamily: "Adwaita Sans"
                    leftAlign: true
                    onClicked: root.execute(modelData[1])
                }
            }
            Text {
                textFormat: Text.PlainText
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.statusKey ? strings.t(root.statusKey) : strings.t("help")
                color: Commons.Color.popups.text; opacity: 0.65
                font.family: "Adwaita Sans"; font.pixelSize: Style.font.bodySmall
            }
        }
    }
}
