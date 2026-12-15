@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..") do set "REPO_ROOT=%%~fI"
set "EXTENSION_ID=isaac.sim.mcp_extension"
set "EXTENSION_TOML=%REPO_ROOT%\%EXTENSION_ID%\config\extension.toml"

if not exist "%EXTENSION_TOML%" (
    echo ERROR: Extension manifest not found at "%EXTENSION_TOML%" 1>&2
    exit /b 1
)

if not defined ISAACSIM_ENGINE set "ISAACSIM_ENGINE=physx"
if /I "%ISAACSIM_ENGINE%"=="physx" (
    set "ISAAC_SIM_LAUNCHER=isaac-sim.bat"
) else if /I "%ISAACSIM_ENGINE%"=="newton" (
    set "ISAAC_SIM_LAUNCHER=isaac-sim.newton.bat"
) else (
    echo ERROR: ISAACSIM_ENGINE must be "physx" or "newton", got "%ISAACSIM_ENGINE%" 1>&2
    exit /b 1
)

if not defined ISAAC_MCP_PORT set "ISAAC_MCP_PORT=8766"

if defined ISAACSIM_ROOT (
    set "ISAAC_SIM_ROOT=%ISAACSIM_ROOT%"
) else (
    set "ISAAC_SIM_ROOT=%REPO_ROOT%\..\IsaacSim\_build\windows-x86_64\release"
    if not exist "%ISAAC_SIM_ROOT%\%ISAAC_SIM_LAUNCHER%" set "ISAAC_SIM_ROOT=%USERPROFILE%\isaacsim"
)

if exist "%ISAAC_SIM_ROOT%\_build\windows-x86_64\release\%ISAAC_SIM_LAUNCHER%" (
    set "ISAAC_SIM_BAT=%ISAAC_SIM_ROOT%\_build\windows-x86_64\release\%ISAAC_SIM_LAUNCHER%"
) else (
    set "ISAAC_SIM_BAT=%ISAAC_SIM_ROOT%\%ISAAC_SIM_LAUNCHER%"
)

if not exist "%ISAAC_SIM_BAT%" (
    echo ERROR: Isaac Sim launcher not found: "%ISAAC_SIM_BAT%" 1>&2
    echo Set ISAACSIM_ROOT to the install or source-build root and retry. 1>&2
    exit /b 1
)

echo Repo root: %REPO_ROOT%
echo Isaac Sim: %ISAAC_SIM_BAT%
echo Engine: %ISAACSIM_ENGINE%
echo MCP socket port: %ISAAC_MCP_PORT%

call "%ISAAC_SIM_BAT%" --ext-folder "%REPO_ROOT%" --enable "%EXTENSION_ID%" --/exts/isaac.sim.mcp/server.port=%ISAAC_MCP_PORT% %*
exit /b %ERRORLEVEL%
