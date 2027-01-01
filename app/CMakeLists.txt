
if("${QT_MAJOR_VER}" STREQUAL "6")
    qt6_add_resources(RESOURCES appdata.qrc)
else()
    if("${CMAKE_BUILD_TYPE}" STREQUAL "Debug")
        qt5_add_resources(RESOURCES appdata.qrc)
    else()
        qtquick_compiler_add_resources(RESOURCES appdata.qrc)
    endif()
endif()

add_executable(vf-declarative-gui
    ${RESOURCES}
    main.cpp
    )

target_include_directories(vf-declarative-gui
    PUBLIC
    ${QWT_INCLUDE_DIRS}
    )

# Forward QtWebGLPlugin plugin directory for development (debug build)
get_filename_component(WEBGL_LIBRARY_DIR "${QtWebGLPlugin_DIR}/../.." ABSOLUTE)
set(WEBGL_PLUGIN_DIR "${WEBGL_LIBRARY_DIR}/plugins/platforms")
target_compile_definitions(vf-declarative-gui PRIVATE WEBGL_PLUGIN_DIR="${WEBGL_PLUGIN_DIR}")

target_link_libraries(vf-declarative-gui
    PRIVATE
    ${QTX}::GuiPrivate
    vf-declarative-gui-lib
    Zera::zera-json-settings
    qrcode-qml
    qwebglclientmonitor
    )

target_compile_definitions(vf-declarative-gui PRIVATE $<$<CONFIG:Debug>:QT_QML_DEBUG>)

install(TARGETS vf-declarative-gui
    EXPORT vf-declarative-gui
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    )

