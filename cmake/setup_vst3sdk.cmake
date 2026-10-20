function(setup_vst3sdk)
    if (CMAKE_SYSTEM_NAME STREQUAL "iOS" OR EMSCRIPTEN)
        return()
    endif()

    set(VST3_SDK_ROOT ${CMAKE_CURRENT_SOURCE_DIR}/third_party/vst3sdk)

    set(SMTG_ENABLE_VST3_PLUGIN_EXAMPLES OFF CACHE INTERNAL "")
    set(SMTG_ENABLE_VST3_HOSTING_EXAMPLES ON CACHE INTERNAL "")
    set(SMTG_ENABLE_VSTGUI_SUPPORT OFF CACHE INTERNAL "")
    if(WIN32)
        set(SMTG_USE_STATIC_CRT ON CACHE INTERNAL "")
    endif()

    add_subdirectory(${VST3_SDK_ROOT} ${CMAKE_CURRENT_BINARY_DIR}/vst3sdk EXCLUDE_FROM_ALL)

    set(VST3_SDK_TARGET vst3sdk)

    add_library(${VST3_SDK_TARGET} INTERFACE)
    target_link_libraries(${VST3_SDK_TARGET} INTERFACE sdk)

    # Suppress some warnings from the VST3 headers.
    get_target_property(_smtg_includes sdk INTERFACE_INCLUDE_DIRECTORIES)
    target_include_directories(${VST3_SDK_TARGET} SYSTEM INTERFACE ${_smtg_includes})

    add_library(tiny::vst3sdk ALIAS ${VST3_SDK_TARGET})
endfunction()

function(tiny_add_vst3_main target)
    set(VST3_SDK_ROOT ${CMAKE_CURRENT_FUNCTION_LIST_DIR}/../third_party/vst3sdk)
    if(APPLE)
        target_sources(${target} PRIVATE ${VST3_SDK_ROOT}/public.sdk/source/main/macmain.cpp)
    elseif(WIN32)
        target_sources(${target} PRIVATE ${VST3_SDK_ROOT}/public.sdk/source/main/dllmain.cpp)
    endif()
endfunction()