pragma Singleton
import QtQuick 2.14
import VeinEntity 1.0
import ModuleIntrospection 1.0
import SessionState 1.0
import GlobalConfig 1.0

// Note: in here we are zero based
Item {
    readonly property var powerModulesHandledInGUI: [
        "POWER1Module1",
        "POWER1Module2",
        "POWER1Module3",
        "POWER1Module4"
    ]
    readonly property var powerModuleEntitiesAvailable: {
        let avail = []
        if(GC.entityInitializationDone) {
            for(let i=0; i<powerModulesHandledInGUI.length; i++) {
                let moduleName = powerModulesHandledInGUI[i]
                if(VeinEntity.hasEntity(moduleName))
                    avail.push(moduleName)
            }
        }
        return avail
    }
    // INF_ModuleInterface
    readonly property var powerModuleIntrospectionInGUI: [
        ModuleIntrospection.p1m1Introspection,
        ModuleIntrospection.p1m2Introspection,
        ModuleIntrospection.p1m3Introspection,
        ModuleIntrospection.p1m4Introspection
    ]

    function getPowerModuleEntity(powerModuleNo) {
        let retVal
        let entityName = powerModulesHandledInGUI[powerModuleNo]
        if(powerModuleNo < powerModulesHandledInGUI.length && VeinEntity.hasEntity(entityName))
            retVal = VeinEntity.getEntity(entityName)
        return retVal
    }
    function getEntityJsonInfo(powerModuleNo) {
        // another hack for WinSAM-scripts compatibilty on for EMOB DC session:
        if(SessionState.emobSession && SessionState.dcSession)
            return ModuleIntrospection.p1m4Introspection

        if(powerModuleNo < powerModuleIntrospectionInGUI.length)
            return powerModuleIntrospectionInGUI[powerModuleNo]

        return undefined
    }
    function mapPowerModuleEntityToIntrospection(entity) {
        if(!entity || !GC.entityInitializationDone)
            return undefined

        let id = entity.entityId()
        for(let handledInGuiIdx = 0; handledInGuiIdx < powerModulesHandledInGUI.length; ++handledInGuiIdx) {
            let name = powerModulesHandledInGUI[handledInGuiIdx]
            if(VeinEntity.hasEntity(name) && VeinEntity.getEntity(name).entityId() === id)
                return powerModuleIntrospectionInGUI[handledInGuiIdx]
        }
        return undefined
    }
}
