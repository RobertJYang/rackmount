cmake_minimum_required(VERSION 3.14)
set(CMAKE_VERBOSE_MAKEFILE ON)

project(rackmount)
set(BUILD_DIR temp)

if (EXISTS "${CMAKE_BINARY_DIR}/conanbuildinfo.cmake")
    include(${CMAKE_BINARY_DIR}/conanbuildinfo.cmake)
    conan_basic_setup()
endif()

foreach(INTERFACE redfish web_backend cli snmp)
    install(DIRECTORY interface_config/${INTERFACE}/ DESTINATION opt/bmc/apps/${INTERFACE}/interface_config OPTIONAL PATTERN "README.md" EXCLUDE)
endforeach()
