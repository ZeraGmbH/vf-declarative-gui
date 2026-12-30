import QtQuick 2.14
import QtQuick.Controls 2.14
import QtQuick.Layouts 1.14
import ZeraTranslation 1.0
import AppStarterForApi 1.0
import ZeraComponents 1.0

Popup {
    id: apiInfoPopup

    property string cert: ""

    onOpened: cert = ASAPI.calculateThumbnail(Z.tr("No SSL Certificate available."))

    onClosed: cert = ""

    anchors.centerIn: parent
    width: parent.width * 0.95
    height: parent.height * 0.5
    modal: true
    readonly property real pointSize: displayWindow.pointSize * 0.9

    ColumnLayout {
        id: apiInfoPopupContent
        width: parent.width
        height: parent.height
        Label {
            text: Z.tr("API SSL Certificate (SHA1)")
            font.pointSize: pointSize * 1.25
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
            width: parent.width
            wrapMode: Text.Wrap
        }

        Label {
            Layout.alignment: Qt.AlignCenter
            width: parent.width
            font.pointSize: pointSize
            text: cert
        }

        ZButton {
            text: Z.tr("Cancel")
            font.pointSize: displayWindow.pointSize
            Layout.alignment: Qt.AlignRight;
            highlighted: true
            onClicked: close()
        }
    }
}
