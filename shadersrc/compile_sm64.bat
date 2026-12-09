@echo off
setlocal EnableDelayedExpansion

set "SHADERPATH=%~dp0"
set "SHADERPATH=%SHADERPATH:~0,-1%"
set "SHADERCOMPILE=%SHADERPATH%\ShaderCompile.exe"
cd /d "%SHADERPATH%"

set "SHADERS="
if "%~1"=="" (
	for %%F in (*.hlsl) do set "SHADERS=!SHADERS! %%~nxF"
) else (
	for %%F in (%*) do set "SHADERS=!SHADERS! %%~nxF"
)

if not defined SHADERS (
	echo No .hlsl files to compile.
	pause
	exit /b 1
)

"%SHADERCOMPILE%" -ver 64 -optimize 3 -shaderpath "%SHADERPATH%" %SHADERS%
if errorlevel 1 (
	echo.
	echo === FAILED ===
	pause
	exit /b 1
)

echo.
echo === Done: %SHADERPATH%\shaders\fxc ===
pause
exit /b 0
