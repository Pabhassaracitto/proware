cmake_minimum_required(VERSION 3.22.1)

project("nanowave_audio")

# Define Superpowered path
set(SUPERPOWERED_PATH ${CMAKE_CURRENT_SOURCE_DIR}/superpowered)

# Include directories
include_directories(${SUPERPOWERED_PATH})

# Determine ABI and set library path
if(${ANDROID_ABI} STREQUAL "arm64-v8a")
    set(SUPERPOWERED_LIB ${SUPERPOWERED_PATH}/libSuperpoweredAndroidarm64-v8a.a)
elseif(${ANDROID_ABI} STREQUAL "armeabi-v7a")
    set(SUPERPOWERED_LIB ${SUPERPOWERED_PATH}/libSuperpoweredAndroidarmeabi-v7a.a)
elseif(${ANDROID_ABI} STREQUAL "x86_64")
    set(SUPERPOWERED_LIB ${SUPERPOWERED_PATH}/libSuperpoweredAndroidX86_64.a)
endif()

# Add the main shared library
# IMPORTANT: Added SuperpoweredAndroidAudioIO.cpp here. 
# Make sure this file exists in your cpp folder (from SDK examples).
add_library(
        nanowave_audio 
        SHARED 
        native-audio-bridge.cpp
        SuperpoweredAndroidAudioIO.cpp 
)

# Link libraries
target_link_libraries(
        nanowave_audio
        ${SUPERPOWERED_LIB}
        log
        android
        OpenSLES
)
