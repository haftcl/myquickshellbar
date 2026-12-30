import QtQuick.Layouts
import QtQuick
import Quickshell.Hyprland
import Quickshell
import ".." as App

BarComponent {
    id: root
    implicitWidth: calculateWidth(layout.implicitWidth)
    color: App.Theme.workspaceBackground

    property ShellScreen targetScreen: area.panel.screen

    // Lee el prefijo "[proyecto]" que wezterm pone en el título (ver wezterm.lua)
    function projectNameFor(ws) {
        if (!/^F[1-5]$/.test(ws.name))
            return "";

        const names = ws.toplevels.values
            .filter(w => w.wayland?.appId === "org.wezfurlong.wezterm")
            .map(w => w.title.match(/^\[([^\]]+)\]/)?.[1])
            .filter(name => name);

        return [...new Set(names)].join(" · ");
    }

    RowLayout {
        id: layout
        anchors.centerIn: parent
        spacing: App.Theme.iconSpacing

        Repeater {
            // Filter workspaces for this screen
            model: Hyprland.workspaces.values.filter(ws => {
                const isCorrectMonitor = ws.monitor && ws.monitor.name === root.targetScreen?.name;
                const isNormalWorkspace = !ws.name.startsWith("special:");

                return isCorrectMonitor && isNormalWorkspace;
            }).sort((a, b) => a.name.localeCompare(b.name, undefined, { numeric: true, sensitivity: 'base' }))

            delegate: Rectangle {
                required property HyprlandWorkspace modelData
                property bool isActive: modelData.active
                // Proyecto abierto en wezterm, solo en los workspaces de trabajo (F1..F5)
                readonly property string projectName: root.projectNameFor(modelData)

                implicitWidth: projectName ? content.implicitWidth + App.Theme.componentPadding * 2 : root.calculateHeight(root.implicitHeight)
                implicitHeight: root.calculateHeight(root.implicitHeight)
                radius: App.Theme.areaRadius

                // Individual button styling
                color: isActive
                        ? App.Theme.accentBackground
                        : (mouseArea.containsMouse ? App.Theme.hoverBackground : App.Theme.workspaceBackground)

                // Smooth hover transition effect
                Behavior on color {
                    ColorAnimation {
                        duration: App.Theme.animationDuration
                    }
                }

                HttplandIcon {
                    anchors.centerIn: parent
                    visible: parent.modelData.name === "8"
                    color: parent.isActive ? App.Theme.activeFontColor : App.Theme.fontColor
                }

                RowLayout {
                    id: content
                    anchors.centerIn: parent
                    visible: parent.modelData.name !== "8"
                    spacing: App.Theme.iconSpacing

                    BarText {
                        readonly property string wsName: content.parent.modelData.name
                        text: App.Theme.workspacesIconMap[wsName] ?? wsName
                        color: content.parent.isActive ? App.Theme.activeFontColor : App.Theme.fontColor
                        font.pixelSize: App.Theme.workspacesIconMap[wsName] ? App.Theme.iconSize : App.Theme.fontSize
                        font.bold: App.Theme.workspacesIconMap[wsName] ? false : true
                    }

                    BarText {
                        visible: text !== ""
                        text: content.parent.projectName
                        textFormat: Text.PlainText
                        color: content.parent.isActive ? App.Theme.activeFontColor : App.Theme.fontColor
                        elide: Text.ElideRight
                        Layout.maximumWidth: App.Theme.workspaceLabelMaxWidth
                    }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    onClicked: {
                        parent.modelData.activate();
                    }
                }
            }
        }
    }
}
