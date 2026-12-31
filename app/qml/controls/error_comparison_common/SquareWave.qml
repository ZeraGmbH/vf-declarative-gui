import QtQuick 2.14
import QtQuick.Controls 2.14
import ZeraThemeConfig 1.0

// Native (scene-graph) replacement for the Armed/Ready SVG images.
// One period is: low horizontal, vertical up, high horizontal,
// vertical down. With highFirst the order is flipped: high
// horizontal, vertical down, low horizontal, vertical up (the
// Armed SVG shows the high plateau on the left). The geometry
// follows the original SVGs: a half period per horizontal run,
// high plateau and low line symmetric about the middle.
Item {
    id: root

    property int periods: 1
    property bool highFirst: false
    property bool showQuestionMark: false
    property color lineColor: ZTC.isDarkTheme ? "#ffffff" : "#000000"
    // Multiplier for the line thickness (~2% of the height at 1.0)
    property real lineThicknessFactor: 1.0

    readonly property real periodWidth: periods > 0 ? width / periods : 0
    readonly property real halfPeriodWidth: periodWidth / 2
    readonly property real lineThickness: Math.max(1, height * 0.02 * lineThicknessFactor)
    readonly property real highY: height * 0.2
    readonly property real lowY: height * 0.8
    readonly property real amplitude: lowY - highY

    Repeater {
        model: root.periods * 4
        delegate: Rectangle {
            readonly property int segment: index % 4
            readonly property int periodIndex: Math.floor(index / 4)
            // Verticals are centred on the period boundary
            x: periodIndex * root.periodWidth
               + (segment === 0 ? 0
                  : segment === 2 ? root.halfPeriodWidth
                  : (segment === 1 ? root.halfPeriodWidth : root.periodWidth) - root.lineThickness / 2)
            y: (segment === 1 || segment === 3) ? root.highY
               : segment === 0 ? (root.highFirst ? root.highY : root.lowY)
               : (root.highFirst ? root.lowY : root.highY)
            width: (segment === 1 || segment === 3) ? root.lineThickness : root.halfPeriodWidth
            height: (segment === 1 || segment === 3) ? root.amplitude : root.lineThickness
            color: root.lineColor
        }
    }

    Label {
        visible: root.showQuestionMark
        text: "?"
        textFormat: Text.PlainText
        x: root.highFirst ? 0 : root.halfPeriodWidth
        y: root.highY
        width: root.halfPeriodWidth
        height: root.amplitude
        color: root.lineColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pointSize: Math.max(root.amplitude * 0.85, 10)
        fontSizeMode: Text.HorizontalFit
    }
}
