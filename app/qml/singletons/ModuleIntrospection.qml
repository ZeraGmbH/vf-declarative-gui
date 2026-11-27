pragma Singleton
import QtQuick 2.0
import VeinEntity 1.0

/**
  * @b Lazy initialization of json metainformations that every measuring module should ship
  * These contain validation information of components (e.g. a list of valid ranges for RangeModule1.PAR_ChannelXRange)
  */
Item {
    property var systemIntrospection: {{}}
    property var rangeIntrospection: {{}}
    property var dftIntrospection: {{}}
    property var p1m1Introspection: {{}}
    property var p1m2Introspection: {{}}
    property var p1m3Introspection: {{}}
    property var p1m4Introspection: {{}}
    property var p2m1Introspection: {{}}
    property var p3m1Introspection: {{}}
    property var sec1m1Introspection: {{}}
    property var sec1m2Introspection: {{}}
    property var sem1Introspection: {{}}
    property var spm1Introspection: {{}}
    property var fftIntrospection: {{}}
    property var osciIntrospection: {{}}
    property var thdnIntrospection: {{}}
    property var rmsIntrospection: {{}}
    property var sampleIntrospection: {{}}
    property var burdenIIntrospection: {{}}
    property var burdenUIntrospection: {{}}
    property var transformer1Introspection: {{}}
    property var bleIntrospection: {{}}
    property var dspSuperIntrospection: {{}}

    function reloadIntrospection() {
        var ve = VeinEntity
        systemIntrospection = Qt.binding(function() { return ve.hasEntity("_System") ? JSON.parse(ve.getEntity("_System").INF_ModuleInterface) : {} })
        rangeIntrospection = Qt.binding(function() { return ve.hasEntity("RangeModule1") ? JSON.parse(ve.getEntity("RangeModule1").INF_ModuleInterface) : {} })
        dftIntrospection = Qt.binding(function() { return ve.hasEntity("DFTModule1") ? JSON.parse(ve.getEntity("DFTModule1").INF_ModuleInterface) : {} })
        p1m1Introspection = Qt.binding(function() { return ve.hasEntity("POWER1Module1") ? JSON.parse(ve.getEntity("POWER1Module1").INF_ModuleInterface) : {} })
        p1m2Introspection = Qt.binding(function() { return ve.hasEntity("POWER1Module2") ? JSON.parse(ve.getEntity("POWER1Module2").INF_ModuleInterface) : {} })
        p1m3Introspection = Qt.binding(function() { return ve.hasEntity("POWER1Module3") ? JSON.parse(ve.getEntity("POWER1Module3").INF_ModuleInterface) : {} })
        p1m4Introspection = Qt.binding(function() { return ve.hasEntity("POWER1Module4") ? JSON.parse(ve.getEntity("POWER1Module4").INF_ModuleInterface) : {} })
        p2m1Introspection = Qt.binding(function() { return ve.hasEntity("POWER2Module1") ? JSON.parse(ve.getEntity("POWER2Module1").INF_ModuleInterface) : {} })
        p3m1Introspection = Qt.binding(function() { return ve.hasEntity("Power3Module1") ? JSON.parse(ve.getEntity("Power3Module1").INF_ModuleInterface) : {} })
        sec1m1Introspection = Qt.binding(function() { return ve.hasEntity("SEC1Module1") ? JSON.parse(ve.getEntity("SEC1Module1").INF_ModuleInterface) : {} })
        sec1m2Introspection = Qt.binding(function() { return ve.hasEntity("SEC1Module2") ? JSON.parse(ve.getEntity("SEC1Module2").INF_ModuleInterface) : {} })
        sem1Introspection = Qt.binding(function() { return ve.hasEntity("SEM1Module1") ? JSON.parse(ve.getEntity("SEM1Module1").INF_ModuleInterface) : {} })
        spm1Introspection = Qt.binding(function() { return ve.hasEntity("SPM1Module1") ? JSON.parse(ve.getEntity("SPM1Module1").INF_ModuleInterface) : {} })
        fftIntrospection = Qt.binding(function() { return ve.hasEntity("FFTModule1") ? JSON.parse(ve.getEntity("FFTModule1").INF_ModuleInterface) : {} })
        osciIntrospection = Qt.binding(function() { return ve.hasEntity("OSCIModule1") ? JSON.parse(ve.getEntity("OSCIModule1").INF_ModuleInterface) : {} })
        thdnIntrospection = Qt.binding(function() { return ve.hasEntity("THDNModule1") ? JSON.parse(ve.getEntity("THDNModule1").INF_ModuleInterface) : {} })
        rmsIntrospection = Qt.binding(function() { return ve.hasEntity("RMSModule1") ? JSON.parse(ve.getEntity("RMSModule1").INF_ModuleInterface) : {} })
        sampleIntrospection = Qt.binding(function() { return ve.hasEntity("SampleModule1") ? JSON.parse(ve.getEntity("SampleModule1").INF_ModuleInterface) : {} })
        burdenIIntrospection = Qt.binding(function() { return ve.hasEntity("Burden1Module1") ? JSON.parse(ve.getEntity("Burden1Module1").INF_ModuleInterface) : {} })
        burdenUIntrospection = Qt.binding(function() { return ve.hasEntity("Burden1Module2") ? JSON.parse(ve.getEntity("Burden1Module2").INF_ModuleInterface) : {} })
        transformer1Introspection = Qt.binding(function() { return ve.hasEntity("Transformer1Module1") ? JSON.parse(ve.getEntity("Transformer1Module1").INF_ModuleInterface) : {} })
        bleIntrospection = Qt.binding(function() { return ve.hasEntity("BleModule1") ? JSON.parse(ve.getEntity("BleModule1").INF_ModuleInterface) : {} })
        dspSuperIntrospection = Qt.binding(function() { return ve.hasEntity("DspSuperModule1") ? JSON.parse(ve.getEntity("DspSuperModule1").INF_ModuleInterface) : {} })
    }
}
