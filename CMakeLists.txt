cmake_minimum_required(VERSION 3.16)
project(teensy_loader_cli VERSION 1.0.0 LANGUAGES C)

# Set C standard
set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)

# Compiler flags
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -O2 -Wall")

# Add the executable
add_executable(teensy_loader_cli teensy_loader_cli.c)

# Platform-specific configuration
if(WIN32)
    # Windows configuration
    target_compile_definitions(teensy_loader_cli PRIVATE USE_WIN32)
    target_link_libraries(teensy_loader_cli PRIVATE hid setupapi winmm)

    # Strip symbols in release builds
    if(CMAKE_BUILD_TYPE STREQUAL "Release")
        target_link_options(teensy_loader_cli PRIVATE -s)
    endif()

elseif(UNIX AND NOT APPLE)
    # Linux/FreeBSD configuration
    target_compile_definitions(teensy_loader_cli PRIVATE USE_LIBUSB)

    # Find libusb
    find_library(USB_LIBRARY usb REQUIRED)
    target_link_libraries(teensy_loader_cli PRIVATE ${USB_LIBRARY})

    # Strip symbols in release builds
    if(CMAKE_BUILD_TYPE STREQUAL "Release")
        target_link_options(teensy_loader_cli PRIVATE -s)
    endif()

elseif(APPLE)
    # macOS configuration
    option(USE_LIBUSB "Use libusb instead of IOKit" OFF)

    if(USE_LIBUSB)
        target_compile_definitions(teensy_loader_cli PRIVATE USE_LIBUSB MACOSX)
        find_library(USB_LIBRARY usb REQUIRED)
        target_link_libraries(teensy_loader_cli PRIVATE ${USB_LIBRARY})
    else()
        target_compile_definitions(teensy_loader_cli PRIVATE USE_APPLE_IOKIT)
        find_library(IOKIT_FRAMEWORK IOKit REQUIRED)
        find_library(COREFOUNDATION_FRAMEWORK CoreFoundation REQUIRED)
        target_link_libraries(teensy_loader_cli PRIVATE
                ${IOKIT_FRAMEWORK}
                ${COREFOUNDATION_FRAMEWORK}
        )
    endif()

    # Strip symbols in release builds
    if(CMAKE_BUILD_TYPE STREQUAL "Release")
        target_link_options(teensy_loader_cli PRIVATE -s)
    endif()

elseif(CMAKE_SYSTEM_NAME MATCHES "BSD")
    # BSD configuration
    target_compile_definitions(teensy_loader_cli PRIVATE USE_UHID)

    # Strip symbols in release builds
    if(CMAKE_BUILD_TYPE STREQUAL "Release")
        target_link_options(teensy_loader_cli PRIVATE -s)
    endif()
endif()

# Set default build type to Release if not specified
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

# Print build information
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "Target platform: ${CMAKE_SYSTEM_NAME}")