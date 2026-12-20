file(GLOB HEADERS
    *.h
    webgl/*.h
    )

file(GLOB SOURCES
    *.cpp
    webgl/*.cpp
    )

add_library(vf-declarative-gui-lib-headless STATIC
    ${SOURCES}
    ${HEADERS}
    )

target_include_directories(vf-declarative-gui-lib-headless
    PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/webgl>
    )

target_link_libraries(vf-declarative-gui-lib-headless
    PUBLIC
    ${QTX}::Core
    ${QTX}::Network
    VeinMeta::VfFiles
    energy-graphs
    )

