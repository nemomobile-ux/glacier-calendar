cmake_minimum_required(VERSION 3.6.0)

project(glacier-calendar
        VERSION 0.1
        DESCRIPTION "The Glacier calendar application")

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_INSTALL_PREFIX /usr)

set(CMAKE_INCLUDE_CURRENT_DIR ON)

include(FeatureSummary)
include(GNUInstallDirs)

set(QT_MIN_VERSION "6.0")
find_package(Qt6 COMPONENTS Gui Qml Quick LinguistTools REQUIRED)
find_package(Glacier 0.9 COMPONENTS App REQUIRED)

add_subdirectory(src)

option(BUILD_TESTS "Build the tests" OFF)
if(BUILD_TESTS)
	enable_testing()
	add_subdirectory(tests)
endif()

# Translations
file(GLOB TS_FILES translations/*.ts)
qt_add_translation(QM_FILES ${TS_FILES})
add_custom_target(translations DEPENDS ${QM_FILES})
add_dependencies(glacier-calendar translations)

install(FILES ${QM_FILES}
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-calendar/translations)

install(FILES glacier-calendar.desktop
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/applications)
install(DIRECTORY icons
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-calendar)
install(DIRECTORY widgets/agenda
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-home/widgets)
