file(GLOB HEADERS
    *.h
    itemmodels/*.h
    itemmodels/EMOB/*.h
    itemmodels/LEM_DC/*.h
    )

file(GLOB SOURCES
    *.cpp
    itemmodels/*.cpp
    itemmodels/EMOB/*.cpp
    itemmodels/LEM_DC/*.cpp
    )

add_library(vf-declarative-gui-lib STATIC
    ${SOURCES}
    ${HEADERS}
    )

target_include_directories(vf-declarative-gui-lib
    PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/itemmodels>
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/itemmodels/EMOB>
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/itemmodels/LEM_DC>
    )

# Forward QtWebGLPlugin plugin directory for development (debug build)
get_filename_component(WEBGL_LIBRARY_DIR "${QtWebGLPlugin_DIR}/../.." ABSOLUTE)
set(WEBGL_PLUGIN_DIR "${WEBGL_LIBRARY_DIR}/plugins/platforms")
target_compile_definitions(vf-declarative-gui-lib PRIVATE WEBGL_PLUGIN_DIR="${WEBGL_PLUGIN_DIR}")

target_link_libraries(vf-declarative-gui-lib
    PUBLIC
    zera-json-qml
    ${QTX}::Core
    ${QTX}::Quick
    ${QTX}::QuickControls2
    ${QTX}::DBus
    ${QTX}::Xml
    vf-declarative-gui-lib-headless
    Zera::VfEvent
    Zera::VfComponent
    Zera::VfNet2
    Zera::VfTcp
    Zera::VfQml
    "-Wl,--no-as-needed"
    Zera::zerafa
    Zera::anmlib
    Zera::vector-diagram-lib
    SortFilterProxyModel::SortFilterProxyModel
    ZeraTranslation::ZeraTranslation
    Zera::zeracomponents
    Zera::qmlhelpers
    Zera::zeraveincomponents
    Zera::qwtcharts
    Zera::ZVKeyboardLayout
    "-Wl,--as-needed"
    #Other Libs
    ${QWT_LIBRARIES}
    FontAweSomeQml::FontAweSomeQml
    )

