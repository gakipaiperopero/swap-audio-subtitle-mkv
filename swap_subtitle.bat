@echo off
setlocal enabledelayedexpansion

call :find_mkvmerge
if not defined MKA (
    echo mkvmerge not found. Install MKVToolNix or add to PATH.
    exit /b 1
)
echo Using: %MKA%

set "TOTAL=0"
for %%F in (*.mkv) do set /a "TOTAL+=1"
if !TOTAL! equ 0 (
    echo No MKV files found.
    exit /b 1
)

set "NUM=0"
for %%F in (*.mkv) do (
    set /a "NUM+=1"
    call :process "%%F" !NUM! !TOTAL!
)
goto :eof

:find_mkvmerge
set "MKA="
where mkvmerge >nul 2>&1 && set "MKA=mkvmerge"
if not defined MKA if exist "%ProgramFiles%\MKVToolNix\mkvmerge.exe" set "MKA=%ProgramFiles%\MKVToolNix\mkvmerge.exe"
if not defined MKA if exist "%ProgramFiles(x86)%\MKVToolNix\mkvmerge.exe" set "MKA=%ProgramFiles(x86)%\MKVToolNix\mkvmerge.exe"
if not defined MKA if exist "%LocalAppData%\MKVToolNix\mkvmerge.exe" set "MKA=%LocalAppData%\MKVToolNix\mkvmerge.exe"
goto :eof

:process
set "FILE=%~1"
set "TMPFILE=%~dpn1.tmp.mkv"
set "TRACKINFO=%~dpn1.trackinfo"
set "VID_COUNT=0"
set "AUD_COUNT=0"
set "SUB_COUNT=0"

echo [%~2/%~3] Processing: %~nx1

"%MKA%" -i "%FILE%" > "%TRACKINFO%" 2>&1

for /f "usebackq tokens=3 delims=: " %%A in (`findstr /C:"video (" "%TRACKINFO%"`) do (
    set /a "VID_COUNT+=1"
    set "VID_!VID_COUNT!=%%A"
)
for /f "usebackq tokens=3 delims=: " %%A in (`findstr /C:"audio (" "%TRACKINFO%"`) do (
    set /a "AUD_COUNT+=1"
    set "AUD_!AUD_COUNT!=%%A"
)
for /f "usebackq tokens=3 delims=: " %%A in (`findstr /C:"subtitles (" "%TRACKINFO%"`) do (
    set /a "SUB_COUNT+=1"
    set "SUB_!SUB_COUNT!=%%A"
)

del "%TRACKINFO%" 2>nul

set "ORDER="
for /l %%i in (1,1,!VID_COUNT!) do (
    if "!ORDER!"=="" (set "ORDER=0:!VID_%%i!") else (set "ORDER=!ORDER!,0:!VID_%%i!")
)
for /l %%i in (1,1,!AUD_COUNT!) do (
    if "!ORDER!"=="" (set "ORDER=0:!AUD_%%i!") else (set "ORDER=!ORDER!,0:!AUD_%%i!")
)
for /l %%i in (!SUB_COUNT!,-1,1) do (
    if "!ORDER!"=="" (set "ORDER=0:!SUB_%%i!") else (set "ORDER=!ORDER!,0:!SUB_%%i!")
)

echo        Track order: !ORDER!
"%MKA%" -o "%TMPFILE%" --track-order !ORDER! "%FILE%"
if !errorlevel! equ 0 (
    move /y "%TMPFILE%" "%FILE%" >nul
    echo        Done.
) else (
    echo        ERROR: mkvmerge failed.
    if exist "%TMPFILE%" del "%TMPFILE%"
)
goto :eof
