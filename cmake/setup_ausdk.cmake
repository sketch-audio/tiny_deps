function(setup_ausdk)
    if(APPLE AND NOT CMAKE_SYSTEM_NAME STREQUAL "iOS")
        # Audio Unit SDK prebuilt target
        set(AU_SDK_PREBUILT_DIR ${CMAKE_CURRENT_SOURCE_DIR}/prebuilt/AudioUnitSDK)
        set(AU_SDK_PREBUILT_TARGET ausdk_prebuilt)
        add_library(${AU_SDK_PREBUILT_TARGET} STATIC IMPORTED GLOBAL)

        set(AU_LIB_NAME "libAudioUnitSDK.a")

        set_target_properties(${AU_SDK_PREBUILT_TARGET} PROPERTIES
            IMPORTED_LOCATION_DEBUG ${AU_SDK_PREBUILT_DIR}/Debug/${AU_LIB_NAME}
            IMPORTED_LOCATION_RELEASE ${AU_SDK_PREBUILT_DIR}/Release/${AU_LIB_NAME}
            IMPORTED_LOCATION_MINSIZEREL ${AU_SDK_PREBUILT_DIR}/Release/${AU_LIB_NAME}
            IMPORTED_LOCATION_RELWITHDEBINFO ${AU_SDK_PREBUILT_DIR}/Release/${AU_LIB_NAME}
        )

        # Audio Unit SDK pass-through target
        set(AU_SDK_ROOT ${CMAKE_CURRENT_SOURCE_DIR}/third_party/AudioUnitSDK)
        set(AU_SDK_TARGET ausdk)
        add_library(${AU_SDK_TARGET} INTERFACE)

        target_include_directories(${AU_SDK_TARGET} SYSTEM INTERFACE
            ${AU_SDK_ROOT}/include
        )

        target_link_libraries(${AU_SDK_TARGET} INTERFACE ${AU_SDK_PREBUILT_TARGET})
        target_link_libraries(${AU_SDK_TARGET} INTERFACE "-framework AudioToolbox -framework CoreFoundation")

        add_library(tiny::ausdk ALIAS ${AU_SDK_TARGET})
    endif()
endfunction()