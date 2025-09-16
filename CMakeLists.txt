cmake_minimum_required(VERSION 3.30)
project(tiny_deps)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(APPLE)
    enable_language(OBJC)
    enable_language(OBJCXX)

    if (CMAKE_SYSTEM_NAME STREQUAL "iOS")
        set(SKIA_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia)
        set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/ios/lib/arm64)

        add_library(skia STATIC IMPORTED GLOBAL)
        set_target_properties(skia PROPERTIES
            IMPORTED_LOCATION ${SKIA_LIB_DIR}/libskia.a
            INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
        )
    else()
        set(SKIA_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia)
        set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/mac/lib)

        add_library(skia STATIC IMPORTED GLOBAL)
        set_target_properties(skia PROPERTIES
            IMPORTED_LOCATION ${SKIA_LIB_DIR}/libskia.a
            INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
        )
    endif()    
elseif(WIN32)
    set(SKIA_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia)
    if(CMAKE_BUILD_TYPE STREQUAL "Debug")
        set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/win/x64/Debug)
    else()
        set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/win/x64/Release)
    endif()

    add_library(skia STATIC IMPORTED GLOBAL)
    set_target_properties(skia PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/skia.lib
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )
endif()