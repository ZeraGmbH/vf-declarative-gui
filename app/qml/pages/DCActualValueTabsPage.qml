import QtQuick 2.14
import QtQuick.Controls 2.14
import ZeraTranslation 1.0
import GlobalConfig 1.0
import ZeraComponents 1.0

BaseTabPage {
    id: root

    // TabButtons
    Component {
        id: tabTable
        ZTabButton {
            text:Z.tr("Actual values DC")
            font.pointSize: tabPointSize
            height: tabHeight
        }
    }

    // Pages
    Component {
        id: pageTable
        // just temp
        DCActualValuesPage {
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem) {
                    GC.currentGuiContext = GC.guiContextEnum.GUI_ACTUAL_VALUES
                }
            }
        }
    }

    // create tabs/pages dynamic
    Component.onCompleted: {
        tabBar.addItem(tabTable.createObject(tabBar))
        swipeView.addItem(pageTable.createObject(swipeView))

        finishInit()
    }
}
