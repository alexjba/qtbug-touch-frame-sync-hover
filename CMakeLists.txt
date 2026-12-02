cmake_minimum_required(VERSION 3.21)
project(TouchHoldRepro LANGUAGES CXX)
find_package(Qt6 REQUIRED COMPONENTS Gui Quick)
qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(TouchHoldRepro main.cpp)
qt_add_qml_module(TouchHoldRepro URI Repro QML_FILES Main.qml)
target_link_libraries(TouchHoldRepro PRIVATE Qt6::Gui Qt6::Quick)
