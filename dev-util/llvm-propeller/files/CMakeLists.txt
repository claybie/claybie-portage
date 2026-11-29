cmake_minimum_required(VERSION 3.24)

project(propeller LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(CTest)

find_package(LLVM REQUIRED CONFIG)
# Gentoo installs the amd64 LLVM shared library in lib64.
if(TARGET LLVM)
    set_target_properties(LLVM PROPERTIES
        IMPORTED_LOCATION_RELWITHDEBINFO
            "${LLVM_INSTALL_PREFIX}/lib64/libLLVM.so"
    )
endif()
find_package(absl CONFIG REQUIRED)
find_package(Protobuf REQUIRED)

find_library(LIBELF_LIBRARIES NAMES elf REQUIRED)
find_library(LIBZ_LIBRARIES NAMES z REQUIRED)
find_library(LIBCRYPTO_LIBRARIES NAMES crypto REQUIRED)

set(LLVM_TARGETS_TO_BUILD X86)

include_directories(
	${CMAKE_CURRENT_SOURCE_DIR}
	${CMAKE_CURRENT_BINARY_DIR}
	${LLVM_INCLUDE_DIRS}
)

add_definitions(${LLVM_DEFINITIONS})

# Use the pinned Quipper source supplied by the ebuild.
configure_file(
	"${CMAKE_CURRENT_SOURCE_DIR}/CMake/Quipper/CMakeLists.quipper.txt"
	"${QUIPPER_SOURCE_DIR}/CMakeLists.txt"
	COPYONLY
)

add_subdirectory(
	"${QUIPPER_SOURCE_DIR}"
	"${CMAKE_CURRENT_BINARY_DIR}/quipper-build"
	EXCLUDE_FROM_ALL
)

# Generate Propeller protobuf sources.
file(
	GLOB_RECURSE propeller_proto_sources
	RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}"
	"${CMAKE_CURRENT_SOURCE_DIR}/propeller/*.proto"
)

add_library(propeller_protos ${propeller_proto_sources})

protobuf_generate(
	TARGET propeller_protos
	LANGUAGE cpp
)

target_link_libraries(
	propeller_protos
	PUBLIC protobuf::libprotobuf
)

add_subdirectory(propeller)

include(GNUInstallDirs)

install(
    TARGETS propeller_protos quipper_protos
    LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
)

install(
    TARGETS generate_propeller_profiles
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
)
