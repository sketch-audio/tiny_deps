function(setup_aaxsdk)
    if (CMAKE_SYSTEM_NAME STREQUAL "iOS")
        return()
    endif()
    
    # AAX SDK prebuilt target
    set(AAX_PREBUILT_DIR ${CMAKE_CURRENT_SOURCE_DIR}/prebuilt/aax-sdk/Libs/AAXLibrary)
    set(AAX_PREBUILT_TARGET aaxsdk_prebuilt)
    add_library(${AAX_PREBUILT_TARGET} STATIC IMPORTED GLOBAL)

    if(APPLE)
        set(AAX_LIB_NAME_DEBUG "libAAXLibrary.a")
        set(AAX_LIB_NAME_RELEASE "libAAXLibrary.a")
    elseif(WIN32)
        set(AAX_LIB_NAME_DEBUG "AAXLibrary.lib")
        set(AAX_LIB_NAME_RELEASE "AAXLibrary.lib")
    endif()

    set_target_properties(${AAX_PREBUILT_TARGET} PROPERTIES
        IMPORTED_LOCATION_DEBUG ${AAX_PREBUILT_DIR}/Debug/${AAX_LIB_NAME_DEBUG}
        IMPORTED_LOCATION_RELEASE ${AAX_PREBUILT_DIR}/Release/${AAX_LIB_NAME_RELEASE}
        IMPORTED_LOCATION_MINSIZEREL ${AAX_PREBUILT_DIR}/Release/${AAX_LIB_NAME_RELEASE}
        IMPORTED_LOCATION_RELWITHDEBINFO ${AAX_PREBUILT_DIR}/Release/${AAX_LIB_NAME_RELEASE}
    )

    # AAX SDK pass-through target
    set(AAX_SDK_ROOT ${CMAKE_CURRENT_SOURCE_DIR}/third_party/aax-sdk)
    set(AAX_SDK_TARGET aaxsdk)
    add_library(${AAX_SDK_TARGET} INTERFACE)

    target_include_directories(${AAX_SDK_TARGET} SYSTEM INTERFACE
        ${AAX_SDK_ROOT}/Interfaces
        ${AAX_SDK_ROOT}/Interfaces/ACF
    )

    target_link_libraries(${AAX_SDK_TARGET} INTERFACE ${AAX_PREBUILT_TARGET})

    set_target_properties(${AAX_SDK_TARGET} PROPERTIES
        AAX_SDK_ICON_PATH ${AAX_SDK_ROOT}/Utilities/PlugIn.ico
    )

    add_library(tiny::aaxsdk ALIAS ${AAX_SDK_TARGET})
endfunction()

function(add_aax_exports_source target)
    set(AAX_SDK_ROOT ${CMAKE_CURRENT_FUNCTION_LIST_DIR}/../third_party/aax-sdk)
    target_sources(${target} PRIVATE ${AAX_SDK_ROOT}/Interfaces/AAX_Exports.cpp)
endfunction()
