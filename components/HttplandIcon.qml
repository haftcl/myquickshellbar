import QtQuick
import QtQuick.Shapes
import ".." as App

// Icono de httpland: una h que sube como request y baja como response. Se dibuja como vector para que tome los colores del tema.
Shape {
    id: root
    property color color: App.Theme.fontColor
    property real size: App.Theme.iconSize

    width: size
    height: size
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        scale: Qt.size(root.size / 24, root.size / 24)
        strokeColor: root.color
        strokeWidth: 2.4 * root.size / 24
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin

        PathSvg {
            path: "M6 21V3M2.8 6.2L6 3L9.2 6.2M6 15a6 6 0 0 1 12 0V21M14.8 17.8L18 21L21.2 17.8"
        }
    }
}
