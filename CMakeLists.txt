cmake_minimum_required(VERSION 3.30)
project(tiny_deps)

include(cmake/setup_aaxsdk.cmake)
include(cmake/setup_ausdk.cmake)
include(cmake/setup_clap.cmake)
include(cmake/setup_skia.cmake)
include(cmake/setup_vst3sdk.cmake)

setup_aaxsdk()
setup_ausdk()
setup_clap()
setup_skia()
setup_vst3sdk()