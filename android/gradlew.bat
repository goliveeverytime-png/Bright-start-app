@echo off
setlocal
set "GRADLE_VERSION=8.4"
set "GRADLE_BASE=%USERPROFILE%\.gradle\wrapper\distsright-star-gradle-%GRADLE_VERSION%"
set "GRADLE_HOME_DIR=%GRADLE_BASE%\gradle-%GRADLE_VERSION%"
if not exist "%GRADLE_HOME_DIR%in\gradle.bat" (
  if not exist "%GRADLE_BASE%" mkdir "%GRADLE_BASE%"
  set "GRADLE_ZIP=%GRADLE_BASE%\gradle-%GRADLE_VERSION%-all.zip"
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -UseBasicParsing 'https://services.gradle.org/distributions/gradle-%GRADLE_VERSION%-all.zip' -OutFile '%GRADLE_BASE%\gradle-%GRADLE_VERSION%-all.zip'; Expand-Archive -Force '%GRADLE_BASE%\gradle-%GRADLE_VERSION%-all.zip' '%GRADLE_BASE%'"
  if errorlevel 1 exit /b 1
)
call "%GRADLE_HOME_DIR%in\gradle.bat" %*
exit /b %ERRORLEVEL%
