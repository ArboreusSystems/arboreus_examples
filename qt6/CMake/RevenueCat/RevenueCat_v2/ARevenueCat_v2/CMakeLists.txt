cmake_minimum_required(VERSION 3.16)


## ----------------------------------------
## Global settings

set(A_NAME_TARGET ARevenueCat_v2)
set(A_PREFIX A_${A_NAME_TARGET})


## ----------------------------------------
## Project settings

project(${A_NAME_TARGET} LANGUAGES CXX)

if(IOS)
	enable_language(OBJCXX)
endif()

set(CMAKE_AUTOMOC ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

option(A_OPTION_USING_PCH "${A_NAME_TARGET} using PCH support" ON)


## ----------------------------------------
## Library variables

set(${A_PREFIX}_DIR_ROOT ${CMAKE_CURRENT_SOURCE_DIR})
set(${A_PREFIX}_DIR_PLATFORMS ${${A_PREFIX}_DIR_ROOT}/Platforms)

set(${A_PREFIX}_GLOBAL_CONF "${${A_PREFIX}_DIR_ROOT}/../../RevenueCat.conf.cmake")
if(EXISTS ${${A_PREFIX}_GLOBAL_CONF})
	include(${${A_PREFIX}_GLOBAL_CONF})
	message(STATUS "Added global configuration file: " ${${A_PREFIX}_GLOBAL_CONF})
else()
	message(FATAL_ERROR "No global configuration file: " ${${A_PREFIX}_GLOBAL_CONF})
endif()

set(${A_PREFIX}_SOURCES)
set(${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PUBLIC)
set(${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PRIVATE)
set(${A_PREFIX}_SOURCES_HEADERS)
set(${A_PREFIX}_SOURCES_CPP)
set(${A_PREFIX}_SOURCES_RESOURCES)

set(${A_PREFIX}_INCLUDE_DIR_PUBLIC)
set(${A_PREFIX}_INCLUDE_DIR_PRIVATE)


## ----------------------------------------
## Library sources

set(${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PUBLIC
	${${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PUBLIC}
	arevenuecat_pch.h
)

set(${A_PREFIX}_SOURCES_HEADERS
	${${A_PREFIX}_SOURCES_HEADERS}
	revenue.conf.h
	arevenuecat.h
	arevenuecatdatamodels.h
	Driver/arevenuecatdriver.h
)

set(${A_PREFIX}_SOURCES_CPP
	${${A_PREFIX}_SOURCES_CPP}
	arevenuecat.cpp
	Driver/arevenuecatdriver.cpp
)

set(${A_PREFIX}_SOURCES
	${${A_PREFIX}_SOURCES}
	${${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PRIVATE}
	${${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PUBLIC}
	${${A_PREFIX}_SOURCES_HEADERS}
	${${A_PREFIX}_SOURCES_CPP}
	${${A_PREFIX}_SOURCES_RESOURCES}
)

set(${A_PREFIX}_INCLUDE_DIR_PUBLIC
	${${A_PREFIX}_INCLUDE_DIR_PUBLIC}
	${${A_PREFIX}_DIR_ROOT}
	${${A_PREFIX}_DIR_ROOT}/Driver
)

if(IOS)

	set(${A_PREFIX}_SOURCES_OBJ_CPP_HEADERS
		${${A_PREFIX}_SOURCES_OBJ_CPP_HEADERS}
		Driver/arevenuecatdriverios.h
		Driver/arevenuecatdriveriosnative.h
	)

	set(${A_PREFIX}_SOURCES_OBJ_CPP
		${${A_PREFIX}_SOURCES_OBJ_CPP}
		Driver/arevenuecatdriverios.mm
	)

	set(${A_PREFIX}_SOURCES
		${${A_PREFIX}_SOURCES}
		${${A_PREFIX}_SOURCES_OBJ_CPP_HEADERS}
		${${A_PREFIX}_SOURCES_OBJ_CPP}
	)

endif()

if(ANDROID)

	set(${A_PREFIX}_ANDROID_DIR ${${A_PREFIX}_DIR_PLATFORMS}/Android)
	set(${A_PREFIX}_ANDROID_DIR_SOURCES ${${A_PREFIX}_ANDROID_DIR}/src)

	set(${A_PREFIX}_SOURCES_ANDROID_HEADERS
		${${A_PREFIX}_SOURCES_ANDROID_HEADERS}
		Driver/arevenuecatdriverandroid.h
	)

	set(${A_PREFIX}_SOURCES_ANDROID_CPP
		${${A_PREFIX}_SOURCES_ANDROID_CPP}
		Driver/arevenuecatdriverandroid.cpp
	)

	set(${A_PREFIX}_SOURCES_ANDROID_JAVA
		${${A_PREFIX}_ANDROID_DIR_SOURCES}/systems/arboreus/ARevenueNative/ARevenueBridge.java
	)

	set(${A_PREFIX}_SOURCES_ANDROID_PACKAGE
		${${A_PREFIX}_ANDROID_DIR}/arevenuecat.gradle
		${${A_PREFIX}_ANDROID_DIR}/proguard-arevenuecat.pro
	)

	# Files and directories to symlink into the application's Android package
	# source dir, relative to ${A_PREFIX}_ANDROID_DIR
	set(${A_PREFIX}_ANDROID_PACKAGE_FILES
		src/systems/arboreus/ARevenueNative
		libs/purchases-defaults-release.aar
		arevenuecat.gradle
		proguard-arevenuecat.pro
	)

	set(${A_PREFIX}_SOURCES
		${${A_PREFIX}_SOURCES}
		${${A_PREFIX}_SOURCES_ANDROID_HEADERS}
		${${A_PREFIX}_SOURCES_ANDROID_CPP}
		${${A_PREFIX}_SOURCES_ANDROID_JAVA}
		${${A_PREFIX}_SOURCES_ANDROID_PACKAGE}
	)

endif()


## ----------------------------------------
## RevenueCat configuration header

set(${A_PREFIX}_SOURCES_GLOBAL_CONFIG_HEADER ${${A_PREFIX}_DIR_ROOT}/revenue.conf.h)

if(IOS)

	write_file(${${A_PREFIX}_SOURCES_GLOBAL_CONFIG_HEADER}
		"#ifndef REVENUECAT_CONF_H\n"
		"#define REVENUECAT_CONF_H\n"
		"#define _A_ID_APLICATION_REVENUECAT \"${A_CONF_IOS_ID_APLICATION_REVENUECAT}\"\n"
		"#endif\n"
	)

endif()

if(ANDROID)

	write_file(${${A_PREFIX}_SOURCES_GLOBAL_CONFIG_HEADER}
		"#ifndef REVENUECAT_CONF_H\n"
		"#define REVENUECAT_CONF_H\n"
		"#define _A_ID_APLICATION_REVENUECAT \"${A_CONF_ANDROID_ID_APPLICATION_REVENUECAT}\"\n"
		"#endif\n"
	)

endif()


## ----------------------------------------
## Qt settings

find_package(Qt6 REQUIRED COMPONENTS Core)

add_library(${A_NAME_TARGET} STATIC ${${A_PREFIX}_SOURCES})

target_link_libraries(${A_NAME_TARGET}
	PUBLIC
		Qt6::Core
		ALogger
)

target_include_directories(${A_NAME_TARGET}
	PUBLIC ${${A_PREFIX}_INCLUDE_DIR_PUBLIC}
	PRIVATE ${${A_PREFIX}_INCLUDE_DIR_PRIVATE}
)


## ----------------------------------------
## RevenueCat iOS framework settings

if(IOS)

	set(${A_PREFIX}_PATH_REVENUECAT_FRAMEWORK "${A_CONF_IOS_PATH_REVENUECAT_FRAMEWORK}")

	if(CMAKE_OSX_SYSROOT MATCHES "iphonesimulator")
		set(${A_PREFIX}_DIR_CURRENT_REVENUECAT "${${A_PREFIX}_PATH_REVENUECAT_FRAMEWORK}/Simulator")
		set(${A_PREFIX}_PATH_CHOSEN_REVENUECAT "${${A_PREFIX}_PATH_REVENUECAT_FRAMEWORK}/Simulator/RevenueCat.framework")
	else()
		set(${A_PREFIX}_DIR_CURRENT_REVENUECAT "${${A_PREFIX}_PATH_REVENUECAT_FRAMEWORK}/Device")
		set(${A_PREFIX}_PATH_CHOSEN_REVENUECAT "${${A_PREFIX}_PATH_REVENUECAT_FRAMEWORK}/Device/RevenueCat.framework")
	endif()
	if(NOT EXISTS "${${A_PREFIX}_PATH_CHOSEN_REVENUECAT}")
		message(FATAL_ERROR "No RevenueCat framework: ${${A_PREFIX}_PATH_CHOSEN_REVENUECAT}")
	endif()

	target_compile_options(${A_NAME_TARGET}
		PRIVATE
			"-F${${A_PREFIX}_DIR_CURRENT_REVENUECAT}"
			"-fmodules"
			"-fcxx-modules"
	)

	target_link_options(${A_NAME_TARGET}
		INTERFACE
			"-F${${A_PREFIX}_DIR_CURRENT_REVENUECAT}"
			"-Wl,-rpath,@executable_path/Frameworks"
	)

	set_target_properties(${A_NAME_TARGET}
		PROPERTIES
			XCODE_ATTRIBUTE_FRAMEWORK_SEARCH_PATHS "${${A_PREFIX}_DIR_CURRENT_REVENUECAT}"
			XCODE_ATTRIBUTE_CLANG_ENABLE_MODULES "YES"
			# Read by the application to embed the framework and set its search path
			A_REVENUECAT_FRAMEWORK_DIR "${${A_PREFIX}_DIR_CURRENT_REVENUECAT}"
			A_REVENUECAT_FRAMEWORK_PATH "${${A_PREFIX}_PATH_CHOSEN_REVENUECAT}"
	)

	target_link_libraries(${A_NAME_TARGET}
		PUBLIC
			"${${A_PREFIX}_PATH_CHOSEN_REVENUECAT}"
			"-framework StoreKit"
			"-framework SystemConfiguration"
			"-framework Security"
			"-framework Foundation"
			"-framework UIKit"
			"-framework CFNetwork"
	)

	message(STATUS "Configured RevenueCat.framework")

endif()


## ----------------------------------------
## RevenueCat Android package settings

if(ANDROID)

	set_target_properties(${A_NAME_TARGET}
		PROPERTIES
			# Read by the application (fACreateSymlinksFromTarget) and symlinked
			# into its Android package source dir: base dir + paths relative to it
			A_ANDROID_PACKAGE_SOURCE_DIR "${${A_PREFIX}_ANDROID_DIR}"
			A_ANDROID_PACKAGE_FILES "${${A_PREFIX}_ANDROID_PACKAGE_FILES}"
	)

endif()


## ----------------------------------------
## Precompiled headers settings

if(
	NOT ${${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PRIVATE} EQUAL "" OR
	NOT ${${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PUBLIC} EQUAL ""
)
	if(CMAKE_VERSION VERSION_GREATER_EQUAL 3.16 AND A_OPTION_USING_PCH)
		message(STATUS "Using PCH for ${A_NAME_TARGET}")
		target_precompile_headers(${A_NAME_TARGET}
			PRIVATE ${${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PRIVATE}
			PUBLIC ${${A_PREFIX}_SOURCES_PRECOMPILED_HEADERS_PUBLIC}
		)
		set(CMAKE_PCH_INSTANTIATE_TEMPLATES ON)
	else()
		message(STATUS "No PCH for ${A_NAME_TARGET}")
	endif()
endif()
