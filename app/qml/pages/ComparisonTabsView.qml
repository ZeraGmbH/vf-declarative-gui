import QtQuick 2.0
import QtQuick.Layouts 1.11
import QtQuick.Controls 2.4
import ZeraTranslation  1.0
import ModuleIntrospection 1.0
import GlobalConfig 1.0
import FunctionTools 1.0
import "../controls/error_comparison_common"
import "../helpers"

BaseTabPage {
    id: root

    EntityErrorMeasHelper { id: errMeasHelper }

    // TabButtons
    Component {
        id: tabPulse
        TabButtonComparison {
            entity: errMeasHelper.sec1mod1Entity
            baseLabel: Z.tr("Meter test")
            running: errMeasHelper.sec1mod1Running
        }
    }
    Component {
        id: tabPulseEnergy
        TabButtonComparison {
            entity: errMeasHelper.sec1mod2Entity
            baseLabel: Z.tr("Energy comparison")
            running: errMeasHelper.sec1mod2Running
        }
    }
    Component {
        id: tabEnergy
        TabButtonComparison {
            entity: errMeasHelper.sem1mod1Entity
            baseLabel: Z.tr("Energy register")
            running: errMeasHelper.sem1mod1Running
        }
    }
    Component {
        id: tabPower
        TabButtonComparison {
            entity: errMeasHelper.spm1mod1Entity
            baseLabel: Z.tr("Power register")
            running: errMeasHelper.spm1mod1Running
        }
    }

    // Pages
    Component {
        id: pagePulse
        ErrorCalculatorModulePage {
            errCalEntity: errMeasHelper.sec1mod1Entity
            moduleIntrospection: ModuleIntrospection.sec1m1Introspection
            validatorMrate: moduleIntrospection.ComponentInfo.PAR_MRate.Validation
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem) {
                    GC.currentGuiContext = GC.guiContextEnum.GUI_METER_TEST
                }
            }
        }
    }
    Component {
        id: pagePulseEnergy
        ErrorCalculatorModulePage {
            errCalEntity: errMeasHelper.sec1mod2Entity
            moduleIntrospection: ModuleIntrospection.sec1m2Introspection
            validatorEnergy: moduleIntrospection.ComponentInfo.PAR_Energy.Validation
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem) {
                    GC.currentGuiContext = GC.guiContextEnum.GUI_ENERGY_COMPARISON
                }
            }
        }
    }
    Component {
        id: pageEnergy
        ErrorRegisterModulePage {
            errCalEntity: errMeasHelper.sem1mod1Entity
            moduleIntrospection: ModuleIntrospection.sem1Introspection
            actualValue: FT.formatNumber(errCalEntity.ACT_Energy) + " " + moduleIntrospection.ComponentInfo.ACT_Energy.Unit
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem) {
                    GC.currentGuiContext = GC.guiContextEnum.GUI_ENERGY_REGISTER
                }
            }
        }
    }
    Component {
        id: pagePower
        ErrorRegisterModulePage {
            errCalEntity: errMeasHelper.spm1mod1Entity
            moduleIntrospection: ModuleIntrospection.spm1Introspection
            actualValue: FT.formatNumber(errCalEntity.ACT_Power) + " " + moduleIntrospection.ComponentInfo.ACT_Power.Unit
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem) {
                    GC.currentGuiContext = GC.guiContextEnum.GUI_POWER_REGISTER
                }
            }
        }
    }

    // Page loaders (merge with page components?)
    Component {
        id: pagePulseLoaderDef
        Loader {
            active: false
            asynchronous: true
            sourceComponent: pagePulse
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem && !active)
                    active = true
            }
            onLoaded: {
                console.info("Meter test page loaded")
                tryLoadNext()
            }
        }
    }
    Component {
        id: pagePulseEnergyLoaderDef
        Loader {
            active: false
            asynchronous: true
            sourceComponent: pagePulseEnergy
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem && !active)
                    active = true
            }
            onLoaded: {
                console.info("Energy comparison page loaded")
                tryLoadNext()
            }
        }
    }
    Component {
        id: pageEnergyLoaderDef
        Loader {
            active: false
            asynchronous: true
            sourceComponent: pageEnergy
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem && !active)
                    active = true
            }
            onLoaded: {
                console.info("Energy register page loaded")
                tryLoadNext()
            }
        }
    }
    Component {
        id: pagePowerLoaderDef
        Loader {
            active: false
            asynchronous: true
            sourceComponent: pagePower
            SwipeView.onIsCurrentItemChanged: {
                if(SwipeView.isCurrentItem && !active)
                    active = true
            }
            onLoaded: {
                console.info("Power register page loaded")
                tryLoadNext()
            }
        }
    }

    property var pageLoaders: [] // in display order

    // create tabs/pages dynamic
    Component.onCompleted: {
        pageLoaders = []
        if(errMeasHelper.hasSEC1) {
            tabBar.addItem(tabPulse.createObject(tabBar))
            pageLoaders.push(pagePulseLoaderDef.createObject(swipeView))
        }
        if(errMeasHelper.hasSEC1_2) {
            tabBar.addItem(tabPulseEnergy.createObject(tabBar))
            pageLoaders.push(pagePulseEnergyLoaderDef.createObject(swipeView))
        }
        if(errMeasHelper.hasSEM1) {
            tabBar.addItem(tabEnergy.createObject(tabBar))
            pageLoaders.push(pageEnergyLoaderDef.createObject(swipeView))
        }
        if(errMeasHelper.hasSPM1) {
            tabBar.addItem(tabPower.createObject(tabBar))
            pageLoaders.push(pagePowerLoaderDef.createObject(swipeView))
        }

        var idx = getLastTabSelected()
        if(idx >= pageLoaders.length)
            idx = 0
        if(pageLoaders.length) {
            pageLoaders[idx].active = true // show initial tab as fast as possible
            nextTabIdxToLoad = calcNextPageLoaderIdx(idx)
            toActivateLeft = pageLoaders.length - 1
        }
        finishInit()
    }

    function calcNextPageLoaderIdx(currIdx) {
        return (currIdx + 1) % pageLoaders.length
    }
    property int nextTabIdxToLoad: 0
    property int toActivateLeft: 0
    function tryLoadNext() {
        if(toActivateLeft > 0) {
            pageLoaders[nextTabIdxToLoad].active = true
            nextTabIdxToLoad = calcNextPageLoaderIdx(nextTabIdxToLoad)
            --toActivateLeft
        }
    }
}
