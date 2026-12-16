import QtQuick 2.14
import QtQuick.Controls 2.14
import QtQuick.Layouts 1.14
import QRCode 1.0
import GlobalConfig 1.0
import ZeraComponents 1.0
import ZeraTranslation 1.0
import anmsettings 1.0
import "../../pages"

Popup {
    id: root
    anchors.centerIn: parent
    width: parent.width * 0.75
    readonly property int dynamicLines: networkListModel.entryCount
    readonly property real lineHeight: parent.height * 0.4
    margins: GC.standardTextHorizMargin
    height: header.implicitHeight + tabBar.implicitHeight + lineHeight + closeButton.implicitHeight + 2* GC.standardTextHorizMargin
    modal: true
    InfoInterface { id: networkListModel }
    readonly property bool isNetworkConnected: networkListModel.entryCount > 0
    readonly property real pointSize: displayWindow.pointSize * 0.9

    Label {
        id: header
        anchors { top: parent.top; left: parent.left; right: parent.right }
        horizontalAlignment: Label.AlignHCenter
        font.pointSize: displayWindow.pointSize
        text: isNetworkConnected ? Z.tr("Remote connection info") : Z.tr("Not connected")
    }

    Item {
        id: tabbedAddressView
        anchors { top: header.bottom; bottom: closeButton.top; left: parent.left; right: parent.right }
        TabBar {
            id: tabBar
            anchors { top: parent.top; left: parent.left; right: parent.right }
            currentIndex: swipeView.currentIndex
            Repeater {
                model: networkListModel.entryCount > 1 ? networkListModel : []
                TabButton {
                    text: Z.tr(typeName)
                }
            }
        }
        SwipeView {
            id: swipeView
            anchors { top: tabBar.bottom; bottom: parent.bottom; left: parent.left; right: parent.right }
            currentIndex: tabBar.currentIndex
            clip: true
            Repeater {
                model: networkListModel
                Item {
                    id: ipLine
                    height: lineHeight
                    width: swipeView.width
                    Label {
                        anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
                        font.pointSize: displayWindow.pointSize
                        verticalAlignment: Label.AlignVCenter
                        text: Z.tr("Address:")
                    }
                    Label {
                        anchors { top: parent.top; bottom: parent.bottom; right: qrCode.left; rightMargin: root.width * 0.1 }
                        font.pointSize: displayWindow.pointSize
                        verticalAlignment: Label.AlignVCenter
                        text: ipv4 + ":8081"
                    }
                    QRCodeItem {
                        id: qrCode
                        anchors { verticalCenter: parent.verticalCenter; right: parent.right; rightMargin: GC.standardTextHorizMargin }
                        height: ipLine.height * 0.75
                        width: height
                        qrCodeText: "http://" + ipv4 + ":8081"
                    }
                }
            }
        }
    }

    ZButton {
        id: closeButton
        text: Z.tr("Close")
        font.pointSize: displayWindow.pointSize
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        onClicked: close()
    }
}
