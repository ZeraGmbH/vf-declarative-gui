import QtQuick 2.14
import QtQuick.Controls 2.14
import GlobalConfig 1.0
import ZeraTranslation  1.0

Item {
    id: root

    readonly property real tabPointSize: Math.max(height * 0.0225, 10)
    readonly property real tabHeight: tabBar.count > 1 ? height * 0.08 : 0

    property alias swipeView: swipeView
    property alias tabBar: tabBar
    // We default to what most views (measurement pages) do. Other type
    // of views can override getLastTabSelected and setLastTabSelected
    function getLastTabSelected() {
        return GC.lastTabSelected
    }
    function setLastTabSelected(tabNo) {
        GC.setLastTabSelected(tabNo)
    }

    function finishInit() {
        var lastTabSelected = getLastTabSelected()
        if(lastTabSelected >= swipeView.count)
            lastTabSelected = 0
        swipeView.setCurrentIndex(lastTabSelected)
        if(lastTabSelected)
            initTimer.start() // hide the page during the initial swipe to the persisted tab
        else
            doFinalInitSteps()
    }
    function doFinalInitSteps() {
        initialized = true
        setFocus()
    }
    function setFocus() {
        if(visible)
            swipeView.currentItem.forceActiveFocus() // for arrow key navigation
    }
    onVisibleChanged: setFocus()

    TabBar {
        id: tabBar
        anchors { top: root.top; left: root.left; right: root.right }
        contentHeight: tabHeight
        currentIndex: swipeView.currentIndex
        visible: tabHeight>0
        onCurrentIndexChanged: {
            if(initialized) {
                setLastTabSelected(currentIndex)
                swipeView.currentItem.forceActiveFocus() // for arrow key navigation
            }
        }
    }

    SwipeView {
        id: swipeView
        visible: initialized
        anchors { top: tabBar.bottom; bottom: root.bottom; left: root.left; right: root.right }
        currentIndex: tabBar.currentIndex
        spacing: 20
    }

    property bool initialized: false
    Timer {
        id: initTimer
        interval: 250
        onTriggered: {
            doFinalInitSteps()
        }
    }
}
