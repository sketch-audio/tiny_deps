function(setup_skia)
    if(APPLE)
        enable_language(OBJC)
        enable_language(OBJCXX)

        set(SKIA_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia)

        if (CMAKE_SYSTEM_NAME STREQUAL "iOS")
            set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/ios/lib/arm64)
        else()
            set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/mac/lib)
        endif()

        set(PATHOPS_LIB "libpathops.a")
        set(SKIA_LIB "libskia.a")
        set(SKOTTIE_LIB "libskottie.a")
        set(SKPARAGRAPH_LIB "libskparagraph.a")
        set(SKSG_LIB "libsksg.a")
        set(SKSHAPER_LIB "libskshaper.a")
        set(SKUNICODE_CORE_LIB "libskunicode_core.a")
        set(SKUNICODE_LIB "libskunicode_libgrapheme.a")
        set(SVG_LIB "libsvg.a")
    elseif(EMSCRIPTEN)
        set(SKIA_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia)
        if(TINY_WEB_VARIANT STREQUAL "nonisolated")
            set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/web-nonisolated/lib) # build-skia-web.sh nonisolated
        else()
            set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/web/lib) # build-skia-web.sh
        endif()

        set(PATHOPS_LIB "libpathops.a")
        set(SKIA_LIB "libskia.a")
        set(SKOTTIE_LIB "libskottie.a")
        set(SKPARAGRAPH_LIB "libskparagraph.a")
        set(SKSG_LIB "libsksg.a")
        set(SKSHAPER_LIB "libskshaper.a")
        set(SKUNICODE_CORE_LIB "libskunicode_core.a")
        set(SKUNICODE_LIB "libskunicode_libgrapheme.a")
        set(SVG_LIB "libsvg.a")
    elseif(WIN32)
        set(SKIA_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/src/skia)

        if(CMAKE_BUILD_TYPE STREQUAL "Debug")
            set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/win/x64/Debug)
        else()
            set(SKIA_LIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/build/win/x64/Release)
        endif()

        set(PATHOPS_LIB "pathops.lib")
        set(SKIA_LIB "skia.lib")
        set(SKOTTIE_LIB "skottie.lib")
        set(SKPARAGRAPH_LIB "skparagraph.lib")
        set(SKSG_LIB "sksg.lib")
        set(SKSHAPER_LIB "skshaper.lib")
        set(SKUNICODE_CORE_LIB "skunicode_core.lib")
        set(SKUNICODE_LIB "skunicode_libgrapheme.lib")
        set(SVG_LIB "svg.lib")
    endif()

    # Skia
    add_library(skia STATIC IMPORTED GLOBAL)
    set_target_properties(skia PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/${SKIA_LIB}
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
        # Every build here is is_debug = false (the Windows Debug one differs only in its CRT). Without this, a Debug
        # consumer (no NDEBUG) gets SK_DEBUG from SkTypes.h, and the inline code in Skia's headers disagrees with the
        # library: SkRefCntBase's destructor asserts on objects the library disposed of (fRefCnt was 0).
        INTERFACE_COMPILE_DEFINITIONS SK_RELEASE
    )

    # Skia SVG
    add_library(skia_svg STATIC IMPORTED GLOBAL)
    set_target_properties(skia_svg PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/${SVG_LIB}
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )

    # pathops
    add_library(pathops STATIC IMPORTED GLOBAL)
    set_target_properties(pathops PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/${PATHOPS_LIB}
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )

    # skshaper
    add_library(skshaper STATIC IMPORTED GLOBAL)
    set_target_properties(skshaper PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/${SKSHAPER_LIB}
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )

    # skunicode core
    add_library(skunicode_core STATIC IMPORTED GLOBAL)
    set_target_properties(skunicode_core PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/${SKUNICODE_CORE_LIB}
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )

    # skunicode libgrapheme
    add_library(skunicode_libgrapheme STATIC IMPORTED GLOBAL)
    set_target_properties(skunicode_libgrapheme PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/${SKUNICODE_LIB}
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )

    # skparagraph (shaping is HarfBuzz, compiled into skshaper; unicode is libgrapheme, no ICU tables)
    add_library(skparagraph STATIC IMPORTED GLOBAL)
    set_target_properties(skparagraph PROPERTIES
        IMPORTED_LOCATION ${SKIA_LIB_DIR}/${SKPARAGRAPH_LIB}
        INTERFACE_INCLUDE_DIRECTORIES ${SKIA_INCLUDE_DIR}
    )
    #---

    target_link_libraries(skia INTERFACE pathops)
    target_link_libraries(skia_svg INTERFACE skshaper)
    target_link_libraries(skshaper INTERFACE skunicode_core skunicode_libgrapheme skia)
    target_link_libraries(skparagraph INTERFACE skshaper)

    add_library(tiny::skia ALIAS skia)
    add_library(tiny::skia_svg ALIAS skia_svg)
    add_library(tiny::skparagraph ALIAS skparagraph)
endfunction()