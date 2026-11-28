@echo off
setlocal
cd /d "%~dp0"
where dotnet >nul 2>&1 || goto fail
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0prepare-lib.ps1" "%~1"
if errorlevel 1 goto fail
if exist "release" rmdir /s /q "release"
if exist "release" goto fail
dotnet build "Monsterpatch_Followers_Patcher\src\Monsterpatch_Followers_Patcher.csproj" -c Release
if errorlevel 1 goto fail
dotnet build "Monsterpatch_Followers_Runtime\src\Monsterpatch_Followers_Runtime.csproj" -c Release
if errorlevel 1 goto fail
if not exist "release\BepInEx\patchers" mkdir "release\BepInEx\patchers"
copy /y "Monsterpatch_Followers_Patcher\src\bin\Release\net472\Monsterpatch_Followers_Patcher.dll" "release\BepInEx\patchers\Monsterpatch_Followers_Patcher.dll" >nul
if errorlevel 1 goto fail
if not exist "release\BepInEx\plugins" mkdir "release\BepInEx\plugins"
copy /y "Monsterpatch_Followers_Runtime\src\bin\Release\net472\Monsterpatch_Followers_Runtime.dll" "release\BepInEx\plugins\Monsterpatch_Followers_Runtime.dll" >nul
if errorlevel 1 goto fail
echo Build successful. Copy release contents into your game folder.
pause
exit /b 0
:fail
echo Build failed. Check the errors above and ensure dependencies are in lib.
pause
exit /b 1
