@echo off
chcp 65001 >nul
REM ===========================================================================
REM  SimpleSpice - 一键构建脚本 (MinGW + CMake)
REM  对应 CMakeLists.txt（替代 qmake 的 main.pro）
REM ---------------------------------------------------------------------------
REM  用法：双击运行，或在 cmd / PowerShell 中执行  build.bat
REM  可先在下方修改 QTDIR / MINGW 路径以匹配你的 Qt 安装位置
REM ===========================================================================
setlocal enabledelayedexpansion

REM ---- 可修改项：Qt / MinGW 安装路径（默认 Qt 5.14.2 MinGW 32-bit）----
set "QTDIR=C:\Qt\Qt5.14.2\5.14.2\mingw73_32"
set "MINGW=C:\Qt\Qt5.14.2\Tools\mingw730_32"

REM ---- 构建类型：Debug（默认，带 -g 调试符号）/ Release ----
set "BUILD_TYPE=Release"

REM ---- 构建目录（与 CMakeLists.txt 无关，可自定义）----
set "BUILD_DIR=build"

REM ---- 目标可执行文件名（对应 CMake TARGET = test）----
set "TARGET_EXE=test.exe"

echo ============================================================================
echo  SimpleSpice 一键构建
echo   Qt   : %QTDIR%
echo   MinGW: %MINGW%
echo   Build: %BUILD_DIR%
echo ============================================================================

REM 检查关键路径是否存在
if not exist "%MINGW%\bin\g++.exe" (
    echo [ERROR] 未找到 MinGW 编译器: %MINGW%\bin\g++.exe
    echo         请修改 build.bat 顶部的 MINGW 变量为正确路径。
    exit /b 1
)
if not exist "%QTDIR%\lib\cmake\Qt5" (
    echo [ERROR] 未找到 Qt CMake 配置: %QTDIR%\lib\cmake\Qt5
    echo         请修改 build.bat 顶部的 QTDIR 变量为正确路径。
    exit /b 1
)

REM 将 MinGW bin 加入 PATH（g++ 依赖其中的内部工具）
set "PATH=%MINGW%\bin;%PATH%"

REM CMake 参数中的路径必须用正斜杠（反斜杠会写坏 CMake 缓存）
set "QTDIR_CMAKE=%QTDIR:\=/%"
set "MINGW_CMAKE=%MINGW:\=/%"

REM 定位 cmake（优先使用 PATH 中的；找不到则提示）
where cmake >nul 2>nul
if errorlevel 1 (
    echo [ERROR] 未在 PATH 中找到 cmake，请先安装并加入 PATH。
    exit /b 1
)

REM ---------------------------------------------------------------------------
REM 1) 配置（仅首次或 CMakeLists.txt 变更时自动重配）
REM ---------------------------------------------------------------------------
echo.
echo [1/3] CMake 配置 ...
cmake -S . -B "%BUILD_DIR%" -G "MinGW Makefiles" ^
    -DCMAKE_BUILD_TYPE="%BUILD_TYPE%" ^
    -DCMAKE_MAKE_PROGRAM="%MINGW_CMAKE%/bin/mingw32-make.exe" ^
    -DCMAKE_PREFIX_PATH="%QTDIR_CMAKE%" ^
    -DCMAKE_CXX_COMPILER="%MINGW_CMAKE%/bin/g++.exe"
if errorlevel 1 (
    echo [ERROR] CMake 配置失败。
    exit /b 1
)

REM ---------------------------------------------------------------------------
REM 2) 编译
REM ---------------------------------------------------------------------------
echo.
echo [2/3] 编译 ...
cmake --build "%BUILD_DIR%" -j 8
if errorlevel 1 (
    echo [ERROR] 编译失败。
    exit /b 1
)

REM ---------------------------------------------------------------------------
REM 3) 部署 Qt 运行库（windeployqt，便于双击运行 / 分发给他人）
REM ---------------------------------------------------------------------------
echo.
echo [3/3] 部署 Qt 运行库 ...
if exist "%QTDIR%\bin\windeployqt.exe" (
    "%QTDIR%\bin\windeployqt.exe" --no-translations "%BUILD_DIR%\%TARGET_EXE%" >nul 2>nul
    if errorlevel 1 (
        echo [WARN] windeployqt 部署未完全成功，若本机已装 Qt 仍可正常运行。
    ) else (
        echo        Qt 运行库已复制到 %BUILD_DIR%\ 目录。
    )
) else (
    echo [WARN] 未找到 windeployqt.exe，跳过部署（本机运行一般不受影响）。
)

echo.
echo ============================================================================
echo  构建完成！可执行文件: %BUILD_DIR%\%TARGET_EXE%
echo ============================================================================
endlocal
