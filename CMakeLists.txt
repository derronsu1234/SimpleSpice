cmake_minimum_required(VERSION 3.16)

project(SimpleSpice VERSION 1.0 LANGUAGES CXX)

# -----------------------------------------------------------------------------
# Qt 自动工具：MOC（元对象）、UIC（.ui -> .h）、RCC（.qrc -> .cpp）
# 对应 qmake 的 MOC_DIR/UI_DIR/RCC_DIR 机制，由 CMake 自动生成到构建目录
# -----------------------------------------------------------------------------
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)
# 所有 .ui 文件统一放在 src/ui 下（mychart.cpp 在 src/chart，需搜索该目录）
set(CMAKE_AUTOUIC_SEARCH_PATHS ${CMAKE_CURRENT_SOURCE_DIR}/src/ui)

# -----------------------------------------------------------------------------
# 查找 Qt：优先 Qt6，找不到则回退 Qt5（本机为 Qt 5.14.2 MinGW）
# 需要的模块与 main.pro 的  QT += widgets printsupport  +  core gui qml svg charts
# 一一对应：Widgets / PrintSupport / Svg / Qml / Charts
# -----------------------------------------------------------------------------
find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS Widgets PrintSupport Svg Qml Charts)
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS Widgets PrintSupport Svg Qml Charts)

# Qt6 要求 C++17；Qt5 默认 C++11（与 qmake 默认一致）
if(QT_VERSION_MAJOR EQUAL 6)
    set(CMAKE_CXX_STANDARD 17)
else()
    set(CMAKE_CXX_STANDARD 11)
endif()
set(CMAKE_CXX_STANDARD_REQUIRED ON)
# 保持 GNU 扩展（-std=gnu++xx），保证 MinGW 下 <cmath> 的 M_PI 等宏可用
set(CMAKE_CXX_EXTENSIONS ON)

# -----------------------------------------------------------------------------
# 源文件（与 main.pro SOURCES 保持一致）
# 注意：src/win、src/linux 下的 moc_*.cpp 是 qmake 的生成产物，不参与编译；
#       parser.cpp / scanner.cpp 为 Flex & Bison 已生成文件，直接编译即可
# -----------------------------------------------------------------------------
set(PROJECT_SOURCES
    src/main.cpp

    src/calc/analyze_ac.cpp
    src/calc/analyze_context.cpp
    src/calc/analyze_dc.cpp
    src/calc/analyze_op.cpp
    src/calc/analyze_tran.cpp

    src/chart/mychart.cpp
    src/chart/plot_context.cpp
    src/chart/plot_manager.cpp
    src/chart/print_manager.cpp

    src/circuit/circuit.cpp
    src/console/myconsole.cpp

    src/devices/base_device.cpp
    src/devices/dynamic_device.cpp
    src/devices/nonlinear_device.cpp
    src/devices/source_device.cpp
    src/devices/item/capacitor.cpp
    src/devices/item/cccs.cpp
    src/devices/item/ccvs.cpp
    src/devices/item/diode.cpp
    src/devices/item/inductor.cpp
    src/devices/item/isource.cpp
    src/devices/item/mosfet.cpp
    src/devices/item/resistor.cpp
    src/devices/item/vccs.cpp
    src/devices/item/vcvs.cpp
    src/devices/item/vsource.cpp

    src/global/global.cpp

    src/parser/parser.cpp
    src/parser/scanner.cpp

    src/qss/QmlStyleUrlInterceptor.cpp
    src/qss/QtAdvancedStylesheet.cpp

    src/ui/aboutwindow.cpp
    src/ui/mymainwindow.cpp
)

