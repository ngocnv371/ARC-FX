@echo off
setlocal
rem Opens ARC FX Gallery. Options go after the script name, e.g. run.cmd --effect=explosion_fire
rem   --view=close             start on the close look instead of the game camera
rem   --orbit=60,-20           start with the camera turned 60 degrees round and 20 lower
rem   --filter=skill           start with the list narrowed (commas for several words)
rem   --speed=0.25             start slowed down (1, 0.5, 0.25, 0.1, 0.05; - and + change it)
rem   --shot=dir [--only=a,b]  save dir\<effect>.png for each effect (or just those) and quit,
rem                            silently, on a hidden desktop of its own: it never takes focus
rem Needs Godot 4.8 (the standard build; no .NET): GODOT, else the newest under D:\installed or C:\installed.
rem Set GALLERY_IMPORT=1 to re-import first (it does so by itself on the first run, for a sound
rem with no import yet, and for a script Godot hasn't seen, which has no .uid beside it).
if not defined GODOT set "GODOT=D:\installed\godot-4.8\Godot_v4.8-stable_win64\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
    echo Godot not found at "%GODOT%". Set GODOT to your Godot 4.8 executable.
    exit /b 1
)
rem The gallery sees the library as res://addons/arc_fx, a junction to this folder's parent
rem (made here, as git cannot hold one). Godot skips this folder when it scans through it,
rem because it holds a project.godot of its own.
if not exist "%~dp0addons\arc_fx\fx_world.gd" (
    if not exist "%~dp0addons" mkdir "%~dp0addons"
    mklink /J "%~dp0addons\arc_fx" "%~dp0.." >nul || exit /b 1
)
rem Import on the first run, and again whenever a sound has none yet or a script is new to Godot
rem (a game run won't import it, and a script's class_name is only known once imported).
set "IMPORT=%GALLERY_IMPORT%"
if not exist "%~dp0.godot" set "IMPORT=1"
for %%F in ("%~dp0..\audio\*.ogg" "%~dp0..\audio\*.wav") do if not exist "%%~F.import" set "IMPORT=1"
for %%F in ("%~dp0..\*.gd" "%~dp0*.gd") do if not exist "%%~F.uid" set "IMPORT=1"
if defined IMPORT "%GODOT%" --headless --path "%~dp0." --import >nul 2>&1

rem GALLERY_CWD keeps a relative --shot=dir relative to where you ran this.
set "GALLERY_CWD=%CD%"
echo.%* | findstr /c:"--shot=" >nul && goto :bake
start "" "%GODOT%" --path "%~dp0." -- %*
exit /b 0

:bake
rem A bake runs while you work on something else, so it is neither seen nor heard. It runs on a
rem desktop of its own (tools\offdesk.py), which is never shown, so its window can't take the
rem foreground or the keyboard yet renders as it would anywhere; and with the Dummy audio driver.
rem Godot reads override.cfg before it opens the window: unfocusable, borderless and parked off
rem screen at full size (a minimised window reports a zero-size viewport). Removed afterwards.
set "OVERRIDE=%~dp0override.cfg"
> "%OVERRIDE%" (
    echo [display]
    echo window/size/no_focus=true
    echo window/size/borderless=true
    echo window/size/initial_position_type=0
    echo window/size/initial_position=Vector2i(-30000, -30000^)
)
python "%~dp0..\tools\offdesk.py" "%GODOT%" --audio-driver Dummy --path "%~dp0." -- %*
set "CODE=%ERRORLEVEL%"
del "%OVERRIDE%" >nul 2>&1
exit /b %CODE%
