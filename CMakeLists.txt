cmake_minimum_required(VERSION 3.30)
project(tiny_deps)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(APPLE)
    enable_language(OBJC)
    enable_language(OBJCXX)

    set(SKIA_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia)
    set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/mac/lib)

    add_library(skia STATIC IMPORTED GLOBAL)
    set_target_properties(skia PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/libskia.a
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )

    set(SKIA_WINDOW_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia/tools/window)
    add_library(skia-window-contexts STATIC
        ${SKIA_WINDOW_SOURCES}/mac/GaneshMetalWindowContext_mac.h
        ${SKIA_WINDOW_SOURCES}/mac/GaneshMetalWindowContext_mac.mm
        ${SKIA_WINDOW_SOURCES}/mac/MacWindowGLUtils.h
        ${SKIA_WINDOW_SOURCES}/mac/MacWindowInfo.h
        ${SKIA_WINDOW_SOURCES}/DisplayParams.h
        ${SKIA_WINDOW_SOURCES}/MetalWindowContext.h
        ${SKIA_WINDOW_SOURCES}/MetalWindowContext.mm
        ${SKIA_WINDOW_SOURCES}/WindowContext.cpp
        ${SKIA_WINDOW_SOURCES}/WindowContext.h
    )
    target_link_libraries(skia-window-contexts PRIVATE skia)
elseif(WIN32)
    set(SKIA_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia)
    if(CMAKE_BUILD_TYPE STREQUAL "Debug")
        set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/win/x64/Debug)
    else()
        set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/win/x64/Release)
    endif()

    add_library(skia STATIC IMPORTED GLOBAL)
    set_target_properties(skia PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/libskia.lib
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )

    # On Windows we have to keep our own copy of the D3D window context.
    # I couldn't figure out how to make it so it has SK_DIRECT3D defined.
    set(SKIA_TOOLS_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia/tools)
    add_library(skia-window-contexts STATIC
        ${SKIA_TOOLS_DIR}/gpu/d3d/D3DTestUtils.cpp
        ${SKIA_TOOLS_DIR}/gpu/d3d/D3DTestUtils.h
        ${SKIA_TOOLS_DIR}/window/win/WindowContextFactory_win.h
        ${SKIA_TOOLS_DIR}/window/DisplayParams.h
        ${SKIA_TOOLS_DIR}/window/WindowContext.cpp
        ${SKIA_TOOLS_DIR}/window/WindowContext.h
        source/D3D12WindowContext_win.cpp
    )
    target_compile_definitions(skia-window-contexts PRIVATE NOMINMAX)
    target_link_libraries(skia-window-contexts PRIVATE skia)
endif()