# -----------------------------------------------------------------------------
# 头文件（列出以方便 IDE 索引；含 Q_OBJECT 的类由 AUTOMOC 处理）
# -----------------------------------------------------------------------------
set(PROJECT_HEADERS
    src/calc/analyze_ac.h
    src/calc/analyze_context.h
    src/calc/analyze_dc.h
    src/calc/analyze_entry.h
    src/calc/analyze_manager.hpp
    src/calc/analyze_op.h
    src/calc/analyze_tran.h
    src/calc/iteration_context.hpp

    src/chart/mychart.h
    src/chart/plot_context.h
    src/chart/plot_manager.h
    src/chart/print_manager.h

    src/circuit/circuit.h
    src/circuit/circuit_node.h

    src/cmds/ac_dc.hpp
    src/cmds/option.hpp
    src/cmds/plot.hpp
    src/cmds/print.hpp
    src/cmds/pulse.hpp
    src/cmds/sinusoid.hpp
    src/cmds/tran.hpp

    src/console/myconsole.h

    src/devices/all_devices.hpp
    src/devices/base_device.h
    src/devices/dynamic_device.h
    src/devices/nonlinear_device.h
    src/devices/source_device.h
    src/devices/item/capacitor.h
    src/devices/item/cccs.h
    src/devices/item/ccvs.h
    src/devices/item/diode.h
    src/devices/item/inductor.h
    src/devices/item/isource.h
    src/devices/item/mosfet.h
    src/devices/item/resistor.h
    src/devices/item/vccs.h
    src/devices/item/vcvs.h
    src/devices/item/vsource.h

    src/global/global.h

    src/parser/location.hh
    src/parser/parser.hpp
    src/parser/position.hh
    src/parser/scanner.hpp
    src/parser/stack.hh

    src/qss/acss_globals.h
    src/qss/QmlStyleUrlInterceptor.h
    src/qss/QtAdvancedStylesheet.h

    src/utils/SpiceHighlighter.hpp
    src/ui/aboutwindow.h
    src/ui/mymainwindow.h
)

# -----------------------------------------------------------------------------
# 可执行目标（TARGET 与 qmake 的 TARGET = test 一致）
# WIN32 = Windows GUI 子系统（无控制台窗口）；若想看到 qDebug 输出，可去掉 WIN32
# .ui / .qrc 直接列入目标源文件，由 AUTOUIC / AUTORCC 自动处理
# -----------------------------------------------------------------------------
add_executable(test WIN32
    ${PROJECT_SOURCES}
    ${PROJECT_HEADERS}
    src/ui/mainwindow2.ui
    src/ui/mychart.ui
    src/ui/aboutwindow.ui
    src/ui/mainwindow.qrc
)

# -----------------------------------------------------------------------------
# 头文件搜索路径（与 qmake 的 INCLUDEPATH 对应）
#   src                         -> INCLUDEPATH += $$PWD/src
#   src/eigen3                  -> Eigen 线性代数库
#   src/fmt-11.1.3/include      -> fmt 格式化库（vendor 头文件）
# -----------------------------------------------------------------------------
target_include_directories(test PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${CMAKE_CURRENT_SOURCE_DIR}/src/eigen3
    ${CMAKE_CURRENT_SOURCE_DIR}/src/fmt-11.1.3/include
)

# -----------------------------------------------------------------------------
# 编译宏（与 qmake 的 DEFINES 对应）
#   ACSS_STATIC                        -> DEFINES += ACSS_STATIC
#   STYLES_DIR=.../styles              -> DEFINES += "STYLES_DIR=$$PWD/styles"
#   FMT_HEADER_ONLY                    -> fmt 以 header-only 方式编译。
#        原因：随包附带的 fmt.lib 是 MSVC x64 库，MinGW 无法链接；
#        且工程内所有 fmt::format 调用均在注释中，无需链接该库。
# -----------------------------------------------------------------------------
target_compile_definitions(test PRIVATE
    ACSS_STATIC
    "STYLES_DIR=${CMAKE_CURRENT_SOURCE_DIR}/styles"
    FMT_HEADER_ONLY
)

# -----------------------------------------------------------------------------
# 链接 Qt 模块（对应 QT += widgets printsupport / core gui qml svg charts）
# -----------------------------------------------------------------------------
target_link_libraries(test PRIVATE
    Qt${QT_VERSION_MAJOR}::Widgets
    Qt${QT_VERSION_MAJOR}::PrintSupport
    Qt${QT_VERSION_MAJOR}::Svg
    Qt${QT_VERSION_MAJOR}::Qml
    Qt${QT_VERSION_MAJOR}::Charts
)

# -----------------------------------------------------------------------------
# 生成目录名与 qmake 的 build/ 对齐（便于查看 moc/ui/rcc 生成物）
# -----------------------------------------------------------------------------
set_target_properties(test PROPERTIES
    AUTOMOC_MOC_OPTIONS ""
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}"
)

# Bison 生成的 .hh 头文件（location/position/stack）不含 Q_OBJECT，无需 AUTOMOC/AUTOUIC
set_property(SOURCE
    src/parser/location.hh
    src/parser/position.hh
    src/parser/stack.hh
    PROPERTY SKIP_AUTOGEN ON
)
