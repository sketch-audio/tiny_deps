function(setup_clap)
    if (CMAKE_SYSTEM_NAME STREQUAL "iOS" OR EMSCRIPTEN)
        return()
    endif()

    set(CLAP_SDK_ROOT ${CMAKE_CURRENT_SOURCE_DIR}/third_party/clap)
    set(CLAP_SDK_TARGET clap)
    add_library(${CLAP_SDK_TARGET} INTERFACE)
    target_include_directories(${CLAP_SDK_TARGET} SYSTEM INTERFACE
        ${CLAP_SDK_ROOT}/include
    )
    add_library(tiny::clap ALIAS ${CLAP_SDK_TARGET})

    set(CLAP_HELPERS_ROOT ${CMAKE_CURRENT_SOURCE_DIR}/third_party/clap-helpers)
    set(CLAP_HELPERS_TARGET clap-helpers)
    add_library(${CLAP_HELPERS_TARGET} INTERFACE)
    target_include_directories(${CLAP_HELPERS_TARGET} SYSTEM INTERFACE
        ${CLAP_HELPERS_ROOT}/include
    )
    add_library(tiny::clap-helpers ALIAS ${CLAP_HELPERS_TARGET})
endfunction()