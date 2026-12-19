cmake_minimum_required (VERSION 2.6...4.0)

project(mcpelauncher-updates LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
option(MCPELAUNCHER_UPDATES_STANDALONE "Skip the PairIP JNI bridge for non-Android hosts" OFF)

find_library(log-lib log)

add_library(mcpelauncher-updates SHARED src/main.cpp)
if(MCPELAUNCHER_UPDATES_STANDALONE)
  target_compile_definitions(mcpelauncher-updates PRIVATE MCPELAUNCHER_UPDATES_STANDALONE)
endif()
