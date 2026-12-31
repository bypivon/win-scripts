@echo off
REM =============================================
setlocal EnableDelayedExpansion
REM =============================================
REM script para Windows 10/11
REM author: bypivon
REM mail: bypivon@protonmail.com
REM site: https://sites.google.com/view/bypivon/home
REM github: https://github.com/bypivon/win-scripts
REM ps1: Invoke-WebRequest -Uri https://github.com/bypivon/win-scripts/archive/refs/heads/main.zip -OutFile "%USERPROFILE%\Desktop\win-scripts.zip"
REM =============================================

REM =============================================
REM VERIFICATION OF PRIVILEGES (ADMIN)
REM =============================================
REM Comprobar pwsh
if not exist "%SYSTEMROOT%\System32\WindowsPowerShell\v1.0\powershell.exe" (
   echo [ERROR]: powershell.exe not found.
   pause
   exit /b 1
)
REM Comprobar privilegios y relanzar si no es admin
set "SELF=%~f0"
"%SYSTEMROOT%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -Command "$IsAdmin=([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator); if($IsAdmin){exit 0}; try{Start-Process -FilePath $env:SELF -Verb RunAs; exit 2}catch{Write-Error 'Elevation rejected or failed.'; exit 1}"
if %errorlevel% equ 2 exit /b 0
if %errorlevel% neq 0 (
   echo [ERROR]: Admin privileges not granted.
   exit /b 1
)
REM =============================================
REM VALIDATE WIN TOOLS
REM =============================================
if not exist "%SYSTEMROOT%\System32\reg.exe" (
   echo [ERROR]: reg.exe not found.
   pause
   exit /b 1
)
if not exist "%SYSTEMROOT%\System32\sc.exe" (
   echo [ERROR]: sc.exe not found.
   pause
   exit /b 1
)
if not exist "%SYSTEMROOT%\System32\vssadmin.exe" (
   echo [ERROR]: vssadmin.exe not found.
   pause
   exit /b 1
)
REM =============================================
chcp 65001 >nul 2>&1
title bypivon_system_script - bypivon@protonmail.com
REM =============================================
REM Definir ruta logfile en el directorio ejecutable del script
set "log_file=%~dp0reg_system_log.txt"
REM Fecha ISO independiente del formato regional (una sola vez)
for /f "usebackq delims=" %%a in (`%SYSTEMROOT%\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -Command "Get-Date -Format yyyy-MM-dd"`) do set "iso_date=%%a"
REM =============================================
REM Escape ANSI y Colores ANSI
REM =============================================
set "ESC="
set "r=%ESC%[31m"
set "g=%ESC%[32m"
set "y=%ESC%[33m"
set "b=%ESC%[34m"
set "c=%ESC%[36m"
set "m=%ESC%[35m"
set "w=%ESC%[37m"
set "rset=%ESC%[0m"
REM =============================================
REM ALERTS
REM =============================================
set "alert_success=%g%[SUCCESS]:%rset%"
set "alert_warning=%y%[WARN]:%rset%"
set "alert_error=%r%[ERROR]:%rset%"
set "alert_info=%c%[INFO]:%rset%"
set "alert_status=%m%[ESTADO]:%rset%"
set "alert_log=%c%[LOG]:%rset%"
set "alert_question=[?]:"
REM =============================================
REM MAIN MENU
REM =============================================
:menu_system
cls
echo ------------------------------------------------------------------------------------------------------------------------
echo  WINDOWS GENERAL - set your gaming system
echo ------------------------------------------------------------------------------------------------------------------------
echo.
echo %alert_info% Aplicar mejoras para el sistema Win10/11 en general.
echo %alert_warning% Ejecuta el script en un sistema fresh y actualizado. Crea un punto de restauracion.
echo.
echo 1. Aplicar tweaks
echo 2. Aplicar tweaks adicionales
echo 3. Restablecer valores predeterminados
echo 4. Crear punto de restauracion
echo.
echo ------------------------------------------------------------------------------------------------------------------------
echo                                                                                                    S. Salir
echo ------------------------------------------------------------------------------------------------------------------------
choice /c 1234s /n /m "%alert_question%Seleccione una opcion:"
if errorlevel 5 exit /b 0
if errorlevel 4 ( start "" "%SystemRoot%\System32\SystemPropertiesProtection.exe" & goto menu_system )
if errorlevel 3 goto opcion_3
if errorlevel 2 goto opcion_2
if errorlevel 1 goto opcion_1
goto menu_system

:opcion_1
set "os_ver="
echo %alert_info%Elija la version del sistema operativo para los ajustes.
choice /c 12O /n /m "%alert_question%Seleccione su sistema: 1:Win10 / 2:Win11 / O:Omitir"
if errorlevel 3 ( goto menu_system )
if errorlevel 2 ( set "os_ver=11" & goto apply_system_tweaks )
if errorlevel 1 ( set "os_ver=10" & goto apply_system_tweaks )

REM =============================================
REM APPLY TWEAKS
REM =============================================
:apply_system_tweaks
REM ============================================= KEY GLOBALES
echo === START GLOBAL REGKEYS === >> "%log_file%"
echo %alert_log%Aplicando ajustes globales..
taskkill /F /IM explorer.exe >nul 2>&1
REM ============================================= SYSTEM GRAL
   REM WIN32PRIORITY x3boost foreground
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" "REG_DWORD" "38"
   REM MAS SYSTEM GRAL*

   REM PRIVACIDAD DE LA APLICACION (Se requiere al menos Windows Server 2016 o Windows 10)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Privacidad de la aplicacion
   REM Permitir que las aplicaciones de Windows accedan al microfono
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsAccessMicrophone" /t REG_DWORD /d "2" /f
   REM Permitir que las aplicaciones de Windows accedan a la camara
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsAccessCamera" /t REG_DWORD /d "2" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\FrameServer" "Start" "REG_DWORD" "4"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\FrameServerMonitor" "Start" "REG_DWORD" "4"
   REM Permitir que las aplicaciones de Windows accedan a las notificaciones
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsAccessNotifications" /t REG_DWORD /d "2" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WpnService" "Start" "REG_DWORD" "4"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WpnUserService" "Start" "REG_DWORD" "4"
   REM Permitir que las aplicaciones de Windows se ejecuten en el fondo
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsRunInBackground" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows accedan a la ubicacion
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessLocation" "REG_DWORD" "2" 
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\lfsvc" "Start" "REG_DWORD" "4"
   REM Permitir que las aplicaciones de Windows accedan al movimiento
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessMotion" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows controlen las radios
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessRadios" "REG_DWORD" "2"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\RmSvc" "Start" "REG_DWORD" "4"
   REM Permitir que las aplicaciones de Windows usen generacion de imagenes
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessSystemAIModels" "REG_DWORD" "2"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WSAIFabricSvc" "Start" "REG_DWORD" "4"
   REM Permitir que las aplicaciones de Windows accedan a dispositivos de confianza
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessTrustedDevices" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows accedan a la deteccion de presencia
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessHumanPresence" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows accedan a la informacion de diagnostico sobre otras aplicaciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsGetDiagnosticInfo" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows accedan a la informacion de la cuenta
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessAccountInfo" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows accedan a las tareas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessTasks" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows accedan a los mensajes
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessMessaging" "REG_DWORD" "2"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\MessagingService" "Start" "REG_DWORD" "4"
   REM Permitir que las aplicaciones de Windows accedan al calendario
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessCalendar" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows accedan al correo electronico
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessEmail" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows desactiven el borde de captura de pantalla
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessGraphicsCaptureWithoutBorder" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows realicen llamadas telefonicas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessPhone" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows accedan al historial de llamadas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessCallHistory" "REG_DWORD" "2"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'PhoneSvc','TapiSrv','dmwappushservice' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM Permitir la activacion de las aplicaciones de Windows mediante voz
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsActivateWithVoice" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows se activen mediante voz cuando el sistema esta bloqueado
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsActivateWithVoiceAboveLock" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows se comuniquen con dispositivos desemparejados
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsSyncWithDevices" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows tengan acceso a los contactos
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessContacts" "REG_DWORD" "2"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'PimIndexMaintenanceSvc','PimIndexMaintenanceSvc_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM Permitir que las aplicaciones de Windows tengan acceso a los movimientos del usuario mientras se ejecutan en segundo plano
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessBackgroundSpatialPerception" "REG_DWORD" "2"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'perceptionsimulation','spectrum' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM Permitir que las aplicaciones de Windows tengan acceso a un dispositivo de seguimiento ocular
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessGazeInput" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows tomen capturas de pantalla de varias ventanas o pantallas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessGraphicsCaptureProgrammatic" "REG_DWORD" "2"
   REM WARNING: SIN CaptureService - CaptureService_* GRABAR PANTALLA CON LA APP DE WINDOWS NO FUNCIONARA
   REM call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'CaptureService','CaptureService_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM Permitir que las aplicaciones de Windows usen la biblioteca de musica
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessMusicLibrary" "REG_DWORD" "2"
   REM Permitir que las aplicaciones accedan a las claves de paso
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessPasskeys" "REG_DWORD" "2"
   REM Permitir que las aplicaciones enumeren las claves de paso
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessPasskeysEnumeration" "REG_DWORD" "2"
   REM MAS PRIVACIDAD DE LA APLICACION(*)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userDataTasks" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userDataTasks" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\activity" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\activity" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\cellularData" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\cellularData" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\chat" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\chat" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\gazeInput" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\gazeInput" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureProgrammatic" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureProgrammatic" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureWithoutBorder" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureWithoutBorder" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\humanInterfaceDevice" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\humanInterfaceDevice" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\musicLibrary" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\musicLibrary" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\picturesLibrary" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\picturesLibrary" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\videosLibrary" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\videosLibrary" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\documentsLibrary" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\documentsLibrary" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\downloadsFolder" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\downloadsFolder" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCall" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCall" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\radios" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\radios" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\sensors.custom" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\sensors.custom" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\broadFileSystemAccess" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\broadFileSystemAccess" "Value" "REG_SZ" "Deny"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\systemAIModels" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\systemAIModels" "Value" "REG_SZ" "Deny"
   REM PREFERIBLE NO CAMBIAR
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener" /v "Value" /t REG_SZ /d "Deny" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" /v "Value" /t REG_SZ /d "Deny" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam" /v "Value" /t REG_SZ /d "Deny" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\bluetooth" /v "Value" /t REG_SZ /d "Deny" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\bluetoothSync" /v "Value" /t REG_SZ /d "Deny" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\usb" /v "Value" /t REG_SZ /d "Deny" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\wifiData" /v "Value" /t REG_SZ /d "Deny" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\wiFiDirect" /v "Value" /t REG_SZ /d "Deny" /f

   REM MMCSS + GRAPHICS SVC (SUELE GENERAR STUTTER O PROBLEMAS DE AUDIO) https://learn.microsoft.com/en-us/windows/win32/procthread/multimedia-class-scheduler-service
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "SystemResponsiveness" "REG_DWORD" "10"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex" "REG_DWORD" "0"
   REM POSSIBLE Priority VALUES 1-8
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" "Priority" "REG_DWORD" "6"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" "Scheduling Category" "REG_SZ" "Medium"
   REM SVC GESTION DE MMCSS
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\MMCSS" "Start" "REG_DWORD" "2"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\bam" "Start" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\dam" "Start" "REG_DWORD" "1"
   REM SVC GraphicsPerfSvc (PUEDE GENERAR STUTTERING)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\GraphicsPerfSvc" "Start" "REG_DWORD" "4"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\PerfHost" "Start" "REG_DWORD" "4"

   REM PRIORIDAD REAL-TIME REAL PARA SERVICIOS IMPORTANTES DEL SISTEMA
   REM Use realtime priority for csrss.exe. (@melodytheneko)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" "CpuPriorityClass" "REG_DWORD" "4"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" "IoPriority" "REG_DWORD" "3"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\dwm.exe\PerfOptions" "CpuPriorityClass" "REG_DWORD" "4"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\dwm.exe\PerfOptions" "IoPriority" "REG_DWORD" "3"
   REM BAJA PRIORIDAD A OTROS SERVICIOS DEL SISTEMA
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsMpEng.exe\PerfOptions" "CpuPriorityClass" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsMpEngCP.exe\PerfOptions" "CpuPriorityClass" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsSense.exe\PerfOptions" "CpuPriorityClass" "REG_DWORD" "1"
   REM IFEO Elimina todo excepto csrss.exe y dwm.exe
   call :run_ps "$keys=Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options' | Where-Object {$_.PSChildName -notin @('csrss.exe','dwm.exe')};$count=$keys.Count;$keys | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue;Write-Output ('[IFEO]: ' + $count + ' claves eliminadas')"

   REM DPC/IRS LATENCIES
   REM Tell Windows to stop tolerating high DPC/ISR latencies. (@melodytheneko)
   for %%r in ( "ExitLatency" "ExitLatencyCheckEnabled" "Latency" "LatencyToleranceDefault" "LatencyToleranceFSVP" "RtlCapabilityCheckLatency" "LatencyToleranceVSyncEnabled" "LatencyTolerancePerfOverride" "LatencyToleranceScreenOffIR" ) do ( call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "%%r" "REG_DWORD" "1" )

   REM Set a reliable 1 ms (minimum) timestamp. Only for untweaked systems (disabling it with 0 is recommended on tweaked systems). (@melodytheneko)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Reliability" "TimeStampInterval" "REG_DWORD" "0"

   REM PAGEFILE FIXED POR TAMAÑO DISPONIBLE
   call :run_ps "$drive=Get-CimInstance Win32_LogicalDisk -Filter 'DeviceID=''C:''';$freeMB=[math]::Round($drive.FreeSpace/1MB);$pf=Get-CimInstance Win32_PageFileSetting -ErrorAction SilentlyContinue;$msg='';if($pf){if($freeMB -ge 32768){Set-CimInstance $pf -Property @{InitialSize=32768;MaximumSize=32768}|Out-Null;$msg='[PAGEFILE]: configurado en 32768 MB'}elseif($freeMB -ge 16384){Set-CimInstance $pf -Property @{InitialSize=16384;MaximumSize=16384}|Out-Null;$msg='[PAGEFILE]: configurado en 16384 MB'}elseif($freeMB -ge 8192){Set-CimInstance $pf -Property @{InitialSize=8192;MaximumSize=8192}|Out-Null;$msg='[PAGEFILE]: configurado en 8192 MB'}elseif($freeMB -ge 4096){Set-CimInstance $pf -Property @{InitialSize=4096;MaximumSize=4096}|Out-Null;$msg='[PAGEFILE]: configurado en 4096 MB'}else{Set-CimInstance (Get-CimInstance Win32_ComputerSystem) -Property @{AutomaticManagedPagefile=$true}|Out-Null;$msg='[PAGEFILE]: administrado automaticamente por Windows'}}else{if($freeMB -ge 32768){Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{Name='C:\pagefile.sys';InitialSize=32768;MaximumSize=32768}|Out-Null;$msg='[PAGEFILE]: creado 32768 MB'}elseif($freeMB -ge 16384){Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{Name='C:\pagefile.sys';InitialSize=16384;MaximumSize=16384}|Out-Null;$msg='[PAGEFILE]: creado 16384 MB'}elseif($freeMB -ge 8192){Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{Name='C:\pagefile.sys';InitialSize=8192;MaximumSize=8192}|Out-Null;$msg='[PAGEFILE]: creado 8192 MB'}elseif($freeMB -ge 4096){Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{Name='C:\pagefile.sys';InitialSize=4096;MaximumSize=4096}|Out-Null;$msg='[PAGEFILE]: creado 4096 MB'}else{Set-CimInstance (Get-CimInstance Win32_ComputerSystem) -Property @{AutomaticManagedPagefile=$true}|Out-Null;$msg='[PAGEFILE]: administrado automaticamente por Windows'}};Write-Output ('[PAGEFILE]: Espacio libre ' + $freeMB + ' MB | ' + $msg)"

   REM SI ALGUN ANTICHEAT DA PROBLEMAS CON ESTOS AJUSTES RESTABLECERLOS ES LA MEJOR OPCION, YA QUE LOS MISMOS CADA VEZ REQUIEREN MAS SEGURIDAD
   REM SH SEGMENT HEAP GLOBAL (LAS APLICACIONES NO SOPORTADAS SE IGNORAN AUTOMATICAMENTE) (@Reiny)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Segment Heap" "Enabled" "REG_DWORD" "1"
   REM FTH (FAULT TOLERANT HEAP)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\FTH" "Enabled" "REG_DWORD" "0"

   REM MITIGATIONS
   call :run_ps "$m=(Get-Command Set-ProcessMitigation).Parameters['Disable'].Attributes.ValidValues;$ok=0;$m|ForEach-Object{Set-ProcessMitigation -System -Disable $_ -ErrorAction SilentlyContinue;$ok++};Write-Output ('[ProcessMitigation]: ' + $ok + '/' + $m.Count + ' mitigaciones procesadas')"
   REM Disable Process and Kernel Mitigations. (@melodytheneko)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "MitigationOptions" "REG_BINARY" "222222000002000000020000000000000000000000000000"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "MitigationAuditOptions" "REG_BINARY" "000000000000000000000000000000000000000000000000"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "KernelSEHOPEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "DisableExceptionChainValidation" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "EnableCfg" "REG_DWORD" "0"

   REM NTFS/REFS MITIGATIONS 
   REM Disable additional NTFS/ReFS mitigations. (@melodytheneko)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager" "ProtectionMode" "REG_DWORD" "0"

   REM SISTEMA DE ARCHIVOS (Se requiere al menos Windows Server 2016 o Windows 10) (RUTA LOCAL "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\FileSystem")
   REM configuracion de equipo > plantillas administrativas > Sistema > Sistema de archivos
   REM Habilitar rutas de acceso win32 largas
   REM reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\FileSystem" /v "LongPathsEnabled" /t REG_DWORD /d "1" /f
   REM configuracion de equipo > plantillas administrativas > Sistema > Sistema de archivos > NTFS
   REM Opciones de creación de nombre corto
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDisable8dot3NameCreation" "REG_DWORD" "1"
   REM No permitir la compresión en todos los volúmenes NTFS
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDisableCompression" "REG_DWORD" "1"
   REM No permitir el cifrado en todos los volúmenes NTFS
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDisableEncryption" "REG_DWORD" "1"
   REM Habilitar el cifrado del archivo de paginación NTFS
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsEncryptPagingFile" "REG_DWORD" "0"
   REM Habilitar o deshabilitar las características desusadas de TXF
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsEnableTxfDeprecatedFunctionality" "REG_DWORD" "0"
   REM Umbral de vaciado paralelo de NTFS
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsParallelFlushThreshold" "REG_DWORD" "1000"
   REM MAS SISTEMA DE ARCHIVOS*

   REM MOUSE Y TECLADO CONFIG BASICA
   REM MOUSE
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSpeed" "REG_SZ" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseThreshold1" "REG_SZ" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseThreshold2" "REG_SZ" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSensitivity" "REG_SZ" "10"
   REM TECLADO
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Keyboard" "KeyboardDelay" "REG_SZ" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Keyboard" "KeyboardSpeed" "REG_SZ" "31"

   REM AGRUPAR SERVICIOS SVCHOST
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control" "SvcHostSplitThresholdInKB" "REG_DWORD" "0xffffffff"

   REM RAM
   REM https://learn.microsoft.com/en-us/windows/win32/memory/memory-management-registry-keys - ALGUNOS VALORES EN SIS X64 NO TIENEN RELEVANCIA COMO: NonPagedPoolLimit, SystemCacheLimit, etc..
   REM Enable Kernel-Managed Memory and disable Meltdown/Spectre patches. (@melodytheneko)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettings" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettingsOverrideMask" "REG_DWORD" "3"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettingsOverride" "REG_DWORD" "3"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "MoveImages" "REG_DWORD" "0"
   REM MAS RAM*

   REM https://learn.microsoft.com/en-us/answers/questions/4134946/what-is-sysmain-and-why-does-it-sometimes-use-a-bu
   REM https://learn.microsoft.com/es-es/powershell/module/mmagent/enable-mmagent?view=windowsserver2022-ps#description
   REM SYSMAIN SI SYSMAIN ESTA OFF, CARACTERISTICAS MMAGENT PERMANECERA DESACTIVADO
   REM OPCIONAL > DESACTIVAR SI CONSUME DEMASIADOS RECURSOS O PREFIERE NO ESCRIBIR CONSTANTEMENTE EL ALMACENAMIENTO
   REM sc stop Sysmain >> "%log_file%"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" "EnablePrefetcher" "REG_DWORD" "3"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\SysMain" "Start" "REG_DWORD" "2"

   REM DISABLE MEMORY COMPRESSION + PAGE COMBINIG
   call :run_ps "try{Disable-MMAgent -MemoryCompression -ErrorAction Stop;Write-Output '[MMAGENT]: MemoryCompression disabled'}catch{Write-Output '[MMAGENT]: MemoryCompression error'}"
   REM call :run_ps "try{Disable-MMAgent -PageCombining -ErrorAction Stop;Write-Output '[MMAGENT]: PageCombining disabled'}catch{Write-Output '[MMAGENT]: PageCombining error'}"

   REM == NET ==
   REM CONFIGURACION QOS (TCP - GPO)
   REM configuracion de equipo > configuracion de windows > QoS basada en directiva
   REM especificar el nivel de rendimiento de entrada TCP - nivel 3 maximo rendimiento
   REM netsh int tcp set global autotuning=normal
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\QoS" "Tcp Autotuning Level" "REG_SZ" "Normal"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\QoS" "Application DSCP Marking Request" "REG_SZ" "Allowed"

   REM RED
   REM configuracion de equipo > plantillas administrativas > Red > Programador de paquetes QoS
   REM Limitar ancho de banda reservable
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Psched" "NonBestEffortLimit" "REG_DWORD" "0"
   REM Limitar paquetes pendientes
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Psched" /v "MaxOutstandingSends" /t REG_DWORD /d "0" /f
   REM Establecer resolución del temporizador (WIN 11 EN ADELANTE PUEDE PERJUDICAR Y NO ES NECESARIO)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Psched" /v "TimerResolution" /t REG_DWORD /d "1" /f
   REM configuracion de equipo > plantillas administrativas > Red > Indicador de estado conectividad de la red
   REM Especificar el sondeo pasivo
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\NetworkConnectivityStatusIndicator" /v "DisablePassivePolling" /t REG_DWORD /d "1" /f

   REM Enable WH send and WH receive. (@melodytheneko)
   call :run_ps "Write-Output '[NetAdapter]: Processing network interfaces..'; Get-NetAdapter | Set-NetIPInterface -WeakHostSend Enabled -WeakHostReceive Enabled -ErrorAction SilentlyContinue; Write-Output '[NetAdapter]: WeakHost send and receive enabled'"

   REM NAGLING
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "TcpAckFrequency" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "TCPNoDelay" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "TcpDelAckTicks" "REG_DWORD" "0"

   REM TELEMETRIA DE CONSUMO ENERGIA
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\TaggedEnergy" "DisableTaggedEnergyLogging" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\TaggedEnergy" "TelemetryMaxApplication" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\TaggedEnergy" "TelemetryMaxTagPerApplication" "REG_DWORD" "0"

   REM HWDIAGNOSTIC
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Diagnostics\DiagTrack\HwDebugRegisters" "Enabled" "REG_DWORD" "0"

   REM REGISTRO DE ENERGIA
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\ResidualEnergy" "EnableInlineAccounting" "REG_DWORD" "0"

   REM APAGADO (Al menos Windows Server 2012, Windows 8 o Windows RT)
   REM configuracion de equipo > plantillas administrativas > Sistema > Apagado
   REM Requerir uso de inicio rápido
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "HiberbootEnabled" "REG_DWORD" "0"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Power" "HiberbootEnabled" "REG_DWORD" "0"
   powercfg -h off >> "%log_file%" 2>&1
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "HibernateEnabled" "REG_DWORD" "0"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "HibernateEnabledDefault" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "EnergyEstimationEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "EventProcessorEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "PerfCalculateActualUtilization" "REG_DWORD" "0"

   REM TIENDA/STORE (Al menos Windows Server 2012 R2, Windows 8.1 o Windows RT 8.1)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Tienda
   REM Desactivar Store
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsStore" /v "DisableStoreApps" /t REG_DWORD /d "1" /f
   REM Desactivar la descarga e instalacion automaticas de actualizaciones 
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsStore" "AutoDownload" "REG_DWORD" "2"
   REM Desactivar la oferta para actualizar a la version de Windows mas reciente
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsStore" "DisableOSUpgrade" "REG_DWORD" "1"

   REM ONE DRIVE
   REM configuracion de equipo > plantillas administrativas > componentes de windows > One drive
   REM Guardar documentos en OneDrive de forma predeterminada (Solo Windows Server 2012 R2, Windows 8.1 o Windows RT 8.1)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v "DisableLibrariesDefaultSaveToOneDrive" /t REG_DWORD /d "0" /f >nul 2>&1
   REM Impedir el uso de OneDrive para almacenar archivos (Al menos Windows Server 2008 R2 o Windows 7)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" "DisableFileSyncNGSC" "REG_DWORD" "1"
   REM Impedir el uso de OneDrive para almacenar archivos en Windows 8.1
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v "DisableFileSync" /t REG_DWORD /d "1" /f >nul 2>&1
   REM Impedir que los archivos de OneDrive se sincronicen a traves de conexiones de uso medido (Solo Windows Server 2012 R2, Windows 8.1 o Windows RT 8.1)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v "DisableMeteredNetworkFileSync" /t REG_DWORD /d "0" /f >nul 2>&1
   REM Impedir que se está generando el tráfico de red hasta que el usuario inicia sesión en OneDrive OneDrive
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\OneDrive" "PreventNetworkTrafficPreUserSignIn" "REG_DWORD" "1"

   REM INFRAESTRUCTURA DESCUBRIMIENTO DE REDES (COMPARTIR EN RED LOCAL) Function Discovery Resource Publication - Function Discovery Provider Host - SSDP Discovery - UPnP Device Host - Windows Media Player Network Sharing Service
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'FDResPub','fdPHost','SSDPSRV','upnphost','WMPNetworkSvc' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM ARCHIVOS SIN CONEXION
   REM Configuracion de equipo > plantillas administrativas > Red > Archivos sin conexion > Permitir o denegar el uso de la característica Archivos sin conexión
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\NetCache" "Enabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\CSC" "Start" "REG_DWORD" "4"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\CscService" "Start" "REG_DWORD" "4"

   REM SMB
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'LanmanWorkstation','LanmanServer','PeerDistSvc','Netlogon' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   
   REM ESCRITORIO REMOTO (HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Terminal Server - fDenyTSConnections)
   REM Configuracion de equipo > plantillas administrativas > servicios de escritorio remoto > host de sesion de escritorio remoto > conexiones
   REM Permitir que los usuarios se conecten de forma remota mediante Servicios de Escritorio remoto
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" "fDenyTSConnections" "REG_DWORD" "1"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'WinRM','RasAuto','RasMan','RemoteRegistry','TermService','SessionEnv','RemoteAccess','UmRdpService','rdpbus' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM umbus-CompositeBus-UmPass

   REM TARJETA INTELIGENTE
   REM Configuracion de equipo > plantillas administrativas > Tarjeta inteligente
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\ScPnP" "EnableScPnP" "REG_DWORD" "0"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'ScDeviceEnum','SCardSvr','SCPolicySvc','scfilter' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM IMPRESION
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'Spooler','PrintNotify','PrintDeviceConfigurationService','PrintScanBrokerService','PrintWorkflowUserSvc','PrintWorkflowUserSvc_*','Fax','McpManagementService','WiaRpc','stisvc' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM WINDOWS CONNECT NOW
   REM Configuracion de equipo > plantillas administrativas > Red > Windows Connect Now
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WCN\UI" "DisableWcnUi" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\wcncsvc" "Start" "REG_DWORD" "4"

   REM WINDOWS INK
   REM Configuracion de equipo > plantillas administrativas > Componentes de Windows > Area de trabajo de Windows Ink
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsInkWorkspace" "AllowWindowsInkWorkspace" "REG_DWORD" "0"

   REM GRAPHICS TOOLS + LEGACYCOMPONENTS + DIRECTPLAY
   call :run_ps "Add-WindowsCapability -Online -Name 'Tools.Graphics.DirectX~~~~0.0.1.0'"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName LegacyComponents -All -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName DirectPlay -All -NoRestart"
   REM .NET 3.5 + 4.8 ADVANCED
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName NetFx3 -All -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName NetFx4-AdvSrvs -All -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName NetFx4Extended-ASPNET45 -All -NoRestart"

   REM MORE INNECESSARY SERVICES (SharedAccess)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'lltdsvc','ReFS','refsdedupsvc','Beep','QWAVE','QWAVEdrv','ShellHWDetection','TabletInputService','UserDataSvc','UserDataSvc_*','SEMgrSvc' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
REM ============================================= END SYSTEM GRAL

REM ============================================= VISUAL EFFECTS AND MORE
   REM Quitar fondo escritorio
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "WallPaper" "REG_SZ" "-"
   REM Delay Menu Inicio
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "MenuShowDelay" "REG_SZ" "0" 

   REM EFECTOS VISUALES DEL PANEL CONFIGURACION AVANZADA DE WINDOWS (Win10/11)
   REM VALOR EN 0: DEJA QUE WINDOWS ELIJA 1: Ajustar para mejor apariencia. 2: Ajustar para mejor rendimiento. 3: Personalizado.
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" "REG_DWORD" "2"
   REM SOLO FUENTES SMOOTH ES NECESARIO PARA QUE SE VEA BIEN
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "FontSmoothing" "REG_SZ" "2"

   REM ANIMACIONES
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop\WindowMetrics" "MinAnimate" "REG_SZ" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "UserPreferencesMask" "REG_BINARY" "9012028010000000"
   REM esta opcion pertenece a configuracion avanzada opciones de rendimiento
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" "REG_DWORD" "0"
   REM TRANSPARENCIAS
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "EnableTransparency" "REG_DWORD" "0"
   REM COLOR ENFASIS
   REM este valor aplica el color seleccionado por el usuario en inicio y barra de tareas
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "ColorPrevalence" "REG_DWORD" "0"
   REM este valor aplica el color seleccionado por el usuario en barras de titulos y bordes de ventanas
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\DWM" "ColorPrevalence" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\DWM" "EnableAeroPeek" "REG_DWORD" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\DWM" "EnableWindowColorization" "REG_DWORD" "0"
   REM ILUMINACION DINAMICA(*)

   REM WIDGETS (Se requiere al menos Windows 10)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Widgets
   REM Permitir widgets
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Dsh" "AllowNewsAndInterests" "REG_DWORD" "0"
   REM MAS WIDGETS*
REM ============================================= END VISUAL EFFECTS AND MORE

REM =============================================  SEARCH AND EXPLORER
   REM CONFIGURACION > PRIVACIDAD Y SEGURIDAD > BUSCAR (SEARCH)
   call :run_ps "Set-WindowsSearchSetting -SafeSearchSetting Off -ErrorAction SilentlyContinue"
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "SafeSearchMode" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "IsAADCloudSearchEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "IsDeviceSearchHistoryEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "IsMSACloudSearchEnabled" "REG_DWORD" "0"
   REM Desactivar Bing Search (EQUIVALENTE A DisableWebSearch)
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Search" "BingSearchEnabled" "REG_DWORD" "0"

   REM WINDOWS SEARCH (Win10+)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Buscar
   REM Deshabilitar completamente la interfaz de usuario de búsqueda (Win11 SE)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "DisableSearch" /t REG_DWORD /d "1" /f
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WSearch" "Start" "REG_DWORD" "4"
   REM MAS SEARCH(*)

   REM ELIMINAR PACKAGE CORTANA
   call :run_ps "$pkg = '*Microsoft.549981C3F5F10*'; Get-AppxPackage -AllUsers -Name $pkg -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue; Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like $pkg } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue"
   REM Configura la búsqueda en la barra de tareas (0-oculto,1-solo icono,2-icono y etiqueta,3-cuadro completo) (Se requiere al menos Windows 11)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "SearchOnTaskbarMode" "REG_DWORD" "0"
   REM Ubicación del panel de vista previa (0-auto,1-derecho,2-izquierdo,3-desativado) (DESACTIVADO ES IGUAL A DEFAULT)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "PreviewPaneLocation" "REG_DWORD" "3"
   REM Permitir que la busqueda y Cortana realicen busquedas en origenes de la nube, como OneDrive y SharePoint
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCloudSearch" "REG_DWORD" "0"
   REM Permitir el uso de Cortana
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortana" "REG_DWORD" "0"
   REM Permitir usar Cortana sobre la pantalla de bloqueo
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortanaAboveLock" "REG_DWORD" "0"
   REM Permitir la pagina de Cortana en OOBE en una cuenta de AAD
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortanaInAAD" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortanaInAADPathOOBE" "REG_DWORD" "0"
   REM Permitir elementos destacados de busqueda
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "EnableDynamicContentInWSB" "REG_DWORD" "0"
   REM Permitir el uso de la ubicacion para las busquedas y Cortana
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowSearchToUseLocation" "REG_DWORD" "0"
   REM Permitir el uso de diacriticos
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowUsingDiacritics" "REG_DWORD" "0"
   REM No permitir busquedas en la Web
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "DisableWebSearch" "REG_DWORD" "1"
   REM No buscar en Internet o mostrar resultados de Internet en Search
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "ConnectedSearchUseWeb" "REG_DWORD" "0"
   REM No buscar en Internet o mostrar resultados de Internet en Search a traves de conexiones de uso medido
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "ConnectedSearchUseWebOverMeteredConnections" "REG_DWORD" "0"
   REM Establecer la configuración de Búsqueda segura en Search (Microsoft Windows 8.1. No es compatible con Windows 10 o versiones posteriores) (1-esctricto,2-moderado,3-desactivado)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "ConnectedSearchSafeSearch" /t REG_DWORD /d "3" /f
   REM Definir qué información se comparte en Search (Microsoft Windows 8.1. No es compatible con Windows 10 o versiones posteriores) (1-info y ubicacion,2-info usuario,3-info anonima)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "ConnectedSearchPrivacy" "REG_DWORD" "3"

   REM INICIO RAPIDO, ELEMENTOS RECIENTES, NUBE Y RECOMENDACIONES
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ShowRecent" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ShowFrequent" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ShowCloudFilesInQuickAccess" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ShowRecommendations" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ExplorerStartupTraceRecorded" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Start" "ShowRecentList" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Start" "ShowFrequentList" "REG_DWORD" "0"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowRecent" /t REG_DWORD /d "0" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowRecommendations" /t REG_DWORD /d "0" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowFrequent" /t REG_DWORD /d "0" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowCloudFilesInQuickAccess" /t REG_DWORD /d "0" /f
 
   REM MENU INICIO Y BARRA DE TAREAS (Windows 10 versión 1803)
   REM configuracion de equipo > plantillas administrativas > Menu inicio y barra de tareas
   REM Mostrar u ocultar la lista de "Mas usados" del menu Inicio (Al menos Windows Server 2016, Windows 10 versión 2106)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "ShowOrHideMostUsedApps" "REG_DWORD" "2"
   REM No guardar historial de documentos abiertos recientemente (Al menos Windows 2000)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoRecentDocsHistory" "REG_DWORD" "1"
   REM Quitar del menu Inicio la lista de programas de uso frecuente (Windows Server 2008, Windows Server 2003, Windows 7, Windows Vista, Windows XP y Windows 10)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoStartMenuMFUprogramsList" "REG_DWORD" "1"
   REM Quitar la lista "Agregadas recientemente" del menu Inicio (Al menos Windows Server 2016, Windows 10 versión 1803)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "HideRecentlyAddedApps" "REG_DWORD" "1"
   REM Quitar del menú Inicio la lista Todos los programas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoStartMenuMorePrograms" "REG_DWORD" "1"
   REM Quitar las notificaciones y el Centro de actividades (Se requiere al menos Windows Server 2016 o Windows 10)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "DisableNotificationCenter" /t REG_DWORD /d "1" /f
   REM configuracion de equipo > plantillas administrativas > Menu inicio y barra de tareas > Notificaciones
   REM Desactivar las notificaciones del sistema
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" /v "NoToastApplicationNotification" /t REG_DWORD /d "1" /f
   REM reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v "ToastEnabled" /t REG_DWORD /d "0" /f
   REM Desactivar el uso de la red para notificaciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" "NoCloudApplicationNotification" "REG_DWORD" "1"
   REM Notificaciones en la pantalla de bloqueo
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\PushNotifications" "LockScreenToastEnabled" "REG_DWORD" "0"
   REM MAS
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "LaunchTo" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_Layout" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_SearchFiles" "REG_DWORD" "0"
   REM La sección Recomendaciones del menú Inicio muestra una lista de aplicaciones y archivos recomendados
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_TrackDocs" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_TrackProgs" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_IrisRecommendations" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_AccountNotifications" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowInfoTip" "REG_DWORD" "0"

   REM Mostrar ícono de tipo de archivo en miniaturas en el Explorador (predeterminado)
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTypeOverlay" "REG_DWORD" "0"
   REM Define si los archivos/carpetas comprimidos (NTFS) se muestran en color azul en el Explorador
   REM reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ShowCompColor" /t REG_DWORD /d "0" /f
   REM Activa el modo compacto en el Explorador de archivos
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "UseCompactMode" "REG_DWORD" "1"
   REM Controla si está habilitado el Asistente para compartir en el Explorador
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "SharingWizardOn" "REG_DWORD" "0"
   REM Permitir tareas en la barra de tareas
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton" "REG_DWORD" "0"

   REM STICKYKEYS - TOOGLEKEYS - MOUSEKEYS Y MAS (Win10/11)
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\Keyboard Response" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\HighContrast" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\MouseKeys" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\SoundSentry" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\StickyKeys" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\TimeOut" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\ToggleKeys" "Flags" "REG_SZ" "0"
   REM MEJORA DE ESCRITURA (DETALLES DE ESCRITURA)
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\input\Settings" "InsightsEnabled" "REG_DWORD" "0"
   REM HORA E IDIOMA > ESCRITURA
   REM Corregir automaticamente palabras mal escritas
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\TabletTip\1.7" "EnableAutocorrection" "REG_DWORD" "0"
   REM Resaltar palabras mal escritas
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\TabletTip\1.7" "EnableSpellchecking" "REG_DWORD" "0"

   REM MULTITAREA - ACOPLAR VENTANAS - AGITAR PARA MINIMIZAR (SHAKING) (Win10/11)
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "SnapAssist" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "EnableSnapAssistFlyout" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "EnableSnapBar" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "WindowArrangementActive" "REG_SZ" "0"
   REM SERVICES TIMEOUT TO KILL
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control" "WaitToKillServiceTimeout" "REG_SZ" "2000"

   REM GRUPOS DE TRABAJO
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "EnableTaskGroups" "REG_DWORD" "0"
   REM MAS MENU INICIO Y BARRA DE TAREAS*
REM ============================================= END SEARCH AND EXPLORER

REM ============================================= TELEMETRY
   REM HISTORIAL DE ARCHIVO (Al menos Windows Server 2012, Windows 8 o Windows RT)
   sc stop fhsvc >> "%log_file%"
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\fhsvc" "Start" "REG_DWORD" "4"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\FileHistory" "Disabled" "REG_DWORD" "1"

   REM ENCONTRAR MI DISPOSITIVO (Win10+)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\FindMyDevice" "AllowFindMyDevice" "REG_DWORD" "0"

   REM ENTRADA DE TEXTO (Win10 1803+)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Entrada de texto
   REM Mejorar el reconocimiento de entrada manuscrita y escritura con teclado
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\TextInput" "AllowLinguisticDataCollection" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CPSS\Store\InkingAndTypingPersonalization" "Value" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Personalization\Settings" "AcceptedPrivacyPolicy" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\InputPersonalization" "RestrictImplicitInkCollection" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\InputPersonalization" "RestrictImplicitTextCollection" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\InputPersonalization" "RestrictImplicitInkCollection" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\InputPersonalization" "RestrictImplicitTextCollection" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\InputPersonalization\TrainedDataStore" "HarvestContacts" "REG_DWORD" "0"
   REM RECONOCIMIENTO DE VOZ EN LINEA
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\InputPersonalization" "AllowInputPersonalization" "REG_DWORD" "0"
   REM EXPERIENCIA DE ESCRITURA PRELUNCH
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\input" "IsInputAppPreloadEnabled" "REG_DWORD" "0"

   REM COMPATIBILIDAD DE APLICACIONES (Win7+)
   REM Servicio de inventario y compatibilidad de proveedores 
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\InventorySvc" "Start" "REG_DWORD" "4"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Compatibilidad de aplicaciones
   REM Desactivar la telemetria de aplicaciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppCompat" "AITEnable" "REG_DWORD" "0"
   REM Desactivar el recopilador de inventario
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppCompat" "DisableInventory" "REG_DWORD" "1"
   REM Desactivar la grabacion de acciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppCompat" "DisableUAR" "REG_DWORD" "1"
   REM Desactivar el Asistente para la compatibilidad de programas
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v "DisablePCA" /t REG_DWORD /d "1" /f

   REM CONTENIDO DE LA NUBE (Win10 1909+)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'CldFlt','cloudidsvc','OneSyncSvc','OneSyncSvc_*','CDPSvc','CDPUserSvc','CDPUserSvc_*','CloudBackupRestoreSvc','CloudBackupRestoreSvc_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM configuracion de equipo > plantillas administrativas > componentes de windows > Contenido de la nube
   REM Desactivar el contenido optimizado en la nube
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableCloudOptimizedContent" "REG_DWORD" "1"
   REM Desactivar el contenido de estado de cuentas de consumidor en la nube
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableConsumerAccountStateContent" "REG_DWORD" "1"
   REM No mostrar recomendaciones de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableSoftLanding" "REG_DWORD" "1"
   REM Desactivar experiencias del consumidor de Microsoft
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" "REG_DWORD" "1"
   REM Experiencias personalizadas
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsSpotlightFeatures" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsSpotlightFeatures" "REG_DWORD" "1"
   REM No usar los datos de diagnóstico para las experiencias personalizadas
   REM call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableTailoredExperiencesWithDiagnosticData" "REG_DWORD" "1"
   REM MAS CONTENIDO OPTIMIZADO EN NUBE (WIN11)*

   REM FUENTES RSS (IE 7.0)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Fuentes RSS
   REM Desactivar sincronizacion en segundo plano para fuentes y Web Slices
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Feeds" "BackgroundSyncStatus" "REG_DWORD" "0"
   REM Impedir deteccion automatica de fuentes y Web Slices
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Feed Discovery" "Enabled" "REG_DWORD" "0"
   REM Impedir acceso a lista de fuentes
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Feeds" "DisableFeedPane" "REG_DWORD" "1"

   REM INFORME DE ERRORES DE WINDOWS (Al menos Windows Vista)
   REM Servicio Informe de errores de Windows
   sc stop WerSvc >> "%log_file%"
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\WerSvc" "Start" "REG_DWORD" "4"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Informe de errores de Windows
   REM Deshabilitar el informe de errores de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "Disabled" "REG_DWORD" "1"
   REM Deshabilitar registro
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "LoggingDisabled" "REG_DWORD" "1"
   REM No enviar datos adicionales
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "DontSendAdditionalData" "REG_DWORD" "1"
   REM No limitar datos adicionales
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "BypassDataThrottling" "REG_DWORD" "0"
   REM Enviar automáticamente volcados de memoria para informes de errores generados por SO
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "AutoApproveOSDumps" "REG_DWORD" "0"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Informe de errores de Windows > Configuracion avanzada de informe de errores de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting" "DoReport" "REG_DWORD" "0"
   REM Informar de errores del sistema operativo
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting" /v "IncludeKernelFaults" /t REG_DWORD /d "0" /f
   REM Informar de eventos de apagado no planeados
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting" /v "IncludeShutdownErrs" /t REG_DWORD /d "0" /f

   REM MEJORA EXPERIENCIA DEL USUARIO DE WINDOWS (Al menos Windows Vista - el valor predeterminado es desactivado - se relaciona con CEIP)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Programa para la mejora de la experiencia del usuario de windows
   REM Permitir la redireccion corporativa de las cargas para la mejora de la experiencia del usuario
   REM Etiquetar los datos de mejora de la experiencia del usuario con un identificador de estudio

   REM COMUNICACIONES DE INTERNET (Al menos Windows Vista)
   REM configuracion de equipo > plantillas administrativas > Sistema > Administracion de comunicaciones de internet > Configuracion de comunicaciones de internet
   REM Desactivar el Programa para la mejora de la experiencia del usuario de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\SQMClient\Windows" "CEIPEnable" "REG_DWORD" "0"
   REM Desactivar el Programa para la mejora de la experiencia del usuario de Windows Messenger
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Messenger\Client" "CEIP" "REG_DWORD" "2"
   REM Desactivar la actualización automática de certificados raíz
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\SystemCertificates\AuthRoot" "DisableRootAutoUpdate" "REG_DWORD" "1"
   REM Desactivar pruebas activas del Indicador de estado de conectividad de red de Windows (NCSI - No quita la conexion pero hace que se retarden las conexiones)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\NetworkConnectivityStatusIndicator" "NoActiveProbe" "REG_DWORD" "1"
   REM Comprobaciones activas para estado red
   REM reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet" /v "EnableActiveProbing" /t REG_DWORD /d "0" /f
   REM Desactivar la actualización de archivos de contenido del Asistente para búsqueda
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\SearchCompanion" "DisableContentFileUpdates" "REG_DWORD" "1"
   REM Desactivar descargas de Internet de los asistentes para la publicación en Web y pedidos en línea
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoWebServices" "REG_DWORD" "1"
   REM Desactivar la búsqueda de controladores de dispositivo en Windows Update
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DriverSearching" "DontSearchWindowsUpdate" "REG_DWORD" "1"
   REM Desactivar el acceso a todas las características de Windows Update (Al menos sistemas operativos Windows Server 2003, Windows XP Professional Service Pack 1 o Windows 2000 Service Pack 3)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DisableWindowsUpdateAccess" /t REG_DWORD /d "1" /f

   REM HYPER-V, APP-V Y UEV
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'UevAgentService','UevAgentDriver','AppVClient','AppvVemgr','AppvVfs','AppvStrm','vmicvmsession','vmvss','vmicvss','vmbus','vmgid','VMBusHID','Vid','netvsc','HvHost','luafv','gencounter','hvcrash','hvservice','vm3dservice','vmicguestinterface','vmicheartbeat','vmickvpexchange','vmicrdv','vmicshutdown','vmictimesync','bttflt' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -NoRestart"
   bcdedit /set hypervisorlaunchtype off >> "%log_file%"

   REM APP-V (Se requiere al menos Windows Server 2016 o Windows 10)
   REM configuracion de equipo > plantillas administrativas > Sistema > App-V
   REM Habilitar el cliente de App-V.
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\AppV\Client" "Enabled" "REG_DWORD" "0"
   REM configuracion de equipo > plantillas administrativas > Sistema > App-V > CEIP
   REM Programa para la mejora de la experiencia del usuario (CEIP)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\AppV\CEIP" "CEIPEnable" "REG_DWORD" "0"
   REM configuracion de equipo > plantillas administrativas > Sistema > App-V > Virtualizacion
   REM Habilitar virtualización dinámica
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\AppV\Client\Virtualization" "EnableDynamicVirtualization" "REG_DWORD" "0"

   REM VIRTUALIZACION DE LA EXPERIENCIA DE USUARIO DE MICROSOFT UEV (Al menos Windows Server 2008 R2 o Windows 7)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Virtualizacion de la experiencia de usuario de microsoft
   REM Configuracion de sincronizacion de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "DesktopSettings" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "EaseOfAccessSettings" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "NetworkPrinters" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "RoamingCredentialSettings" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "ThemeSettings" "REG_DWORD" "0"
   REM Habilitar UEV
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent" "Enabled" "REG_DWORD" "0"
   REM No sincronizar aplicaciones de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration" "DontSyncWindows8AppSettings" "REG_DWORD" "1"
   REM Sincronizar aplicaciones de Windows que no aparecen en la lista
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration" "SyncUnlistedWindows8Apps" "REG_DWORD" "0"
   REM MAS UEV*

   REM PERFILES DE USUARIO (Al menos Windows Vista)
   REM configuracion de equipo > plantillas administrativas > Sistema > Perfiles de usuario
   REM Desactivar el identificador de publicidad
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" "DisabledByGroupPolicy" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CPSS\Store\AdvertisingInfo" "Value" "REG_DWORD" "0"

   REM MAPAS (Se requiere al menos Windows 10)
   sc stop MapsBroker >> "%log_file%"
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\MapsBroker" "Start" "REG_DWORD" "4"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Mapas
   REM Desactivar el trafico de red no solicitado en la pagina de configuracion de Mapas sin conexion.
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Maps" "AllowUntriggeredNetworkTrafficOnSettingsPage" "REG_DWORD" "0"
   REM Desactivar la descarga automatica y la actualizacion de datos de mapa
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Maps" "AutoDownloadAndUpdateMapData" "REG_DWORD" "0"

   REM RECOPILACION DE DATOS Y VERSIONES PRELIMINARES (Al menos Windows Server 2016, Windows 10 versión 1809)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'DiagTrack','WdiSystemHost','WdiServiceHost','wuqisvc','whesvc','diagnosticshub.standardcollector.service' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM configuracion de equipo > plantillas administrativas > componentes de windows > Recopilacion de datos y versiones preliminares
   REM Permitir datos de diagnostico
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" "AllowTelemetry" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" "MaxTelemetryAllowed" "REG_DWORD" "0"
   REM Permitir canalizacion de datos comerciales
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowCommercialDataPipeline" "REG_DWORD" "0"
   REM Permitir el procesamiento de Analisis de escritorio
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowDesktopAnalyticsProcessing" "REG_DWORD" "0"
   REM Permitir que el nombre del dispositivo se envie junto a los datos de diagnostico de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowDeviceNameInTelemetry" "REG_DWORD" "0"
   REM Permitir el procesamiento de comprobacion de actualizaciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowUpdateComplianceProcessing" "REG_DWORD" "0"
   REM Permitir procesamiento de nube de WUfB
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowWUfBCloudProcessing" "REG_DWORD" "0"
   REM Desactivar el visor de datos de diagnóstico
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "DisableDiagnosticDataViewer" "REG_DWORD" "1"
   REM Deshabilitar descargas de OneSettings
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "DisableOneSettingsDownloads" "REG_DWORD" "1"
   REM Habilitar auditoria de OneSettings
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "EnableOneSettingsAuditing" "REG_DWORD" "0"
   REM Limitar recopilacion de registros de diagnostico
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "LimitDiagnosticLogCollection" "REG_DWORD" "1"
   REM Limitar recopilacion de volcados
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "LimitDumpCollection" "REG_DWORD" "1"
   REM Limitar los datos de diagnostico opcionales para el analisis de escritorio
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "LimitEnhancedDiagnosticDataWindowsAnalytics" "REG_DWORD" "0"
   REM Configurar la recopilación de datos de exploración para Análisis de escritorio
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" "MicrosoftEdgeDataOptIn" "REG_DWORD" "0"
   REM No volver a mostrar notificaciones de comentarios
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "DoNotShowFeedbackNotifications" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Siuf\Rules" /v "PeriodInNanoSeconds" /t REG_DWORD /d "0" /f
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Siuf\Rules" /v "NumberOfSIUFInPeriod" /t REG_DWORD /d "0" /f
   REM mas telemetry
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy" "TailoredExperiencesWithDiagnosticDataEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CPSS\Store\TailoredExperiencesWithDiagnosticDataEnabled" "Value" "REG_DWORD" "0"

   REM SINCRONIZAR LA CONFIGURACION (Al menos Windows Server 2012, Windows 8 o Windows RT)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Sincronizar la configuracion
   REM Habilitar copia de seguridad de Windows
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\SettingSync" /v "EnableWindowsbackup" /t REG_DWORD /d "0" /f
   REM No sincronizar
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\SettingSync" "DisableSettingSync" "REG_DWORD" "2"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\SettingSync" "DisableSettingSyncUserOverride" "REG_DWORD" "1"

   REM DIRECTIVAS DEL SISTEMA OPERATIVO (Se requiere al menos Windows Server 2016 o Windows 10)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'cbdhsvc','cbdhsvc_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM configuracion de equipo > plantillas administrativas > Sistema > Directivas del sistema operativo
   REM Habilita la fuente de actividades
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableActivityFeed" "REG_DWORD" "0"
   REM Permitir el historial del Portapapeles
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "AllowClipboardHistory" "REG_DWORD" "0"
   REM Permitir la carga de actividades del usuario
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "UploadUserActivities" "REG_DWORD" "0"
   REM Permitir la publicación de las actividades del usuario
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "PublishUserActivities" "REG_DWORD" "0"
   REM Permitir la sincronización del Portapapeles entre dispositivos
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "AllowCrossDeviceClipboard" "REG_DWORD" "0"

   REM DIRECTIVAS DE GRUPO (Al menos Windows 2000)
   REM configuracion de equipo > plantillas administrativas > Sistema > Directivas de grupo
   REM Continuar experiencias en este dispositivo
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableCdp" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CrossDeviceResume\Configuration" "IsResumeAllowed" "REG_DWORD" "0"
   REM Vinculación de teléfono y PC en este dispositivo
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableMmx" "REG_DWORD" "0"
   REM Desactivar la actualización en segundo plano de la directiva de grupo
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "DisableBkGndGroupPolicy" /t REG_DWORD /d "1" /f
   REM configuracion de equipo > plantillas administrativas > Sistema > Directivas de grupo > Registro y seguimiento (Al menos sistemas operativos Windows Server 2003 o Windows XP Professional con SP2)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{F9C77450-3A41-477E-9310-9ACD617BD9E3}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{F9C77450-3A41-477E-9310-9ACD617BD9E3}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{0E28E245-9368-4853-AD84-6DA3BA35BB75}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{0E28E245-9368-4853-AD84-6DA3BA35BB75}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{17D89FEC-5C44-4972-B12D-241CAEF74509}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{17D89FEC-5C44-4972-B12D-241CAEF74509}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{1A6364EB-776B-4120-ADE1-B63A406A76B5}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{1A6364EB-776B-4120-ADE1-B63A406A76B5}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{3A0DBA37-F8B2-4356-83DE-3E90BD5C261F}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{3A0DBA37-F8B2-4356-83DE-3E90BD5C261F}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{5794DAFD-BE60-433f-88A2-1A31939AC01F}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{5794DAFD-BE60-433f-88A2-1A31939AC01F}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{6232C319-91AC-4931-9385-E70C2B099F0E}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{6232C319-91AC-4931-9385-E70C2B099F0E}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{6A4C88C6-C502-4f74-8F60-2CB23EDC24E2}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{6A4C88C6-C502-4f74-8F60-2CB23EDC24E2}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{7150F9BF-48AD-4da4-A49C-29EF4A8369BA}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{7150F9BF-48AD-4da4-A49C-29EF4A8369BA}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{728EE579-943C-4519-9EF7-AB56765798ED}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{728EE579-943C-4519-9EF7-AB56765798ED}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{74EE6C03-5363-4554-B161-627540339CAB}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{74EE6C03-5363-4554-B161-627540339CAB}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{91FBB303-0CD5-4055-BF42-E512A681B325}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{91FBB303-0CD5-4055-BF42-E512A681B325}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{A3F3E39B-5D83-4940-B954-28315B82F0A8}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{A3F3E39B-5D83-4940-B954-28315B82F0A8}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{AADCED64-746C-4633-A97C-D61349046527}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{AADCED64-746C-4633-A97C-D61349046527}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{B087BE9D-ED37-454f-AF9C-04291E351182}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{B087BE9D-ED37-454f-AF9C-04291E351182}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{BC75B1ED-5833-4858-9BB8-CBF0B166DF9D}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{BC75B1ED-5833-4858-9BB8-CBF0B166DF9D}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{C418DD9D-0D14-4efb-8FBF-CFE535C8FAC7}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{C418DD9D-0D14-4efb-8FBF-CFE535C8FAC7}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E47248BA-94CC-49c4-BBB5-9EB7F05183D0}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E47248BA-94CC-49c4-BBB5-9EB7F05183D0}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E4F48E54-F38D-4884-BFB9-D4D2E5729C18}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E4F48E54-F38D-4884-BFB9-D4D2E5729C18}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E5094040-C46C-4115-B030-04FB2E545B00}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E5094040-C46C-4115-B030-04FB2E545B00}" "TraceLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E62688F0-25FD-4c90-BFF5-F508B9D2E31F}" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E62688F0-25FD-4c90-BFF5-F508B9D2E31F}" "TraceLevel" "REG_DWORD" "0"

   REM UBICACION Y SENSORES (Al menos Windows Server 2008 R2 o Windows 7)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'lfsvc','SensrSvc','SensorService','SensorDataService' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM configuracion de equipo > plantillas administrativas > componentes de windows > Ubicacion y sensores
   REM Desactivar scripting de ubicacion
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" "DisableLocationScripting" "REG_DWORD" "1"
   REM Desactivar sensores
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" "DisableSensors" "REG_DWORD" "1"
   REM Desactivar ubicacion
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" "DisableLocation" "REG_DWORD" "1"
   REM Desactivar el Servicio de localizacion de Windows (Solo compatible con Windows Server 2012, Windows 8, Windows RT, Windows Server 2012 R2, Windows 8.1 o Windows RT 8.1)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" /v "DisableWindowsLocationProvider" /t REG_DWORD /d "1" /f

   REM SESION DE SEGUIMIENTO DE EVENTOS DE INICIO (AUTOLOGGERS) (Win10/11)
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Diagtrack-Listener"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Circular Kernel Context Logger"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DefenderApiLogger"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\NtfsLog"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Cellcore"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\FilterMgr-Logger"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\CloudExperienceHostOobe"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DefenderAuditLogger"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\AppModel"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\CimFSUnionFS-Filter"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\EventLog-System"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\EventLog-Application"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\EventLog-Security"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagLog"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Diagtrack-Listener"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\FilterMgr-Logger"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\LwtNetLog"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Mellanox-Kernel"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Microsoft-Windows-AssignedAccess-Trace"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Microsoft-Windows-Rdp-Graphics-RdpIdd-Trace"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Microsoft-Windows-Setup"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\NBSMBLOGGER"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\PEAuthLog"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\NtfsLog"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\RadioMgr"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReFSLog"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\RdrLog"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\SetupPlatform"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\SetupPlatformTel"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\SpoolerLogger"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\SQMLogger"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\solidnvm-log"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\TCPIPLOGGER"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\TileStore"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Tpm"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\TPMProvisioningService"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\UBPM"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\WdiContextLog"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\WFP-IPsec Trace"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\WiFiDriverIHVSession"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\WiFiDriverIHVSessionRepro"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\WiFiSession"
   call :clean_autologger "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\WMI_Traces"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\WUDF" "LogEnable" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\WUDF" "LogLevel" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\WUDF" "LogFlags" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\WUDF" "Logkd" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Lsa\Credssp" "DebugLogLevel" "REG_DWORD" "0"
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Tracing\Microsoft\FirewallAPI" /v "Active" /t REG_DWORD /d "0" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Tracing\Microsoft\NCDTrace\UmBusDriver" /v "Active" /t REG_DWORD /d "0" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Tracing\Microsoft\PlugPlay\SETUPAPI" /v "Active" /t REG_DWORD /d "0" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Tracing\Microsoft\Profile" /v "Active" /t REG_DWORD /d "0" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Tracing\MSDTC\Modules" /v "Active" /t REG_DWORD /d "0" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Tracing\MSDTC\Modules\Transaction_Transitions" /v "Active" /t REG_DWORD /d "0" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Tracing\SCM\Regular" /v "TracingDisabled" /t REG_DWORD /d "1" /f

   REM SESION DE SEGUIMIENTO DE EVENTOS (Win10/11) (SE ACTIVARAN AUTOMATICAMENTE DE TODOS MODOS)
   REM for /f "skip=3 tokens=1,*" %%A in (' logman query -ets ') do (
   REM if not "%%A"=="" logman stop "%%A" -ets >> "%log_file%" )

   REM FECHA Y HORA (Win10/11)
   REM Puedes impedir que Windows configure la hora automaticamente.
   REM reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\W32Time\Parameters" /v "Type" /t REG_SZ /d "NoSync" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\W32time\TimeProviders\NtpClient" /v "Enabled" /t REG_DWORD /d "0" /f
   REM reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\W32Time" /v "Start" /t REG_DWORD /d "4" /f
   REM reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\tzautoupdate" /v "Start" /t REG_DWORD /d "4" /f
   REM reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\autotimesvc" /v "Start" /t REG_DWORD /d "4" /f

   REM INTERNET EXPLORER (Win10/11)
   REM Activar Sitios sugeridos
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Suggested Sites" /v "Enabled" /t REG_DWORD /d "0" /f
   REM Permitir a los servicios Microsoft ofrecer sugerencias mejoradas mientras el usuario escribe en la barra de direcciones
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer" /v "AllowServicePoweredQSA" /t REG_DWORD /d "0" /f
   REM Desactivar la característica Autocompletar para direcciones web
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\Explorer\AutoComplete" /v "AutoSuggest" /t REG_SZ /d "No" /f
   REM Desactivar geoubicación del explorador
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Geolocation" "PolicyDisableGeolocation" "REG_DWORD" "1"
   REM Impedir la administración de SmartScreen de Microsoft Defender
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\PhishingFilter" "EnabledV9" "REG_DWORD" "0"
   REM Elige si los empleados pueden configurar la Vista de compatibilidad
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\BrowserEmulation" /v "DisableSiteListEditing" /t REG_DWORD /d "1" /f
   REM Desactivar la característica Pasar de página con predicción de página
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\FlipAhead" /v "Enabled" /t REG_DWORD /d "0" /f

   REM BLOQUEO DE CONTROLES ACTIVEX (Win10/11)
   REM El bloqueo de controles ActiveX descarga periódicamente una nueva lista de controles ActiveX no actualizados que deberían bloquearse.
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Internet Explorer\VersionManager" "DownloadVersionList" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\AxInstSV" "Start" "REG_DWORD" "4"

   REM SINCRONIZACION DE CORREO (Win10/11)
   REM Para desactivar la aplicación Correo de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Mail" "ManualLaunchAllowed" "REG_DWORD" "0"

   REM CUENTA DE MICROSOFT (Win10/11 si esta desactivado no permitira el login de ms account en Store para juegos como minecraft) 
   REM Para desactivar la aplicación Correo de Windows
   REM reg add "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\wlidsvc" /v "Start" /t REG_DWORD /d "4" /f

   REM ADMINISTRADOR DE LICENCIAS (Win10/11) (puede causar fallar de logeo y activacion)
   REM Puedes desactivar el tráfico relacionado con el Administrador de licencias
   REM reg add "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\LicenseManager" /v "Start" /t REG_DWORD /d "4" /f

   REM CONFIG GENERAL (Win10/11)
   REM Dejar que los sitios web ofrezcan contenido relevante a nivel local mediante el acceso a mi lista de idiomas
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "HttpAcceptLanguageOptOut" "REG_DWORD" "1"
   REM MAS (TECLADO VIRTUAL)
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "ShowAutoCorrection" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "ShowCasing" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "ShowShiftLock" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "ShowTextPrediction" "REG_DWORD" "0"
REM ============================================= END TELEMETRY

REM ============================================= COMPLETE SMART SCREEN
   REM EDGE
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Microsoft Edge
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Edge" /v "PreventOverride" /t REG_DWORD /d "1" /f
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Edge" "SmartScreenEnabled" "REG_DWORD" "0"
   REM Permitir que Microsoft Edge se inicie previamente al iniciar Windows, cuando el sistema está inactivo y cada vez que se cierra Microsoft Edge
   REM Permitir que Microsoft Edge inicie y cargue las páginas Inicio y Nueva pestaña en el inicio de Windows y cada vez que se cierre Microsoft Edge
   REM Permitir telemetría extendida para la pestaña Libros
   REM Impedir que Microsoft Edge recopile información de iconos dinámicos al anclar un sitio a Inicio

   REM SMART SCREEN DE WINDOWS DEFENDER (Al menos Windows Server 2016, Windows 10 versión 1809) 
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Smart screen windows defender
   REM Configurar App Install Control
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\SmartScreen" "ConfigureAppInstallControlEnabled" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\SmartScreen" "ConfigureAppInstallControl" "REG_SZ" "Anywhere"
   REM Configurar SmartScreen de Windows Defender (GPO)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableSmartScreen" "REG_DWORD" "0"
   REM Configurar SmartScreen de Windows Defender (REG) este valor es ignorado si esta por GPO
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" "SmartScreenEnabled" "REG_SZ" "Off"
   REM Configurar SmartScreen de Windows Defender Edge
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Edge" "SmartScreenEnabled" "REG_DWORD" "0"
   REM Servicio habilitado
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WTDS\Components" "ServiceEnabled" "REG_DWORD" "0"
   REM Recopilacion automatica de datos
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WTDS\Components" "CaptureThreatWindow" "REG_DWORD" "0"
   REM PREVENIR ACTIVACION POR Smart App Control
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\CI\Policy" "VerifiedAndReputablePolicyState" "REG_DWORD" "0"
   REM Para desactivar el Active SmartScreen de Microsoft Defender para verificar el contenido web (URL) que usan las aplicaciones de Microsoft Store
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" "EnableWebContentEvaluation" "REG_DWORD" "0"

   REM EXPLORADOR DE ARCHIVOS (Win8+)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Explorador de archivos
   REM Configurar SmartScreen de Windows Defender (GPO)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableSmartScreen" "REG_DWORD" "0"
   REM Configurar SmartScreen de Windows Defender (REG) este valor es ignorado si esta por GPO
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" "SmartScreenEnabled" "REG_SZ" "Off"
   REM No mostrar la notificación 'nueva aplicación instalada'
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "NoNewAppAlert" "REG_DWORD" "1"
   REM MAS EXPLORADOR DE ARCHIVOS (WIN11)*
REM ============================================= END SMART SCREEN

REM =============================================  DEFENDER EXCLUSIONS
   call :run_ps "Add-MpPreference -ExclusionPath (Join-Path $env:LOCALAPPDATA 'D3DSCache'), (Join-Path $env:SystemRoot 'Security'), (Join-Path $env:UserProfile 'NTUser.dat'), (Join-Path $env:LOCALAPPDATA 'Temp'), (Join-Path $env:SystemRoot 'Temp'), (Join-Path $env:SystemRoot 'Prefetch'), (Join-Path $env:LOCALAPPDATA 'NVIDIA'), (Join-Path $env:ProgramData 'NVIDIA Corporation'), (Join-Path $env:ProgramData 'NVIDIA'), (Join-Path $env:LOCALAPPDATA 'AMD'), (Join-Path $env:ProgramData 'AMD'), (Join-Path $env:ProgramData 'INTEL'), (Join-Path $env:LOCALAPPDATA 'INTEL'), (Join-Path ${env:ProgramFiles(x86)} 'Steam'), (Join-Path $env:ProgramFiles 'Epic Games'), (Join-Path $env:ProgramFiles 'Riot Games'), (Join-Path $env:SystemDrive '$Recycle.Bin'), (Join-Path $env:SystemRoot 'System32'), (Join-Path $env:SystemRoot 'SoftwareDistribution') -ErrorAction SilentlyContinue"
REM ============================================= END DEFENDER EXCLUSIONS

REM ============================================= END GLOBAL REGKEYS
echo === END GLOBAL REGKEYS === >> "%log_file%"
REM ============================================= KEY BY OS
echo %alert_log%Ajustes globales aplicados, siguiendo con ajustes por os..
REM ============================================= KEY WIN10
if /i "%os_ver%"=="10" (
   echo === REGKEYS WIN10 === >> "%log_file%"
   echo %alert_log%Aplicando ajustes para Win10..

   REM MAS SYSTEM GRAL*
   REM WINDOWED GAMES OPTIMIZATION
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\DirectX\UserGpuPreferences" "DirectXUserGlobalSettings"
   REM GAME MODE
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "AutoGameModeEnabled" "REG_DWORD" "0"
   REM GAME BAR
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "UseNexusForGameBarEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "GamepadNexusChordEnabled" "REG_DWORD" "0"
   REM Grabacion y difusion de juegos (Win10/11)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" "REG_DWORD" "0"
   REM SERVICIO de grabación y transmisión de Xbox Game Bar
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'BcastDVRUserService','BcastDVRUserService_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM MAS RAM*
   REM Utiliza el almacenamiento grande en cache de la memoria del sistema para mejorar microstuttering (old-maybe w10)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "LargeSystemCache" "REG_DWORD" "1"
   REM En sistemas recientes no hay ventajas al evitar que los controladores puedan paginarse (old-maybe w10)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "DisablePagingExecutive" "REG_DWORD" "1"

   REM BLOCK CONEXION CORTANA (WIN10)
   reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsFirewall\FirewallRules" /v "{0DE40C8E-C126-4A27-9371-A27DAB1039F7}" /t REG_SZ /d "v2.25|Action=Block|Active=TRUE|Dir=Out|Protocol=6|App=%windir%\SystemApps\Microsoft.Windows.Cortana_cw5n1h2txyewy\searchUI.exe|Name=Block outbound Cortana|" /f >nul 2>&1
   if !errorlevel! equ 0 (
      echo [AddModifyKey-Ok] Cortana firewall rule added >> "%log_file%"
   ) else (
      echo [AddModifyKey-Error] Cortana firewall rule failed >> "%log_file%"
   )

   REM MAS UEV*
   REM VIRTUALIZACION DE LA EXPERIENCIA DE USUARIO DE MICROSOFT (Al menos Windows Server 2008 R2 o Windows 7)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Virtualizacion de la experiencia de usuario de microsoft
   REM Usar User Experience Virtualization UE-V (Solo se aplica a Windows 10 o a versiones anteriores)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration" "SyncEnabled" "REG_DWORD" "0"

   REM OPTIMIZACION DE ENTREGA (Se requiere al menos Windows Server 2016 o Windows 10)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Optimizacion de entrega
   REM Modo de descarga
   REM 0 = solo HTTP, sin emparejamiento, 1 = HTTP combinado con emparejamiento detrás de la misma NAT, 2 = HTTP combinado con emparejamiento en un grupo privado
   REM 3 = HTTP combinado con emparejamiento de Internet, 99 = solo HTTP, sin emparejamiento, sin uso del servicio en la nube DO, 100 = Modo de omisión, en desuso en Windows 11
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode" "REG_DWORD" "100"
   
   REM MAS MENU INICIO Y BARRA DE TAREAS*
   REM Permitir widgets en la barra de tareas (win10)
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarDa" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "DisallowShaking" "REG_DWORD" "1"

   start "" explorer.exe >nul 2>&1
   echo %alert_log%Ajustes para Windows 10 aplicados.
   echo %alert_success%Todos los ajustes se han completado. Puede revisar logs.
   echo === END REGKEYS WIN10 === >> "%log_file%"
   pause
   goto menu_system

) else if /i "%os_ver%"=="11" (
   REM ============================================= KEY WIN11
   echo === REGKEYS WIN11 === >> "%log_file%"
   echo %alert_log%Aplicando ajustes para Win11..

   REM MAS SYSTEM GRAL*
   REM En Win11 mantener estas opciones activas.
   REM HAGS: Hardware-accelerated GPU scheduling
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode" "REG_DWORD" "2"
   REM WINDOWED GAMES OPTIMIZATION + VRR
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\DirectX\UserGpuPreferences" "DirectXUserGlobalSettings" "REG_SZ" "SwapEffectUpgradeEnable=1;VRROptimizeEnable=0;"
   REM GAME MODE
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "AutoGameModeEnabled" "REG_DWORD" "1"
   REM GAME BAR
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "UseNexusForGameBarEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "GamepadNexusChordEnabled" "REG_DWORD" "0"
   REM Grabacion y difusion de juegos (Win10/11)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" "REG_DWORD" "0"
   REM SERVICIO de grabación y transmisión de Xbox Game Bar
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'BcastDVRUserService','BcastDVRUserService_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM RECALL (Como mínimo, Windows 11 Pro, Enterprise o Education con el Espacio aislado de Windows)
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName Recall -NoRestart"
   REM "%SystemRoot%\System32\Dism.exe" /Online /disable-feature /featurename:recall /Quiet /NoRestart >> "%log_file%"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WSAIFabricSvc" "Start" "REG_DWORD" "4"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "AllowRecallEnablement" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "AllowRecallExport" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "DisableAIDataAnalysis" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "DisableSettingsAgent" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "DisableClickToDo" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "RemoveMicrosoftCopilotApp" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "ConfigureAgentConnectors" "REG_DWORD" "2"

   REM BLOCK CONEXION CORTANA (WIN11)
   reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules" /v "{8C54B83B-8349-4C9C-9E92-0123AC54857D}" /t REG_SZ /d "v2.33|Action=Block|Active=TRUE|Dir=Out|App=%windir%\SystemApps\MicrosoftWindows.Client.CBS_cw5n1h2txyewy\SearchHost.exe|Name=cortanablock|" /f >nul 2>&1
   if !errorlevel! equ 0 (
      echo [AddModifyKey-Ok] Cortana firewall rule added >> "%log_file%"
   ) else (
      echo [AddModifyKey-Error] Cortana firewall rule failed >> "%log_file%"
   )

   REM BCDEDIT (TIMERS)
   echo === BCDEDIT TIMER DEFAULT === >> "%log_file%"
   bcdedit /deletevalue useplatformtick >> "%log_file%"
   bcdedit /deletevalue useplatformclock >> "%log_file%"
   bcdedit /deletevalue disabledynamictick >> "%log_file%"
   bcdedit /deletevalue tscsyncpolicy >> "%log_file%"
   echo === END BCDEDIT TIMER === >> "%log_file%"

   REM MAS SISTEMA DE ARCHIVOS*
   REM Nivel predeterminado de NTFS (probablemente Win11+)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDefaultTier" "REG_DWORD" "2"
   REM Habilitar el uso de bloque no paginado de NTFS (probablemente Win11+)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsForceNonPagedPoolAllocation" "REG_DWORD" "1"
   REM Subprocesos de trabajo de vaciado paralelo de NTFS (probablemente Win11+)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsParallelFlushWorkers" "REG_DWORD" "0"

   REM MENU CLASICO DE W10 PARA W11
   call :reg_add_log "HKEY_CURRENT_USER\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" "/ve"
   REM FINALIZAR TAREA CON BOTON DERECHO
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" "TaskbarEndTask" "REG_DWORD" "1"

   REM ILUMINACION DINAMICA(*)
   REM Usar la iluminacion dinamica en mis dispositivos
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Lighting" "AmbientLightingEnabled" "REG_DWORD" "0"
   REM Las aplicaciones en primer plano controlan la iluminacion

   REM MAS WIDGETS*
   REM Deshabilitar panel de widgets (Como mínimo Windows 11 versión 22H2)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Dsh" "DisableWidgetsBoard" "REG_DWORD" "0"
   REM Deshabilitar widgets en la pantalla de bloqueo (Como mínimo Windows 11 versión 22H2)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Dsh" "DisableWidgetsOnLockScreen" "REG_DWORD" "0"

   REM THEMES DESDE UBICACIONES DE RED (Como mínimo Windows 11 versión 22H2)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Themes" "EnableThemeFileRemoteResource" "REG_DWORD" "0"

   REM MAS SEARCH(*)
   REM https://ctfmon.vercel.app
   REM PARA IMPEDIR QUE CTFMON.EXE CARGUE DATOS EN W11 > HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Input > InputServiceEnabled / InputServiceEnabledForCCI DWORD 0
   REM "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\TextInputManagementService"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Input" "InputServiceEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Input" "InputServiceEnabledForCCI" "REG_DWORD" "0"

   REM MAS MENU INICIO Y BARRA DE TAREAS*
   REM Ocultar el botón TaskView (Como mínimo, Windows 11 Pro, Enterprise o Education con el Espacio aislado de Windows)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "HideTaskViewButton" "REG_DWORD" "1"
   REM Quitar recomendaciones de sitios web personalizados de la seccion Recomendaciones del menu Inicio (Windows 11 SE)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "HideRecommendedPersonalizedSites" "REG_DWORD" "1"
   REM Quitar seccion recomendada del menu Inicio (Windows 11 SE)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "HideRecommendedSection" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\current\device\Education" "IsEducationEnvironment" "REG_DWORD" "1"
   REM BADGES
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarBadges" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarFlashing" "REG_DWORD" "0"  

   REM MAS EXPLORADOR DE ARCHIVOS (WIN11)*
   REM Mostrar archivos en función de la cuenta y la actividad del proveedor en la nube (Como mínimo Windows 11 versión 22H2)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableGraphRecentItems" "REG_DWORD" "0"
   REM Deshabilitar Explorador de archivos característica para iniciar previamente una ventana en segundo plano (Como mínimo Windows 11 versión 22H2)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableFileExplorerPrelaunch" "REG_DWORD" "1"
   REM Desactivar la integración de origen de configuración avanzada en Explorador de archivos (Como mínimo Windows 11 versión 22H2)
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableAdvancedSettingsSourceIntegration" "REG_DWORD" "1"

   REM MAS CONTENIDO OPTIMIZADO EN NUBE (WIN11)*
   REM Desactivar introduccion
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableGetStarted" "REG_DWORD" "1"
   REM Desactivar la pantalla de anclaje de copilot
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableCopilotPinScreen" "REG_DWORD" "1"

   REM OOBE (Se requiere al menos Windows 11)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > OOBE
   REM Permitir actualizaciones en OOBE
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OOBE" "AllowOOBEUpdates" "REG_DWORD" "0"
   REM No iniciar la experiencia de configuracion de privacidad durante el inicio de sesion del usuario
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OOBE" /v "DisablePrivacyExperience" /t REG_DWORD /d "1" /f

   REM PAINT (Como mínimo Windows 11 versión 22H2)
   REM Deshabilitar Cocreador
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint" "DisableCocreator" "REG_DWORD" "1"
   REM Deshabilitar relleno generativo
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint" "DisableGenerativeFill" "REG_DWORD" "1"
   REM Deshabilitar Generador de imágenes
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint" "DisableImageCreator" "REG_DWORD" "1"
   
   REM MAS PRIVACIDAD DE LA APLICACION(*)
   REM Permitir que las aplicaciones de Windows accedan al contenido de texto desde aplicaciones en primer plano (Al menos Windows 11 versión 25H2)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessForegroundText" "REG_DWORD" "2"

   REM OPTIMIZACION DE ENTREGA (Se requiere al menos Windows Server 2016 o Windows 10)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Optimizacion de entrega
   REM Modo de descarga
   REM 0 = solo HTTP, sin emparejamiento, 1 = HTTP combinado con emparejamiento detrás de la misma NAT, 2 = HTTP combinado con emparejamiento en un grupo privado
   REM 3 = HTTP combinado con emparejamiento de Internet, 99 = solo HTTP, sin emparejamiento, sin uso del servicio en la nube DO, 100 = Modo de omisión, en desuso en Windows 11
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode" "REG_DWORD" "99"

   start "" explorer.exe >nul 2>&1
   echo %alert_log%Ajustes para Windows 11 aplicados.
   echo %alert_success%Todos los ajustes se han completado. Puede revisar logs.
   echo === END REGKEYS WIN11 === >> "%log_file%"
   pause
   goto menu_system

) else (
   start "" explorer.exe >nul 2>&1
   echo %alert_log%Ajustes omitidos.
   echo %alert_success%No se han realizado ajustes. Puede revisar logs.
   echo === END REGKEYS === >> "%log_file%"
   pause
   goto menu_system
)

REM =============================================
REM DEFAULT VALUES
REM =============================================
:opcion_3
   echo === RESET REGKEYS === >> "%log_file%"
   echo %alert_log%Restableciendo ajustes predeterminados ..
   taskkill /F /IM explorer.exe >nul 2>&1

   REM WIN32PRIORITY default
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" "REG_DWORD" "2"
   REM MAS SYSTEM GRAL*

   REM HAGS: Hardware-accelerated GPU scheduling
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode"
   REM WINDOWED GAMES OPTIMIZATION + VRR
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\DirectX\UserGpuPreferences" "DirectXUserGlobalSettings"
   REM GAME MODE
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "AutoGameModeEnabled"
   REM GAME BAR
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "UseNexusForGameBarEnabled"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\GameBar" "GamepadNexusChordEnabled"
   REM Grabacion y difusion de juegos (Win10/11)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR"
   REM SERVICIO de grabación y transmisión de Xbox Game Bar
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'BcastDVRUserService','BcastDVRUserService_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM PRIVACIDAD DE LA APLICACION (Se requiere al menos Windows Server 2016 o Windows 10)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Privacidad de la aplicacion
   REM Permitir que las aplicaciones de Windows accedan al microfono
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsAccessMicrophone" /f
   REM Permitir que las aplicaciones de Windows accedan a la camara
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsAccessCamera" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\FrameServer" "Start" "REG_DWORD" "3"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\FrameServerMonitor" "Start" "REG_DWORD" "3"
   REM Permitir que las aplicaciones de Windows accedan a las notificaciones
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsAccessNotifications" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WpnService" "Start" "REG_DWORD" "2"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WpnUserService" "Start" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows se ejecuten en el fondo
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsRunInBackground"
   REM Permitir que las aplicaciones de Windows accedan a la ubicacion
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessLocation" 
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\lfsvc" "Start"
   REM Permitir que las aplicaciones de Windows accedan al movimiento
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessMotion"
   REM Permitir que las aplicaciones de Windows controlen las radios
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessRadios"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\RmSvc" "Start" "REG_DWORD" "2"
   REM Permitir que las aplicaciones de Windows usen generacion de imagenes
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessSystemAIModels"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WSAIFabricSvc" "Start" "REG_DWORD" "3"
   REM Permitir que las aplicaciones de Windows accedan a dispositivos de confianza
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessTrustedDevices"
   REM Permitir que las aplicaciones de Windows accedan a la deteccion de presencia
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessHumanPresence"
   REM Permitir que las aplicaciones de Windows accedan a la informacion de diagnostico sobre otras aplicaciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsGetDiagnosticInfo"
   REM Permitir que las aplicaciones de Windows accedan a la informacion de la cuenta
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessAccountInfo"
   REM Permitir que las aplicaciones de Windows accedan a las tareas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessTasks"
   REM Permitir que las aplicaciones de Windows accedan a los mensajes
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessMessaging"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\MessagingService" "Start" "REG_DWORD" "3"
   REM Permitir que las aplicaciones de Windows accedan al calendario
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessCalendar"
   REM Permitir que las aplicaciones de Windows accedan al correo electronico
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessEmail"
   REM Permitir que las aplicaciones de Windows desactiven el borde de captura de pantalla
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessGraphicsCaptureWithoutBorder"
   REM Permitir que las aplicaciones de Windows realicen llamadas telefonicas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessPhone"
   REM Permitir que las aplicaciones de Windows accedan al historial de llamadas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessCallHistory"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'PhoneSvc','TapiSrv','dmwappushservice' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM Permitir la activacion de las aplicaciones de Windows mediante voz
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsActivateWithVoice"
   REM Permitir que las aplicaciones de Windows se activen mediante voz cuando el sistema esta bloqueado
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsActivateWithVoiceAboveLock"
   REM Permitir que las aplicaciones de Windows se comuniquen con dispositivos desemparejados
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsSyncWithDevices"
   REM Permitir que las aplicaciones de Windows tengan acceso a los contactos
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessContacts"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'PimIndexMaintenanceSvc','PimIndexMaintenanceSvc_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM Permitir que las aplicaciones de Windows tengan acceso a los movimientos del usuario mientras se ejecutan en segundo plano
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessBackgroundSpatialPerception"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'perceptionsimulation','spectrum' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM Permitir que las aplicaciones de Windows tengan acceso a un dispositivo de seguimiento ocular
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessGazeInput"
   REM Permitir que las aplicaciones de Windows tomen capturas de pantalla de varias ventanas o pantallas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessGraphicsCaptureProgrammatic"
   REM call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'CaptureService','CaptureService_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM Permitir que las aplicaciones de Windows usen la biblioteca de musica
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessMusicLibrary"
   REM Permitir que las aplicaciones accedan a las claves de paso
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessPasskeys"
   REM Permitir que las aplicaciones enumeren las claves de paso
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessPasskeysEnumeration"
   REM Permitir que las aplicaciones de Windows accedan al contenido de texto desde aplicaciones en primer plano (Al menos Windows 11 versión 25H2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessForegroundText"
   REM MAS PRIVACIDAD DE LA APLICACION(*)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userDataTasks" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userDataTasks" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\activity" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\activity" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\cellularData" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\cellularData" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\chat" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\chat" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\gazeInput" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\gazeInput" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureProgrammatic" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureProgrammatic" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureWithoutBorder" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureWithoutBorder" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\humanInterfaceDevice" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\humanInterfaceDevice" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\musicLibrary" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\musicLibrary" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\picturesLibrary" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\picturesLibrary" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\videosLibrary" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\videosLibrary" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\documentsLibrary" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\documentsLibrary" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\downloadsFolder" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\downloadsFolder" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCall" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCall" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\radios" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\radios" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\sensors.custom" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\sensors.custom" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\broadFileSystemAccess" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\broadFileSystemAccess" "Value" "REG_SZ" "Allow"
   REM -
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\systemAIModels" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\systemAIModels" "Value" "REG_SZ" "Allow"
   REM PREFERIBLE NO CAMBIAR
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener" /v "Value" /t REG_SZ /d "Allow" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" /v "Value" /t REG_SZ /d "Allow" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam" /v "Value" /t REG_SZ /d "Allow" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\bluetooth" /v "Value" /t REG_SZ /d "Allow" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\bluetoothSync" /v "Value" /t REG_SZ /d "Allow" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\usb" /v "Value" /t REG_SZ /d "Allow" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\wifiData" /v "Value" /t REG_SZ /d "Allow" /f
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\wiFiDirect" /v "Value" /t REG_SZ /d "Allow" /f

   REM MMCSS + GRAPHICS SVC
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "SystemResponsiveness" "REG_DWORD" "20"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex" "REG_DWORD" "10"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" "Priority" "REG_DWORD" "2"
   REM SVC GESTION DE MMCSS
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\MMCSS" "Start" "REG_DWORD" "2"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\bam" "Start" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\dam" "Start" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\GraphicsPerfSvc" "Start" "REG_DWORD" "3"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\PerfHost" "Start" "REG_DWORD" "3"

   REM PRIORIDAD PARA SERVICIOS IMPORTANTES DEL SISTEMA
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" "CpuPriorityClass"
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" "IoPriority"
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\dwm.exe\PerfOptions" "CpuPriorityClass"
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\dwm.exe\PerfOptions" "IoPriority"
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsMpEng.exe\PerfOptions" "CpuPriorityClass"
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsMpEngCP.exe\PerfOptions" "CpuPriorityClass"
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsSense.exe\PerfOptions" "CpuPriorityClass"

   REM DPC/IRS LATENCIES
   for %%r in ("ExitLatency" "ExitLatencyCheckEnabled" "Latency" "LatencyToleranceDefault" "LatencyToleranceFSVP" "RtlCapabilityCheckLatency" "LatencyToleranceVSyncEnabled" "LatencyTolerancePerfOverride" "LatencyToleranceScreenOffIR" ) do ( call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "%%r")

   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Reliability" "TimeStampInterval" "REG_DWORD" "1"

   REM SH (SEGMENT HEAP GLOBAL)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Segment Heap" "Enabled"
   REM FTH (FAULT TOLERANT HEAP)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\FTH" "Enabled" "REG_DWORD" "1"

   call :run_ps "$m=(Get-Command Set-ProcessMitigation).Parameters['Enable'].Attributes.ValidValues;$ok=0;$m|ForEach-Object{Set-ProcessMitigation -System -Enable $_ -ErrorAction SilentlyContinue;$ok++};Write-Output ('[ProcessMitigation]: ' + $ok + '/' + $m.Count + ' mitigaciones procesadas')"
   REM Process and Kernel Mitigations
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "MitigationOptions" "REG_BINARY" "002222202220222222202222222222220022222222222222"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "MitigationAuditOptions" "REG_BINARY" "022222020202202222222222222222220022220222222222"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "KernelSEHOPEnabled"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "DisableExceptionChainValidation"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "EnableCfg"

   REM NTFS/REFS MITIGATIONS 
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager" "ProtectionMode"

   REM SISTEMA DE ARCHIVOS (Se requiere al menos Windows Server 2016 o Windows 10) (RUTA LOCAL "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\FileSystem")
   REM configuracion de equipo > plantillas administrativas > Sistema > Sistema de archivos
   REM Habilitar rutas de acceso win32 largas
   REM reg delete "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\FileSystem" /v "LongPathsEnabled" /f
   REM configuracion de equipo > plantillas administrativas > Sistema > Sistema de archivos > NTFS
   REM Opciones de creación de nombre corto
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDisable8dot3NameCreation"
   REM No permitir la compresión en todos los volúmenes NTFS
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDisableCompression"
   REM No permitir el cifrado en todos los volúmenes NTFS
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDisableEncryption"
   REM Habilitar el cifrado del archivo de paginación NTFS
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsEncryptPagingFile"
   REM Habilitar o deshabilitar las características desusadas de TXF
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsEnableTxfDeprecatedFunctionality"
   REM Umbral de vaciado paralelo de NTFS
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsParallelFlushThreshold"
   REM MAS SISTEMA DE ARCHIVOS*
   REM Nivel predeterminado de NTFS (probablemente Win11+)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDefaultTier"
   REM Habilitar el uso de bloque no paginado de NTFS (probablemente Win11+)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsForceNonPagedPoolAllocation"
   REM Subprocesos de trabajo de vaciado paralelo de NTFS (probablemente Win11+)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsParallelFlushWorkers"

   REM MOUSE
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSpeed" "REG_SZ" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseThreshold1" "REG_SZ" "6"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseThreshold2" "REG_SZ" "10"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSensitivity" "REG_SZ" "10"
   REM TECLADO
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Keyboard" "KeyboardDelay" "REG_SZ" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Keyboard" "KeyboardSpeed" "REG_SZ" "31"

   REM AGRUPAR SERVICIOS SVCHOST
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control" "SvcHostSplitThresholdInKB" "REG_DWORD" "0x00380000"

   REM == RAM ==
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettings" "REG_DWORD" "0"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettingsOverrideMask"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "FeatureSettingsOverride"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "MoveImages"
   REM MAS RAM*
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "LargeSystemCache" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "DisablePagingExecutive" "REG_DWORD" "0"

   REM SYSMAIN
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" "EnablePrefetcher" "REG_DWORD" "3"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\SysMain" "Start" "REG_DWORD" "2"

   REM MEMORY COMPRESSION + PAGE COMBINING
   call :run_ps "try{Enable-MMAgent -MemoryCompression -ErrorAction Stop;Write-Output '[MMAGENT]: MemoryCompression enabled'}catch{Write-Output '[MMAGENT]: MemoryCompression error'}"
   REM call :run_ps "try{Enable-MMAgent -PageCombining -ErrorAction Stop;Write-Output '[MMAGENT]: PageCombining enabled'}catch{Write-Output '[MMAGENT]: PageCombining error'}"

   REM == NET ==
   REM CONFIGURACION QOS (TCP - GPO)
   REM configuracion de equipo > configuracion de windows > QoS basada en directiva
   REM especificar el nivel de rendimiento de entrada TCP - nivel 3 maximo rendimiento
   REM netsh int tcp set global autotuning=normal
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\QoS" "Tcp Autotuning Level"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\QoS" "Application DSCP Marking Request"

   REM RED
   REM configuracion de equipo > plantillas administrativas > Red > Programador de paquetes QoS
   REM Limitar ancho de banda reservable
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Psched" "NonBestEffortLimit"
   REM Limitar paquetes pendientes
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Psched" /v "MaxOutstandingSends" /f
   REM Establecer resolución del temporizador (WIN 11 EN ADELANTE PUEDE PERJUDICAR Y NO ES NECESARIO)
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Psched" /v "TimerResolution" /f
   REM configuracion de equipo > plantillas administrativas > Red > Indicador de estado conectividad de la red
   REM Especificar el sondeo pasivo
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\NetworkConnectivityStatusIndicator" /v "DisablePassivePolling" /f

   REM NAGLING
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "TcpAckFrequency"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "TCPNoDelay"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "TcpDelAckTicks"

   REM TELEMETRIA DE CONSUMO ENERGIA
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\TaggedEnergy" "DisableTaggedEnergyLogging" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\TaggedEnergy" "TelemetryMaxApplication" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\TaggedEnergy" "TelemetryMaxTagPerApplication" "REG_DWORD" "1"

   REM HWDIAGNOSTIC
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Diagnostics\DiagTrack\HwDebugRegisters" "Enabled"

   REM REGISTRO DE ENERGIA
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\ResidualEnergy" "EnableInlineAccounting" "REG_DWORD" "1"

   REM APAGADO (Al menos Windows Server 2012, Windows 8 o Windows RT)
   REM configuracion de equipo > plantillas administrativas > Sistema > Apagado
   REM Requerir uso de inicio rápido
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "HiberbootEnabled" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Power" "HiberbootEnabled" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "HibernateEnabled" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "HibernateEnabledDefault" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "EnergyEstimationEnabled" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "EventProcessorEnabled" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Power" "PerfCalculateActualUtilization" "REG_DWORD" "1"
   powercfg -h on >> "%log_file%" 2>&1

   REM THEMES DESDE UBICACIONES DE RED (Como mínimo Windows 11 versión 22H2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Themes" "EnableThemeFileRemoteResource"

   REM TIENDA/STORE (Al menos Windows Server 2012 R2, Windows 8.1 o Windows RT 8.1)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Tienda
   REM Desactivar Store
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsStore" /v "DisableStoreApps" /t REG_DWORD /d "1" /f
   REM Desactivar la descarga e instalacion automaticas de actualizaciones 
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsStore" "AutoDownload"
   REM Desactivar la oferta para actualizar a la version de Windows mas reciente
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsStore" "DisableOSUpgrade"

   REM ONE DRIVE
   REM configuracion de equipo > plantillas administrativas > componentes de windows > One drive
   REM Guardar documentos en OneDrive de forma predeterminada (Solo Windows Server 2012 R2, Windows 8.1 o Windows RT 8.1)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v "DisableLibrariesDefaultSaveToOneDrive" /t REG_DWORD /d "0" /f >nul 2>&1
   REM Impedir el uso de OneDrive para almacenar archivos (Al menos Windows Server 2008 R2 o Windows 7)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" "DisableFileSyncNGSC"
   REM Impedir el uso de OneDrive para almacenar archivos en Windows 8.1
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v "DisableFileSync" /t REG_DWORD /d "1" /f >nul 2>&1
   REM Impedir que los archivos de OneDrive se sincronicen a traves de conexiones de uso medido (Solo Windows Server 2012 R2, Windows 8.1 o Windows RT 8.1)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v "DisableMeteredNetworkFileSync" /t REG_DWORD /d "0" /f >nul 2>&1
   REM Impedir que se está generando el tráfico de red hasta que el usuario inicia sesión en OneDrive OneDrive
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\OneDrive" "PreventNetworkTrafficPreUserSignIn"

   REM INFRAESTRUCTURA DESCUBRIMIENTO DE REDES (COMPARTIR EN RED LOCAL) Function Discovery Resource Publication - Function Discovery Provider Host - SSDP Discovery - UPnP Device Host
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'FDResPub','fdPHost','SSDPSRV','upnphost','WMPNetworkSvc' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM ARCHIVOS SIN CONEXION
   REM Configuracion de equipo > plantillas administrativas > Red > Archivos sin conexion > Permitir o denegar el uso de la característica Archivos sin conexión
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\NetCache" "Enabled"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\CSC" "Start" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\CscService" "Start" "REG_DWORD" "3"

   REM SMB
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'LanmanWorkstation','LanmanServer','PeerDistSvc','Netlogon' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM IMPRESION
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'Spooler','PrintNotify','PrintDeviceConfigurationService','PrintScanBrokerService','PrintWorkflowUserSvc','PrintWorkflowUserSvc_*','Fax','McpManagementService','WiaRpc','stisvc' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM WINDOWS CONNECT NOW
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WCN\UI" "DisableWcnUi"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\wcncsvc" "Start" "REG_DWORD" "3"

   REM WINDOWS INK
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsInkWorkspace" "AllowWindowsInkWorkspace"

   REM ESCRITORIO REMOTO (HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Terminal Server - fDenyTSConnections)
   REM Configuracion de equipo > plantillas administrativas > servicios de escritorio remoto > host de sesion de escritorio remoto > conexiones
   REM Permitir que los usuarios se conecten de forma remota mediante Servicios de Escritorio remoto
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" "fDenyTSConnections"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'WinRM','RasAuto','RasMan','RemoteRegistry','TermService','SessionEnv','RemoteAccess','UmRdpService','rdpbus' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM TARJETA INTELIGENTE
   REM Configuracion de equipo > plantillas administrativas > Tarjeta inteligente
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\ScPnP" "EnableScPnP"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'ScDeviceEnum','SCardSvr','SCPolicySvc','scfilter' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM MORE INNECESSARY SERVICES (SharedAccess)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'lltdsvc','ReFS','refsdedupsvc','Beep','QWAVE','QWAVEdrv','ShellHWDetection','TabletInputService','UserDataSvc','UserDataSvc_*','SEMgrSvc' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
REM ============================================= END SYSTEM GRAL

REM ============================================= VISUAL EFFECTS AND MORE
   REM Quitar fondo escritorio
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "WallPaper" "REG_SZ" "%SystemDrive%\Windows\Web\Wallpaper\Spotlight\img14.jpg"
   REM Delay Menu Inicio
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "MenuShowDelay" "REG_SZ" "400" 

   REM EFECTOS VISUALES DEL PANEL CONFIGURACION AVANZADA DE WINDOWS (Win10/11)
   REM VALOR EN 0: DEJA QUE WINDOWS ELIJA 1: Ajustar para mejor apariencia. 2: Ajustar para mejor rendimiento. 3: Personalizado.
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" "REG_DWORD" "0"

   REM ANIMACIONES
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop\WindowMetrics" "MinAnimate" "REG_SZ" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "UserPreferencesMask" "REG_BINARY" "9e1e078012000000"
   REM esta opcion pertenece a configuracion avanzada opciones de rendimiento
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" "REG_DWORD" "1"
   REM TRANSPARENCIAS
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "EnableTransparency" "REG_DWORD" "1"
   REM COLOR ENFASIS
   REM este valor aplica el color seleccionado por el usuario en inicio y barra de tareas
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "ColorPrevalence" "REG_DWORD" "1"
   REM este valor aplica el color seleccionado por el usuario en barras de titulos y bordes de ventanas
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\DWM" "ColorPrevalence" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\DWM" "EnableAeroPeek" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\DWM" "EnableWindowColorization" "REG_DWORD" "1"
   REM ILUMINACION DINAMICA(*)
   REM Usar la iluminacion dinamica en mis dispositivos
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Lighting" "AmbientLightingEnabled" "REG_DWORD" "1"
   REM Las aplicaciones en primer plano controlan la iluminacion (no econtre valor)

   REM WIDGETS (Se requiere al menos Windows 10)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Widgets
   REM Permitir widgets
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Dsh" "AllowNewsAndInterests"
   REM MAS WIDGETS*
   REM Deshabilitar panel de widgets (Como mínimo Windows 11 versión 22H2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Dsh" "DisableWidgetsBoard"
   REM Deshabilitar widgets en la pantalla de bloqueo (Como mínimo Windows 11 versión 22H2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Dsh" "DisableWidgetsOnLockScreen"
REM ============================================= END VISUAL EFFECTS AND MORE

REM =============================================  SEARCH AND EXPLORER
   REM WINDOWS SEARCH (Win10+)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Buscar
   REM Deshabilitar completamente la interfaz de usuario de búsqueda (Win11 SE)
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "DisableSearch" /t REG_DWORD /d "0" /f
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WSearch" "Start" "REG_DWORD" "2"

   REM https://ctfmon.vercel.app
   REM PARA IMPEDIR QUE CTFMON.EXE CARGUE DATOS EN W11 > HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Input > InputServiceEnabled / InputServiceEnabledForCCI DWORD 0
   REM "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\TextInputManagementService"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Input" "InputServiceEnabled" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Input" "InputServiceEnabledForCCI" "REG_DWORD" "1"

   REM Configura la búsqueda en la barra de tareas (0-oculto,1-solo icono,2-icono y etiqueta,3-cuadro completo) (Se requiere al menos Windows 11)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "SearchOnTaskbarMode"
   REM Ubicación del panel de vista previa (0-auto,1-derecho,2-izquierdo,3-desativado)
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "PreviewPaneLocation"
   REM Permitir que la busqueda y Cortana realicen busquedas en origenes de la nube, como OneDrive y SharePoint
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCloudSearch"
   REM Permitir el uso de Cortana
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortana"
   REM Permitir usar Cortana sobre la pantalla de bloqueo
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortanaAboveLock"
   REM Permitir la pagina de Cortana en OOBE en una cuenta de AAD
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortanaInAAD"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortanaInAADPathOOBE"
   REM Permitir elementos destacados de busqueda
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "EnableDynamicContentInWSB"
   REM Permitir el uso de la ubicacion para las busquedas y Cortana
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowSearchToUseLocation"
   REM Permitir el uso de diacriticos
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowUsingDiacritics"
   REM No permitir busquedas en la Web
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "DisableWebSearch"
   REM No buscar en Internet o mostrar resultados de Internet en Search
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "ConnectedSearchUseWeb"
   REM No buscar en Internet o mostrar resultados de Internet en Search a traves de conexiones de uso medido
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "ConnectedSearchUseWebOverMeteredConnections"

   REM CONFIGURACION > PRIVACIDAD Y SEGURIDAD > BUSCAR (SEARCH)
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "IsAADCloudSearchEnabled" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "IsDeviceSearchHistoryEnabled" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "IsMSACloudSearchEnabled" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "SafeSearchMode" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Search" "BingSearchEnabled" "REG_DWORD" "1"
   call :run_ps "Set-WindowsSearchSetting -SafeSearchSetting On -ErrorAction SilentlyContinue"

   REM INICIO RAPIDO, ELEMENTOS RECIENTES, NUBE Y RECOMENDACIONES
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ShowRecent" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ShowFrequent" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ShowCloudFilesInQuickAccess" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ShowRecommendations" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer" "ExplorerStartupTraceRecorded" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Start" "ShowRecentList" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Start" "ShowFrequentList" "REG_DWORD" "1"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowRecent" /t REG_DWORD /d "1" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowRecommendations" /t REG_DWORD /d "1" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowFrequent" /t REG_DWORD /d "1" /f
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowCloudFilesInQuickAccess" /t REG_DWORD /d "1" /f

   REM MENU INICIO Y BARRA DE TAREAS (Windows 10 versión 1803)
   REM configuracion de equipo > plantillas administrativas > Menu inicio y barra de tareas
   REM Mostrar u ocultar la lista de "Mas usados" del menu Inicio (Al menos Windows Server 2016, Windows 10 versión 2106)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "ShowOrHideMostUsedApps"
   REM No guardar historial de documentos abiertos recientemente (Al menos Windows 2000)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoRecentDocsHistory"
   REM Quitar del menu Inicio la lista de programas de uso frecuente (Windows Server 2008, Windows Server 2003, Windows 7, Windows Vista, Windows XP y Windows 10)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoStartMenuMFUprogramsList"
   REM Quitar la lista "Agregadas recientemente" del menu Inicio (Al menos Windows Server 2016, Windows 10 versión 1803)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "HideRecentlyAddedApps"
   REM Quitar del menú Inicio la lista Todos los programas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoStartMenuMorePrograms"
   REM Quitar las notificaciones y el Centro de actividades (Se requiere al menos Windows Server 2016 o Windows 10)
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "DisableNotificationCenter" /f
   REM configuracion de equipo > plantillas administrativas > Menu inicio y barra de tareas > Notificaciones
   REM Desactivar las notificaciones del sistema
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" /v "NoToastApplicationNotification" /f
   REM reg delete "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v "ToastEnabled" /f
   REM Desactivar el uso de la red para notificaciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" "NoCloudApplicationNotification"
   REM Notificaciones en la pantalla de bloqueo
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\PushNotifications" "LockScreenToastEnabled"
   REM MAS
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "LaunchTo" "REG_DWORD" "2"
   REM call :reg_del_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_Layout"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_SearchFiles"
   REM La sección Recomendaciones del menú Inicio muestra una lista de aplicaciones y archivos recomendados
   call :reg_del_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_TrackDocs"
   call :reg_del_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_TrackProgs"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_IrisRecommendations"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_AccountNotifications"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowInfoTip"

   REM Activa el modo compacto en el Explorador de archivos
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "UseCompactMode"
   REM Controla si está habilitado el Asistente para compartir en el Explorador
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "SharingWizardOn"
   REM Permitir tareas en la barra de tareas
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton"

   REM STICKYKEYS - TOOGLEKEYS - MOUSEKEYS Y MAS (Win10/11)
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\Keyboard Response" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\HighContrast" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\MouseKeys" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\SoundSentry" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\StickyKeys" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\TimeOut" "Flags" "REG_SZ" "0"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Accessibility\ToggleKeys" "Flags" "REG_SZ" "0"
   REM MEJORA DE ESCRITURA (DETALLES DE ESCRITURA)
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\input\Settings" "InsightsEnabled" "REG_DWORD" "1"
   REM HORA E IDIOMA > ESCRITURA
   REM Corregir automaticamente palabras mal escritas
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\TabletTip\1.7" "EnableAutocorrection" "REG_DWORD" "1"
   REM Resaltar palabras mal escritas
   call :reg_add_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\TabletTip\1.7" "EnableSpellchecking" "REG_DWORD" "1"

   REM MULTITAREA - ACOPLAR VENTANAS - AGITAR PARA MINIMIZAR (SHAKING) (Win10/11)
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "SnapAssist"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "EnableSnapAssistFlyout"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "EnableSnapBar"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "WindowArrangementActive" "REG_SZ" "1"
   REM SERVICES TIMEOUT TO KILL
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control" "WaitToKillServiceTimeout" "REG_SZ" "5000"

   REM GRUPOS DE TRABAJO
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "EnableTaskGroups"

   REM MAS MENU INICIO Y BARRA DE TAREAS*
   REM Permitir widgets en la barra de tareas (win10)
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarDa" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "DisallowShaking" "REG_DWORD" "0"

   REM Ocultar el botón TaskView (Como mínimo, Windows 11 Pro, Enterprise o Education con el Espacio aislado de Windows)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "HideTaskViewButton"
   REM Quitar recomendaciones de sitios web personalizados de la seccion Recomendaciones del menu Inicio (Windows 11 SE)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "HideRecommendedPersonalizedSites"
   REM Quitar seccion recomendada del menu Inicio (Windows 11 SE)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "HideRecommendedSection"
   REM BADGES
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarBadges"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarFlashing"
REM ============================================= END SEARCH AND EXPLORER

REM ============================================= TELEMETRY
   REM HISTORIAL DE ARCHIVO (Al menos Windows Server 2012, Windows 8 o Windows RT)
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\fhsvc" "Start" "REG_DWORD" "3"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\FileHistory" "Disabled"

   REM ENCONTRAR MI DISPOSITIVO (Win10+)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\FindMyDevice" "AllowFindMyDevice"

   REM ENTRADA DE TEXTO (Win10 1803+)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Entrada de texto
   REM Mejorar el reconocimiento de entrada manuscrita y escritura con teclado
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\TextInput" "AllowLinguisticDataCollection"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CPSS\Store\InkingAndTypingPersonalization" "Value" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Personalization\Settings" "AcceptedPrivacyPolicy" "REG_DWORD" "1"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\InputPersonalization" "RestrictImplicitInkCollection"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\InputPersonalization" "RestrictImplicitTextCollection"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\InputPersonalization" "RestrictImplicitInkCollection"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\InputPersonalization" "RestrictImplicitTextCollection"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\InputPersonalization\TrainedDataStore" "HarvestContacts" "REG_DWORD" "1"
   REM RECONOCIMIENTO DE VOZ EN LINEA
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\InputPersonalization" "AllowInputPersonalization"
   REM EXPERIENCIA DE ESCRITURA PRELUNCH
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\input" "IsInputAppPreloadEnabled" "REG_DWORD" "1"

   REM COMPATIBILIDAD DE APLICACIONES (Win7+)
   REM Servicio de inventario y compatibilidad de proveedores 
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\InventorySvc" "Start" "REG_DWORD" "3"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Compatibilidad de aplicaciones
   REM Desactivar la telemetria de aplicaciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppCompat" "AITEnable"
   REM Desactivar el recopilador de inventario
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppCompat" "DisableInventory"
   REM Desactivar la grabacion de acciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppCompat" "DisableUAR"
   REM Desactivar el Asistente para la compatibilidad de programas
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v "DisablePCA" /f

   REM CONTENIDO DE LA NUBE (Win10 1909+)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'CldFlt','cloudidsvc','OneSyncSvc','OneSyncSvc_*','CDPSvc','CDPUserSvc','CDPUserSvc_*','CloudBackupRestoreSvc','CloudBackupRestoreSvc_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM configuracion de equipo > plantillas administrativas > componentes de windows > Contenido de la nube
   REM Desactivar el contenido optimizado en la nube
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableCloudOptimizedContent"
   REM Desactivar el contenido de estado de cuentas de consumidor en la nube
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableConsumerAccountStateContent"
   REM No mostrar recomendaciones de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableSoftLanding"
   REM Desactivar experiencias del consumidor de Microsoft
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures"
   REM Experiencias personalizadas
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsSpotlightFeatures"
   REM call :reg_del_log "HKEY_CURRENT_USER\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsSpotlightFeatures"
   REM No usar los datos de diagnóstico para las experiencias personalizadas
   REM call :reg_del_log "HKEY_CURRENT_USER\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableTailoredExperiencesWithDiagnosticData"
   REM MAS CONTENIDO OPTIMIZADO EN NUBE (WIN11)*
   REM Desactivar introduccion
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableGetStarted"
   REM Desactivar la pantalla de anclaje de copilot
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableCopilotPinScreen"

   REM FUENTES RSS (IE 7.0)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Fuentes RSS
   REM Desactivar sincronizacion en segundo plano para fuentes y Web Slices
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Feeds" "BackgroundSyncStatus"
   REM Impedir deteccion automatica de fuentes y Web Slices
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Feed Discovery" "Enabled"
   REM Impedir acceso a lista de fuentes
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Feeds" "DisableFeedPane"

   REM INFORME DE ERRORES DE WINDOWS (Al menos Windows Vista)
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\WerSvc" "Start" "REG_DWORD" "3"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Informe de errores de Windows
   REM Deshabilitar el informe de errores de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "Disabled"
   REM Deshabilitar registro
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "LoggingDisabled"
   REM No enviar datos adicionales
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "DontSendAdditionalData"
   REM No limitar datos adicionales
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "BypassDataThrottling"
   REM Enviar automáticamente volcados de memoria para informes de errores generados por SO
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" "AutoApproveOSDumps"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Informe de errores de Windows > Configuracion avanzada de informe de errores de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting" "DoReport"
   REM Informar de errores del sistema operativo
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting" /v "IncludeKernelFaults" /f
   REM Informar de eventos de apagado no planeados
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting" /v "IncludeShutdownErrs" /f

   REM COMUNICACIONES DE INTERNET (Al menos Windows Vista)
   REM configuracion de equipo > plantillas administrativas > Sistema > Administracion de comunicaciones de internet > Configuracion de comunicaciones de internet
   REM Desactivar el Programa para la mejora de la experiencia del usuario de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\SQMClient\Windows" "CEIPEnable"
   REM Desactivar el Programa para la mejora de la experiencia del usuario de Windows Messenger
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Messenger\Client" "CEIP"
   REM Desactivar la actualización automática de certificados raíz
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\SystemCertificates\AuthRoot" "DisableRootAutoUpdate"
   REM Desactivar pruebas activas del Indicador de estado de conectividad de red de Windows (NCSI - No quita la conexion pero hace que se retarden las conexiones)
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\NetworkConnectivityStatusIndicator" "NoActiveProbe"
   REM Comprobaciones activas para estado red
   REM reg delete "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet" /v "EnableActiveProbing" /f
   REM Desactivar la actualización de archivos de contenido del Asistente para búsqueda
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\SearchCompanion" "DisableContentFileUpdates"
   REM Desactivar descargas de Internet de los asistentes para la publicación en Web y pedidos en línea
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoWebServices"
   REM Desactivar la búsqueda de controladores de dispositivo en Windows Update
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DriverSearching" "DontSearchWindowsUpdate"
   REM Desactivar el acceso a todas las características de Windows Update (Al menos sistemas operativos Windows Server 2003, Windows XP Professional Service Pack 1 o Windows 2000 Service Pack 3)
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DisableWindowsUpdateAccess" /f

   REM APP-V Y UEV
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'UevAgentService','UevAgentDriver','AppVClient','AppvVemgr','AppvVfs','AppvStrm','vmicvmsession','vmvss','vmicvss','vmbus','vmgid','VMBusHID','Vid','netvsc','HvHost','luafv','gencounter','hvcrash','hvservice','vm3dservice','vmicguestinterface','vmicheartbeat','vmickvpexchange','vmicrdv','vmicshutdown','vmictimesync','bttflt' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   bcdedit /set hypervisorlaunchtype auto >> "%log_file%"

   REM APP-V (Se requiere al menos Windows Server 2016 o Windows 10)
   REM configuracion de equipo > plantillas administrativas > Sistema > App-V
   REM Habilitar el cliente de App-V.
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\AppV\Client" "Enabled"
   REM configuracion de equipo > plantillas administrativas > Sistema > App-V > CEIP
   REM Programa para la mejora de la experiencia del usuario (CEIP)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\AppV\CEIP" "CEIPEnable"
   REM configuracion de equipo > plantillas administrativas > Sistema > App-V > Virtualizacion
   REM Habilitar virtualización dinámica
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\AppV\Client\Virtualization" "EnableDynamicVirtualization"

   REM VIRTUALIZACION DE LA EXPERIENCIA DE USUARIO DE MICROSOFT UEV (Al menos Windows Server 2008 R2 o Windows 7)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Virtualizacion de la experiencia de usuario de microsoft
   REM Configuracion de sincronizacion de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "DesktopSettings"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "EaseOfAccessSettings"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "NetworkPrinters"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "RoamingCredentialSettings"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration\WindowsSettings" "ThemeSettings"
   REM Habilitar UEV
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent" "Enabled"
   REM No sincronizar aplicaciones de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration" "DontSyncWindows8AppSettings"
   REM Sincronizar aplicaciones de Windows que no aparecen en la lista
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration" "SyncUnlistedWindows8Apps"
   REM MAS UEV*
   REM VIRTUALIZACION DE LA EXPERIENCIA DE USUARIO DE MICROSOFT (Al menos Windows Server 2008 R2 o Windows 7)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Virtualizacion de la experiencia de usuario de microsoft
   REM Usar User Experience Virtualization UE-V (Solo se aplica a Windows 10 o a versiones anteriores)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\UEV\Agent\Configuration" "SyncEnabled"

   REM PERFILES DE USUARIO (Al menos Windows Vista)
   REM configuracion de equipo > plantillas administrativas > Sistema > Perfiles de usuario
   REM Desactivar el identificador de publicidad
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" "DisabledByGroupPolicy"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CPSS\Store\AdvertisingInfo" "Value" "REG_DWORD" "1"

   REM MAPAS (Se requiere al menos Windows 10)
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\MapsBroker" "Start" "REG_DWORD" "2"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Mapas
   REM Desactivar el trafico de red no solicitado en la pagina de configuracion de Mapas sin conexion.
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Maps" "AllowUntriggeredNetworkTrafficOnSettingsPage"
   REM Desactivar la descarga automatica y la actualizacion de datos de mapa
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Maps" "AutoDownloadAndUpdateMapData"

   REM RECOPILACION DE DATOS Y VERSIONES PRELIMINARES (Al menos Windows Server 2016, Windows 10 versión 1809)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'DiagTrack','WdiSystemHost','WdiServiceHost','wuqisvc','whesvc','diagnosticshub.standardcollector.service' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 2 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 2 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM configuracion de equipo > plantillas administrativas > componentes de windows > Recopilacion de datos y versiones preliminares
   REM Permitir datos de diagnostico
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" "AllowTelemetry"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" "MaxTelemetryAllowed"
   REM Permitir canalizacion de datos comerciales
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowCommercialDataPipeline"
   REM Permitir el procesamiento de Analisis de escritorio
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowDesktopAnalyticsProcessing"
   REM Permitir que el nombre del dispositivo se envie junto a los datos de diagnostico de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowDeviceNameInTelemetry"
   REM Permitir el procesamiento de comprobacion de actualizaciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowUpdateComplianceProcessing"
   REM Permitir procesamiento de nube de WUfB
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowWUfBCloudProcessing"
   REM Desactivar el visor de datos de diagnóstico
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "DisableDiagnosticDataViewer"
   REM Deshabilitar descargas de OneSettings
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "DisableOneSettingsDownloads"
   REM Habilitar auditoria de OneSettings
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "EnableOneSettingsAuditing"
   REM Limitar recopilacion de registros de diagnostico
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "LimitDiagnosticLogCollection"
   REM Limitar recopilacion de volcados
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "LimitDumpCollection"
   REM Limitar los datos de diagnostico opcionales para el analisis de escritorio
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "LimitEnhancedDiagnosticDataWindowsAnalytics"
   REM Configurar la recopilación de datos de exploración para Análisis de escritorio
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" "MicrosoftEdgeDataOptIn"
   REM No volver a mostrar notificaciones de comentarios
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "DoNotShowFeedbackNotifications"
   REM mas telemetry
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy" "TailoredExperiencesWithDiagnosticDataEnabled"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CPSS\Store\TailoredExperiencesWithDiagnosticDataEnabled" "Value" "REG_DWORD" "1"

   REM SINCRONIZAR LA CONFIGURACION (Al menos Windows Server 2012, Windows 8 o Windows RT)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Sincronizar la configuracion
   REM No sincronizar
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\SettingSync" "DisableSettingSync"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\SettingSync" "DisableSettingSyncUserOverride"

   REM DIRECTIVAS DEL SISTEMA OPERATIVO (Se requiere al menos Windows Server 2016 o Windows 10)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'cbdhsvc','cbdhsvc_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM configuracion de equipo > plantillas administrativas > Sistema > Directivas del sistema operativo
   REM Habilita la fuente de actividades
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableActivityFeed"
   REM Permitir el historial del Portapapeles
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "AllowClipboardHistory"
   REM Permitir la carga de actividades del usuario
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "UploadUserActivities"
   REM Permitir la publicación de las actividades del usuario
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "PublishUserActivities"
   REM Permitir la sincronización del Portapapeles entre dispositivos
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "AllowCrossDeviceClipboard"

   REM DIRECTIVAS DE GRUPO (Al menos Windows 2000)
   REM configuracion de equipo > plantillas administrativas > Sistema > Directivas de grupo
   REM Continuar experiencias en este dispositivo
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableCdp"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\CrossDeviceResume\Configuration" "IsResumeAllowed" "REG_DWORD" "1"
   REM Vinculación de teléfono y PC en este dispositivo
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableMmx"
   REM configuracion de equipo > plantillas administrativas > Sistema > Directivas de grupo > Registro y seguimiento (Al menos sistemas operativos Windows Server 2003 o Windows XP Professional con SP2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{F9C77450-3A41-477E-9310-9ACD617BD9E3}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{F9C77450-3A41-477E-9310-9ACD617BD9E3}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{0E28E245-9368-4853-AD84-6DA3BA35BB75}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{0E28E245-9368-4853-AD84-6DA3BA35BB75}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{17D89FEC-5C44-4972-B12D-241CAEF74509}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{17D89FEC-5C44-4972-B12D-241CAEF74509}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{1A6364EB-776B-4120-ADE1-B63A406A76B5}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{1A6364EB-776B-4120-ADE1-B63A406A76B5}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{3A0DBA37-F8B2-4356-83DE-3E90BD5C261F}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{3A0DBA37-F8B2-4356-83DE-3E90BD5C261F}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{5794DAFD-BE60-433f-88A2-1A31939AC01F}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{5794DAFD-BE60-433f-88A2-1A31939AC01F}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{6232C319-91AC-4931-9385-E70C2B099F0E}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{6232C319-91AC-4931-9385-E70C2B099F0E}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{6A4C88C6-C502-4f74-8F60-2CB23EDC24E2}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{6A4C88C6-C502-4f74-8F60-2CB23EDC24E2}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{7150F9BF-48AD-4da4-A49C-29EF4A8369BA}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{7150F9BF-48AD-4da4-A49C-29EF4A8369BA}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{728EE579-943C-4519-9EF7-AB56765798ED}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{728EE579-943C-4519-9EF7-AB56765798ED}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{74EE6C03-5363-4554-B161-627540339CAB}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{74EE6C03-5363-4554-B161-627540339CAB}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{91FBB303-0CD5-4055-BF42-E512A681B325}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{91FBB303-0CD5-4055-BF42-E512A681B325}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{A3F3E39B-5D83-4940-B954-28315B82F0A8}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{A3F3E39B-5D83-4940-B954-28315B82F0A8}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{AADCED64-746C-4633-A97C-D61349046527}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{AADCED64-746C-4633-A97C-D61349046527}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{B087BE9D-ED37-454f-AF9C-04291E351182}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{B087BE9D-ED37-454f-AF9C-04291E351182}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{BC75B1ED-5833-4858-9BB8-CBF0B166DF9D}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{BC75B1ED-5833-4858-9BB8-CBF0B166DF9D}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{C418DD9D-0D14-4efb-8FBF-CFE535C8FAC7}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{C418DD9D-0D14-4efb-8FBF-CFE535C8FAC7}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E47248BA-94CC-49c4-BBB5-9EB7F05183D0}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E47248BA-94CC-49c4-BBB5-9EB7F05183D0}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E4F48E54-F38D-4884-BFB9-D4D2E5729C18}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E4F48E54-F38D-4884-BFB9-D4D2E5729C18}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E5094040-C46C-4115-B030-04FB2E545B00}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E5094040-C46C-4115-B030-04FB2E545B00}" "TraceLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E62688F0-25FD-4c90-BFF5-F508B9D2E31F}" "LogLevel"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Group Policy\{E62688F0-25FD-4c90-BFF5-F508B9D2E31F}" "TraceLevel"

   REM UBICACION Y SENSORES (Al menos Windows Server 2008 R2 o Windows 7)
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'lfsvc','SensrSvc','SensorService','SensorDataService' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   REM configuracion de equipo > plantillas administrativas > componentes de windows > Ubicacion y sensores
   REM Desactivar scripting de ubicacion
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" "DisableLocationScripting"
   REM Desactivar sensores
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" "DisableSensors"
   REM Desactivar ubicacion
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" "DisableLocation"
   REM Desactivar el Servicio de localizacion de Windows (Solo compatible con Windows Server 2012, Windows 8, Windows RT, Windows Server 2012 R2, Windows 8.1 o Windows RT 8.1)
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" /v "DisableWindowsLocationProvider" /f

   REM INTERNET EXPLORER (Win10/11)
   REM Activar Sitios sugeridos
   REM reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Suggested Sites" /v "Enabled" /f
   REM Desactivar geoubicación del explorador
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\Geolocation" "PolicyDisableGeolocation"
   REM Impedir la administración de SmartScreen de Microsoft Defender
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Internet Explorer\PhishingFilter" "EnabledV9"

   REM BLOQUEO DE CONTROLES ACTIVEX (Win10/11)
   REM El bloqueo de controles ActiveX descarga periódicamente una nueva lista de controles ActiveX no actualizados que deberían bloquearse.
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Internet Explorer\VersionManager" "DownloadVersionList"
   call :reg_add_log "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Services\AxInstSV" "Start" "REG_DWORD" "3"

   REM SINCRONIZACION DE CORREO (Win10/11)
   REM Para desactivar la aplicación Correo de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Mail" "ManualLaunchAllowed"

   REM CONFIG GENERAL (Win10/11)
   REM Dejar que los sitios web ofrezcan contenido relevante a nivel local mediante el acceso a mi lista de idiomas
   call :reg_del_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "HttpAcceptLanguageOptOut"
   REM MAS (TECLADO VIRTUAL)
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "ShowAutoCorrection" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "ShowCasing" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "ShowShiftLock" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\International\User Profile" "ShowTextPrediction" "REG_DWORD" "1"
REM ============================================= END TELEMETRY

REM ============================================= COMPLETE SMART SCREEN
   REM EDGE
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Microsoft Edge
   REM reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Edge" /v "PreventOverride" /t REG_DWORD /d "1" /f
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Edge" "SmartScreenEnabled"
   REM Permitir que Microsoft Edge se inicie previamente al iniciar Windows, cuando el sistema está inactivo y cada vez que se cierra Microsoft Edge
   REM Permitir que Microsoft Edge inicie y cargue las páginas Inicio y Nueva pestaña en el inicio de Windows y cada vez que se cierre Microsoft Edge
   REM Permitir telemetría extendida para la pestaña Libros
   REM Impedir que Microsoft Edge recopile información de iconos dinámicos al anclar un sitio a Inicio

   REM SMART SCREEN DE WINDOWS DEFENDER (Al menos Windows Server 2016, Windows 10 versión 1809) 
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Smart screen windows defender
   REM Configurar App Install Control
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\SmartScreen" "ConfigureAppInstallControlEnabled"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\SmartScreen" "ConfigureAppInstallControl"
   REM Configurar SmartScreen de Windows Defender (GPO)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" "EnableSmartScreen"
   REM Configurar SmartScreen de Windows Defender (REG) este valor es ignorado si esta por GPO
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" "SmartScreenEnabled"
   REM Configurar SmartScreen de Windows Defender Edge
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Edge" "SmartScreenEnabled"
   REM Servicio habilitado
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WTDS\Components" "ServiceEnabled"
   REM Recopilacion automatica de datos
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WTDS\Components" "CaptureThreatWindow"
   REM PREVENIR ACTIVACION POR Smart App Control
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\CI\Policy" "VerifiedAndReputablePolicyState"
   REM Para desactivar el Active SmartScreen de Microsoft Defender para verificar el contenido web (URL) que usan las aplicaciones de Microsoft Store
   call :reg_del_log "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" "EnableWebContentEvaluation"

   REM EXPLORADOR DE ARCHIVOS (Win8+)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Explorador de archivos
   REM MAS EXPLORADOR DE ARCHIVOS (WIN11)*
   REM Mostrar archivos en función de la cuenta y la actividad del proveedor en la nube (Como mínimo Windows 11 versión 22H2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableGraphRecentItems"
   REM Deshabilitar Explorador de archivos característica para iniciar previamente una ventana en segundo plano (Como mínimo Windows 11 versión 22H2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableFileExplorerPrelaunch"
   REM Desactivar la integración de origen de configuración avanzada en Explorador de archivos
   REM call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableAdvancedSettingsSourceIntegration"
REM ============================================= END SMART SCREEN

   REM RECALL (Como mínimo, Windows 11 Pro, Enterprise o Education con el Espacio aislado de Windows)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WSAIFabricSvc" "Start" "REG_DWORD" "3"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "AllowRecallEnablement"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "AllowRecallExport"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "DisableAIDataAnalysis"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "DisableSettingsAgent"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "DisableClickToDo"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "RemoveMicrosoftCopilotApp"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "ConfigureAgentConnectors"

   REM BLOCK CONEXION CORTANA
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules" "{8C54B83B-8349-4C9C-9E92-0123AC54857D}"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\WindowsFirewall\FirewallRules" "{0DE40C8E-C126-4A27-9371-A27DAB1039F7}"

   REM MENU CLASICO DE W10 PARA W11
   call :reg_del_log "HKEY_CURRENT_USER\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}"
   REM FINALIZAR TAREA CON BOTON DERECHO
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" "TaskbarEndTask"

   REM OOBE (Se requiere al menos Windows 11)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OOBE" "AllowOOBEUpdates"

   REM PAINT (Como mínimo Windows 11 versión 22H2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint" "DisableCocreator"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint" "DisableGenerativeFill"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint" "DisableImageCreator"

   REM OPTIMIZACION DE ENTREGA (Se requiere al menos Windows Server 2016 o Windows 10)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Optimizacion de entrega
   REM Modo de descarga
   REM 0 = solo HTTP, sin emparejamiento, 1 = HTTP combinado con emparejamiento detrás de la misma NAT, 2 = HTTP combinado con emparejamiento en un grupo privado
   REM 3 = HTTP combinado con emparejamiento de Internet, 99 = solo HTTP, sin emparejamiento, sin uso del servicio en la nube DO, 100 = Modo de omisión, en desuso en Windows 11
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode"

   start "" explorer.exe >nul 2>&1
   echo %alert_log%Ajustes completados.
   echo %alert_success%Todos los ajustes se han restablecido. Puede revisar logs.
   echo === END RESET REGKEYS === >> "%log_file%"
   pause
goto menu_system
REM ============================================= END RESET REGKEYS

:opcion_2
set "wd_set="
echo %alert_warning%Desactivar Windows Defender hara que pierda seguridad, siga con precaucion.
choice /c 12O /n /m "%alert_question% 1:Activar AV / 2:Limitar/deshabilitar AV / O:Omitir"
if errorlevel 3 ( set "wd_set=omit" & goto winupdate_module )
if errorlevel 2 ( set "wd_set=dct" & goto winupdate_module )
if errorlevel 1 ( set "wd_set=act" & goto winupdate_module )

:winupdate_module
set "wu_set="
echo %alert_info%Windows Update mantiene el sistema actualizado, pero puede limitarse/deshabilitarse.
choice /c 123O /n /m "%alert_question% 1:Activar WU / 2:Pausar WU / 3:Deshabilitar WU / O:Omitir"
if errorlevel 4 ( set "wu_set=omit" & goto bitlocker_module )
if errorlevel 3 ( set "wu_set=dct" & goto bitlocker_module )
if errorlevel 2 ( set "wu_set=pse" & goto bitlocker_module )
if errorlevel 1 ( set "wu_set=act" & goto bitlocker_module )

:bitlocker_module
set "bit_set="
echo %alert_info%BitLocker es la funcion de seguridad de Windows que protege el sistema operativo encriptandolo.
choice /c 12O /n /m "%alert_question% 1:Activar BitLocker / 2:Desactivar BitLocker / O:Omitir"
if errorlevel 3 ( set "bit_set=omit" & goto darkmode_module )
if errorlevel 2 ( set "bit_set=dct" & goto darkmode_module )
if errorlevel 1 ( set "bit_set=act" & goto darkmode_module )

:darkmode_module
set "dk_set="
echo %alert_info%Estilo visual del sistema operativo.
choice /c 12O /n /m "%alert_question% 1:Dark mode / 2:Light mode / O:Omitir"
if errorlevel 3 ( set "dk_set=omit" & goto taskscheduler_module )
if errorlevel 2 ( set "dk_set=rst" & goto taskscheduler_module )
if errorlevel 1 ( set "dk_set=act" & goto taskscheduler_module )

:taskscheduler_module
set "ts_set="
echo %alert_warning%Desactivar el programador puede dar algunos inconvenientes ya que no se ejecutaran tareas programadas.
choice /c 12O /n /m "%alert_question% 1:Activar Task Scheduler / 2:Desactivar Task Scheduler / O:Omitir"
if errorlevel 3 ( set "ts_set=omit" & goto capabilities_module )
if errorlevel 2 ( set "ts_set=dct" & goto capabilities_module )
if errorlevel 1 ( set "ts_set=act" & goto capabilities_module )

:capabilities_module
set "cap_set="
echo %alert_info%Agregar/remover caracteristicas innecesarias de Win por ej: impresion, recall, wallpapers, openssh, hello, etc.
choice /c 12O /n /m "%alert_question% 1:Agregar / 2:Remover / O:Omitir"
if errorlevel 3 ( set "cap_set=omit" & goto bluetooth_module )
if errorlevel 2 ( set "cap_set=dct" & goto bluetooth_module )
if errorlevel 1 ( set "cap_set=act" & goto bluetooth_module )

:bluetooth_module
set "bt_set="
echo %alert_info%Puede optar por desactivar la infraestructura bluetooth si no posee dispositivos que usen esta tecnologia.
choice /c 12O /n /m "%alert_question% 1:Activar BT / 2:Desactivar BT / O:Omitir"
if errorlevel 3 ( set "bt_set=omit" & goto notifications_module )
if errorlevel 2 ( set "bt_set=dct" & goto notifications_module )
if errorlevel 1 ( set "bt_set=act" & goto notifications_module )

:notifications_module
set "noti_set="
echo %alert_info%Puede desactivar el centro y las notificaciones del sistema si desea.
choice /c 12O /n /m "%alert_question% 1:Activar Notificaciones / 2:Desactivar Notificaciones / O:Omitir"
if errorlevel 3 ( set "noti_set=omit" & goto apply_tweaks_misce )
if errorlevel 2 ( set "noti_set=dct" & goto apply_tweaks_misce )
if errorlevel 1 ( set "noti_set=act" & goto apply_tweaks_misce )

REM =============================================
REM APPLY TWEAKS MISCE
REM =============================================
:apply_tweaks_misce
echo === START MISCE REGKEYS === >> "%log_file%"
echo %alert_log%Aplicando ajustes adicionales ..
taskkill /F /IM explorer.exe >nul 2>&1

REM WIN DEFENDER ACTIONS
if /i "%wd_set%"=="dct" (
   echo === LIMIT WINDOWS DEFENDER === >> "%log_file%"
   echo %alert_log%Limitando windows defender..
   REM UAC
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" "EnableLUA" "REG_DWORD" "0"
   bcdedit /set disableelamdrivers yes >> "%log_file%"
   bcdedit /set nx AlwaysOff >> "%log_file%"
   bcdedit /set isolatedcontext No >> "%log_file%"
   REM MICROSOFT WINDOWS DEFENDER (WinVista+)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender
   REM Desactivar Antivirus de Microsoft Defender
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" "DisableAntiSpyware" "REG_DWORD" "1"
   REM Permitir que el servicio antimalware se inicie con prioridad normal
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" "AllowFastServiceStartup" "REG_DWORD" "0"
   REM Desactivar correccion de rutina
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" "DisableRoutinelyTakingAction" "REG_DWORD" "1"
   REM Permitir que el servicio antimalware permanezca siempre en ejecucion
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" "ServiceKeepAlive" "REG_DWORD" "0"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Actualizaciones de inteligencia de seguridad
   REM Permite que antivirus de Microsoft defender se actualice y se comunique a traves de una conexion de uso medido.
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "MeteredConnectionUpdates" "REG_DWORD" "0"
   REM Activar examen tras una actualizacion de inteligencia de seguridad
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "DisableScanOnUpdate" "REG_DWORD" "1"
   REM Iniciar actualizacion de inteligencia de seguridad al inicio
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "DisableUpdateOnStartupWithoutEngine" "REG_DWORD" "1"
   REM Permitir actualizaciones de inteligencia de seguridad de Microsoft Update
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "ForceUpdateFromMU" "REG_DWORD" "0"
   REM Permitir actualizaciones de inteligencia de seguridad en tiempo real en funcion de los informes enviados a Microsoft MAPS
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "RealtimeSignatureDelivery" "REG_DWORD" "0"
   REM Buscar la inteligencia de seguridad antivirus y antispyware mas reciente al inicio
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "UpdateOnStartUp" "REG_DWORD" "0"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Deteccion
   REM Buscar la inteligencia de seguridad mas reciente de virus y spyware antes de ejecutar un examen programado
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "CheckForSignaturesBeforeRunningScan" "REG_DWORD" "0"
   REM Especificar el porcentaje maximo de uso de CPU durante un examen
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "AvgCPULoadFactor" "REG_DWORD" "10"
   REM Examinar archivos de almacenamiento
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableArchiveScanning" "REG_DWORD" "1"
   REM Activar analisis completo de puesta al dia
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableCatchupFullScan" "REG_DWORD" "1"
   REM Activar analisis rapido de puesta al dia
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableCatchupQuickScan" "REG_DWORD" "1"
   REM Activar examen de correo electronico
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableEmailScanning" "REG_DWORD" "1"
   REM Activar heuristica
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableHeuristics" "REG_DWORD" "1"
   REM Examinar ejecutables empaquetados
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisablePackedExeScanning" "REG_DWORD" "1"
   REM Examinar unidades extraibles
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableRemovableDriveScanning" "REG_DWORD" "1"
   REM Activar examen de puntos de reanalisis
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableReparsePointScanning" "REG_DWORD" "1"
   REM Crear un punto de restauracion del sistema
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableRestorePoint" "REG_DWORD" "1"
   REM Ejecutar examen completo en unidades de red asignadas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableScanningMappedNetworkDrivesForFullScan" "REG_DWORD" "1"
   REM Configurar examen de archivos de red
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableScanningNetworkFiles" "REG_DWORD" "1"
   REM Configurar prioridad baja de CPU para examenes programados
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "LowCpuPriority" "REG_DWORD" "1"
   REM Tipo de limitacion de CPU
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "ThrottleForScheduledScanOnly" "REG_DWORD" "0"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Informes
   REM Desactivar notificaciones mejoradas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" "DisableEnhancedNotifications" "REG_DWORD" "1"
   REM Configurar eventos Watson
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" "DisableGenericRePorts" "REG_DWORD" "1"
   REM Suprimir todas las notificaciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\UX Configuration" "Notification_Suppress" "REG_DWORD" "1"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Seguridad de windows > Notificaciones
   REM Ocultar todas las notificaciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Notifications" "DisableNotifications" "REG_DWORD" "1"
   REM Ocultar notificaciones no criticas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Notifications" "DisableEnhancedNotifications" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Reporting" "DisableEnhancedNotifications" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Reporting" "DisableGenericRePorts" "REG_DWORD" "1"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > MAPS
   REM Unase a Microsoft MAPS
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" "SpynetReporting" "REG_DWORD" "0"
   REM Enviar muestras de archivos cuando se requieran mas analisis
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" "SubmitSamplesConsent" "REG_DWORD" "2"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > MpEngine
   REM Deshabilitar el lanzamiento gradual de las actualizaciones de Microsoft Defender
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\MpEngine" "DisableGradualRelease" "REG_DWORD" "1"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Proteccion en tiempo real
   REM Desactivar proteccion en tiempo real
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableRealtimeMonitoring" "REG_DWORD" "1"
   REM Activar supervision de comportamiento
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableBehaviorMonitoring" "REG_DWORD" "1"
   REM Examinar todos los archivos y datos adjuntos descargados
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableIOAVProtection" "REG_DWORD" "1"
   REM Supervisar la actividad de archivos y programas en el equipo
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableOnAccessProtection" "REG_DWORD" "1"
   REM Activar el examen de procesos cuando la proteccion en tiempo real este habilitada
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableScanOnRealtimeEnable" "REG_DWORD" "1"
   REM Activar el examen de scripts
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableScriptScanning" "REG_DWORD" "1"
   REM Configurar las actualizaciones de inteligencia de seguridad y proteccion en tiempo real durante OOBE
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "OobeEnableRtpAndSigUpdate" "REG_DWORD" "0"
   REM Configurar el estado del modo de rendimiento
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableAsyncScanOnOpen" "REG_DWORD" "0"
   REM Configurar supervision de la actividad de archivos y programas entrantes y salientes (0,1,2)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "RealtimeScanDirection" "REG_DWORD" "1"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Sistema de inspeccion de red
   REM Activar la inspeccion asincronica para mejorar el rendimiento
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\NIS" "AllowSwitchToAsyncInspection" "REG_DWORD" "0"
   REM Proteccion contra alteraciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows Defender\Features" "TamperProtection" "REG_DWORD" "4"
   REM Acceso controlado a carpetas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows Defender\Features" "EnableCACS" "REG_DWORD" "0"
   REM Puedes detener la descarga de Actualizaciones de definiciones
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "FallbackOrder" "REG_SZ" "FileShares"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "DefinitionUpdateFileSharesSources"
   REM Puedes desactivar los datos de diagnóstico de la herramienta de informes de software malintencionado (MSRT)
   call :reg_add_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\MRT" "DontReportInfectionInformation" "REG_DWORD" "1"
   REM Protección de Autoridad de Seguridad Local (LSA)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Lsa" "RunAsPPL" "REG_DWORD" "0"
   REM Lista de bloqueo de controladores vulnerables de Microsoft
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\CI\Config" "VulnerableDriverBlocklistEnable" "REG_DWORD" "0"
   REM Ocultar Systray de seguridad de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Systray" "HideSystray" "REG_DWORD" "1"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" "SecurityHealth"

   REM SERVICIOS RELACIONADOS
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'WinDefend','WdNisSvc','WdNisDrv','SecurityHealthService','WaaSMedicSvc','MDCoreSvc','webthreatdefusersvc','webthreatdefusersvc_*','webthreatdefsvc','wscsvc','hpatchmon','SgrmAgent','SgrmBroker','MsSecCore','PlutonQCService','PlutonHeci','PlutonHsp2','IsoSessionCore','IsolationSession' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM firewall (WARNING)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\mpssvc" "Start" "REG_DWORD" "4"
   REM Controlador de arranque de Antivirus de Microsoft Defender (WARNING)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WdBoot" "Start" "REG_DWORD" "4"
   REM Controlador de minifiltro de Antivirus de Microsoft Defender (WARNING)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WdFilter" "Start" "REG_DWORD" "4"  

   REM TAREAS PROGRAMADAS DE WD
   call :run_ps "Get-ScheduledTask | Where-Object { $_.TaskPath -match '^\\Microsoft\\Windows\\(Windows Defender)\\$' } | Disable-ScheduledTask -ErrorAction SilentlyContinue"

   echo %alert_success%Windows defender configurado.
   echo === END LIMIT WINDOWS DEFENDER === >> "%log_file%"

) else if /i "%wd_set%"=="act" (
   echo === RESET WINDOWS DEFENDER === >> "%log_file%"
   echo %alert_log%Restableciendo windows defender..
   REM UAC
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" "EnableLUA" "REG_DWORD" "1"
   bcdedit /deletevalue disableelamdrivers >> "%log_file%"
   bcdedit /set nx OptIn >> "%log_file%"
   bcdedit /set isolatedcontext Yes >> "%log_file%"
   REM MICROSOFT WINDOWS DEFENDER (WinVista+)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender
   REM Desactivar Antivirus de Microsoft Defender
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" "DisableAntiSpyware"
   REM Permitir que el servicio antimalware se inicie con prioridad normal
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" "AllowFastServiceStartup"
   REM Desactivar correccion de rutina
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" "DisableRoutinelyTakingAction"
   REM Permitir que el servicio antimalware permanezca siempre en ejecucion
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" "ServiceKeepAlive"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Actualizaciones de inteligencia de seguridad
   REM Permite que antivirus de Microsoft defender se actualice y se comunique a traves de una conexion de uso medido.
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "MeteredConnectionUpdates"
   REM Activar examen tras una actualizacion de inteligencia de seguridad
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "DisableScanOnUpdate"
   REM Iniciar actualizacion de inteligencia de seguridad al inicio
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "DisableUpdateOnStartupWithoutEngine"
   REM Permitir actualizaciones de inteligencia de seguridad de Microsoft Update
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "ForceUpdateFromMU"
   REM Permitir actualizaciones de inteligencia de seguridad en tiempo real en funcion de los informes enviados a Microsoft MAPS
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "RealtimeSignatureDelivery"
   REM Buscar la inteligencia de seguridad antivirus y antispyware mas reciente al inicio
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "UpdateOnStartUp"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Deteccion
   REM Buscar la inteligencia de seguridad mas reciente de virus y spyware antes de ejecutar un examen programado
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "CheckForSignaturesBeforeRunningScan"
   REM Especificar el porcentaje maximo de uso de CPU durante un examen
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "AvgCPULoadFactor"
   REM Examinar archivos de almacenamiento
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableArchiveScanning"
   REM Activar analisis completo de puesta al dia
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableCatchupFullScan"
   REM Activar analisis rapido de puesta al dia
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableCatchupQuickScan"
   REM Activar examen de correo electronico
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableEmailScanning"
   REM Activar heuristica
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableHeuristics"
   REM Examinar ejecutables empaquetados
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisablePackedExeScanning"
   REM Examinar unidades extraibles
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableRemovableDriveScanning"
   REM Activar examen de puntos de reanalisis
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableReparsePointScanning"
   REM Crear un punto de restauracion del sistema
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableRestorePoint"
   REM Ejecutar examen completo en unidades de red asignadas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableScanningMappedNetworkDrivesForFullScan"
   REM Configurar examen de archivos de red
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "DisableScanningNetworkFiles"
   REM Configurar prioridad baja de CPU para examenes programados
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "LowCpuPriority"
   REM Tipo de limitacion de CPU
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Scan" "ThrottleForScheduledScanOnly"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Informes
   REM Desactivar notificaciones mejoradas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" "DisableEnhancedNotifications"
   REM Configurar eventos Watson
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" "DisableGenericRePorts"
   REM Suprimir todas las notificaciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\UX Configuration" "Notification_Suppress"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Seguridad de windows > Notificaciones
   REM Ocultar todas las notificaciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Notifications" "DisableNotifications"
   REM Ocultar notificaciones no criticas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Notifications" "DisableEnhancedNotifications"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Reporting" "DisableEnhancedNotifications"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Reporting" "DisableGenericRePorts"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > MAPS
   REM Unase a Microsoft MAPS
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" "SpynetReporting"
   REM Enviar muestras de archivos cuando se requieran mas analisis
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" "SubmitSamplesConsent"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > MpEngine
   REM Deshabilitar el lanzamiento gradual de las actualizaciones de Microsoft Defender
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\MpEngine" "DisableGradualRelease"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Proteccion en tiempo real
   REM Desactivar proteccion en tiempo real
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableRealtimeMonitoring"
   REM Activar supervision de comportamiento
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableBehaviorMonitoring"
   REM Examinar todos los archivos y datos adjuntos descargados
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableIOAVProtection"
   REM Supervisar la actividad de archivos y programas en el equipo
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableOnAccessProtection"
   REM Activar el examen de procesos cuando la proteccion en tiempo real este habilitada
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableScanOnRealtimeEnable"
   REM Activar el examen de scripts
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableScriptScanning"
   REM Configurar las actualizaciones de inteligencia de seguridad y proteccion en tiempo real durante OOBE
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "OobeEnableRtpAndSigUpdate"
   REM Configurar el estado del modo de rendimiento
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "DisableAsyncScanOnOpen"
   REM Configurar supervision de la actividad de archivos y programas entrantes y salientes (0,1,2)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" "RealtimeScanDirection"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > antivirus microsoft defender > Sistema de inspeccion de red
   REM Activar la inspeccion asincronica para mejorar el rendimiento
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\NIS" "AllowSwitchToAsyncInspection"
   REM Proteccion contra alteraciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows Defender\Features" "TamperProtection"
   REM Acceso controlado a carpetas
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows Defender\Features" "EnableCACS"
   REM Puedes detener la descarga de Actualizaciones de definiciones
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Signature Updates" "FallbackOrder"
   REM Puedes desactivar los datos de diagnóstico de la herramienta de informes de software malintencionado (MSRT)
   call :reg_del_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\MRT" "DontReportInfectionInformation"
   REM Protección de Autoridad de Seguridad Local (LSA)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Lsa" "RunAsPPL" "REG_DWORD" "2"
   REM Lista de bloqueo de controladores vulnerables de Microsoft
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\CI\Config" "VulnerableDriverBlocklistEnable" "REG_DWORD" "1"
   REM Ocultar Systray de seguridad de Windows
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Systray" "HideSystray"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" "SecurityHealth" "REG_EXPAND_SZ" "%windir%\System32\SecurityHealthSystray.exe"

   REM SERVICIOS RELACIONADOS
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'WinDefend','WdNisSvc','WdNisDrv','SecurityHealthService','WaaSMedicSvc','MDCoreSvc','webthreatdefusersvc','webthreatdefusersvc_*','webthreatdefsvc','wscsvc','hpatchmon','SgrmAgent','SgrmBroker','MsSecCore','PlutonQCService','PlutonHeci','PlutonHsp2','IsoSessionCore','IsolationSession' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM firewall (WARNING)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\mpssvc" "Start" "REG_DWORD" "2"
   REM Controlador de arranque de Antivirus de Microsoft Defender (WARNING)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WdBoot" "Start" "REG_DWORD" "0"
   REM Controlador de minifiltro de Antivirus de Microsoft Defender (WARNING)
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WdFilter" "Start" "REG_DWORD" "0"

   echo %alert_success%Windows defender configurado.
   echo === END RESET WINDOWS DEFENDER === >> "%log_file%"

) else if /i "%wd_set%"=="omit" (
   echo %alert_log%Windows defender omitido.
   echo === WINDOWS DEFENDER OMITTED === >> "%log_file%"
)

REM DARK MODE ACTIONS
if /i "%dk_set%"=="act" (
   echo === ACTIVE DARK MODE === >> "%log_file%"
   echo %alert_log%Activando modo oscuro..

   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" "REG_DWORD" "0"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" "REG_DWORD" "0"

   echo %alert_success%Modo oscuro configurado.
   echo === END ACTIVE DARK MODE === >> "%log_file%"

) else if /i "%dk_set%"=="rst" (
   echo === LIGHT MODE === >> "%log_file%"
   echo %alert_log%Activando modo light..

   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" "REG_DWORD" "1"

   echo %alert_success%Modo light configurado.
   echo === END LIGHT MODE === >> "%log_file%"

) else if /i "%dk_set%"=="omit" (
   echo %alert_log%Estilo visual omitido.
   echo === SYSTEM VISUAL OMITTED === >> "%log_file%"
)

REM WIN UPDATE ACTIONS
if /i "%wu_set%"=="act" (
   echo === ACTIVE WINUPDATE === >> "%log_file%"
   echo %alert_log%Activando Windows Update..

   call :reg_del_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "DoNotConnectToWindowsUpdateInternetLocations"
   call :reg_del_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "DisableWindowsUpdateAccess"
   call :reg_del_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "WUServer"
   call :reg_del_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "WUStatusServer"
   call :reg_del_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "UpdateServiceUrlAlternate"
   call :reg_del_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate\AU" "UseWUServer"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" "NoAutoUpdate"
   call :reg_del_log "HKEY_LOCAL_MACHINE\Software\Microsoft\Windows\CurrentVersion\WindowsStore\WindowsUpdate" "AutoDownload"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "AllowAutoWindowsUpdateDownloadOverMeteredNetwork"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "ManagePreviewBuildsPolicyValue"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\PreviewBuilds" "AllowBuildPreview"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "SetAllowOptionalContent"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "ExcludeWUDriversInQualityUpdate"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DriverSearching" "DriverUpdateWizardWuSearchEnabled"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching" "SearchOrderConfig" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata" "PreventDeviceMetadataFromNetwork" "REG_DWORD" "0"
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'wuauserv','wuappupsvc','UsoSvc','wisvc','RetailDemo','BITS' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"

   echo %alert_success%Windows Update configurado.
   echo === END ACTIVE WINUPDATE === >> "%log_file%"
) else if /i "%wu_set%"=="dct" (
   echo === DESACTIVATE WINUPDATE === >> "%log_file%"
   echo %alert_log%Desactivando Windows Update..

   REM Puedes desactivar Windows Update al establecer las siguientes entradas del Registro (Microsoft site)
   call :reg_add_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "DoNotConnectToWindowsUpdateInternetLocations" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "DisableWindowsUpdateAccess" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "WUServer" "REG_SZ" " "
   call :reg_add_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "WUStatusServer" "REG_SZ" " "
   call :reg_add_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate" "UpdateServiceUrlAlternate" "REG_SZ" " "
   call :reg_add_log "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\WindowsUpdate\AU" "UseWUServer" "REG_DWORD" "1"
   REM SVCS
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'wuauserv','wuappupsvc','UsoSvc','wisvc','RetailDemo','BITS' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM TAREAS PROGRAMADAS
   call :run_ps "Get-ScheduledTask | Where-Object { $_.TaskPath -match '^\\Microsoft\\Windows\\(WindowsUpdate|UpdateOrchestrator|WaaSMedic)\\$' } | Disable-ScheduledTask -ErrorAction SilentlyContinue"

   echo %alert_success%Windows Update configurado.
   echo === END DESACTIVATE WINUPDATE === >> "%log_file%"
) else if /i "%wu_set%"=="pse" (
   echo === PAUSE WINUPDATE === >> "%log_file%"
   echo %alert_log%Pausando Windows Update..

   REM WINDOWS UPDATE (LIMITAR Y PAUSAR / NO DESHABILITAR)
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Windows update > administrar la experiencia de usuario final
   REM Configurar Actualizaciones automaticas
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" "NoAutoUpdate" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\Software\Microsoft\Windows\CurrentVersion\WindowsStore\WindowsUpdate" "AutoDownload" "REG_DWORD" "5"
   REM Permitir la descarga automatica de actualizaciones sobre conexiones de uso medido
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "AllowAutoWindowsUpdateDownloadOverMeteredNetwork" "REG_DWORD" "0"
   REM configuracion de equipo > plantillas administrativas > componentes de windows > Windows update > administrar las actualizaciones ofrecidas desde windows update 
   REM Administrar preliminares
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "ManagePreviewBuildsPolicyValue" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\PreviewBuilds" "AllowBuildPreview" "REG_DWORD" "0"
   REM Habilitar actualizaciones opcionales
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "SetAllowOptionalContent" "REG_DWORD" "0"
   REM No incluyas controladores con las actualizaciones de Windows
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "ExcludeWUDriversInQualityUpdate" "REG_DWORD" "1"
   REM Disable windows updates driver searching, control installation of drivers
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DriverSearching" "DriverUpdateWizardWuSearchEnabled" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching" "SearchOrderConfig" "REG_DWORD" "0"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata" "PreventDeviceMetadataFromNetwork" "REG_DWORD" "1"
   REM TIEMPO DE PAUSA PARA LAS ACTUALIZACIONES (EXTENDEMOS FECHA)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" "PauseFeatureUpdatesEndTime" "REG_SZ" "2999-10-11T00:32:47Z"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "PauseFeatureUpdatesStartTime" /t REG_SZ /d " " /f
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" "PauseQualityUpdatesEndTime" "REG_SZ" "2999-10-11T00:32:47Z"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "PauseQualityUpdatesStartTime" /t REG_SZ /d " " /f
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" "PauseUpdatesExpiryTime" "REG_SZ" "2999-10-11T00:32:47Z"
   REM call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "PauseUpdatesStartTime" /t REG_SZ /d " " /f
   REM SVCS
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'wuauserv','wuappupsvc','UsoSvc','wisvc','RetailDemo','BITS' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   REM TAREAS PROGRAMADAS
   call :run_ps "Get-ScheduledTask | Where-Object { $_.TaskPath -match '^\\Microsoft\\Windows\\(WindowsUpdate|UpdateOrchestrator|WaaSMedic)\\$' } | Disable-ScheduledTask -ErrorAction SilentlyContinue"

   echo %alert_success%Windows Update configurado.
   echo === END PAUSE WINUPDATE === >> "%log_file%"
) else if /i "%wu_set%"=="omit" (
   echo %alert_log%Windows Update omitido.
   echo === WINUPDATE OMITTED === >> "%log_file%"
)

REM BITLOCKER ACTIONS
if /i "%bit_set%"=="act" (
   echo === ACTIVE BITLOCKER === >> "%log_file%"
   echo %alert_log%Activando BitLocker..

   REM BITLOCKER
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\BitLocker" "PreventDeviceEncryption" "REG_DWORD" "0"
   REM No permitir el cifrado en todos los volúmenes NTFS
   call :reg_del_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDisableEncryption"
   REM SVC
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\BDESVC" "Start" "REG_DWORD" "3"
   REM EFS
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\EFS" "Start" "REG_DWORD" "3"
   echo %alert_success%BitLocker configurado.
   echo === END ACTIVE BITLOCKER === >> "%log_file%"

) else if /i "%bit_set%"=="dct" (
   echo === DESACTIVATE BITLOCKER === >> "%log_file%"
   echo %alert_log%Desactivando BitLocker..

   REM BITLOCKER
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\BitLocker" "PreventDeviceEncryption" "REG_DWORD" "1"
   REM No permitir el cifrado en todos los volúmenes NTFS
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Policies" "NtfsDisableEncryption" "REG_DWORD" "1"
   REM SVC
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\BDESVC" "Start" "REG_DWORD" "4"
   REM EFS
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\EFS" "Start" "REG_DWORD" "4"

   echo %alert_success%BitLocker configurado.
   echo === END DESACTIVATE BITLOCKER === >> "%log_file%"

) else if /i "%bit_set%"=="omit" (
   echo %alert_log%BitLocker omitido.
   echo === BITLOCKER OMITTED === >> "%log_file%"
)

REM TASK SCHEDULER ACTIONS
if /i "%ts_set%"=="act" (
   echo === ACTIVE TASK SCHEDULER === >> "%log_file%"
   echo %alert_log%Activando Task scheduler..

   REM SVC
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Schedule" "Start" "REG_DWORD" "2"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\TimeBrokerSvc" "Start" "REG_DWORD" "3"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SoftwareProtectionPlatform" "InactivityShutdownDelay" "REG_DWORD" "30"

   echo %alert_success%Task scheduler configurado.
   echo === END ACTIVE TASK SCHEDULER === >> "%log_file%"

) else if /i "%ts_set%"=="dct" (
   echo === DESACTIVATE TASK SCHEDULER === >> "%log_file%"
   echo %alert_log%Desactivando Task scheduler..

   REM SVC
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Schedule" "Start" "REG_DWORD" "4"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\TimeBrokerSvc" "Start" "REG_DWORD" "4"
   REM If you removed/commented out the Schedule and TimeBrokerSvc entries, run the following command to prevent the Software Protection service from attempting to schedule a restart every 30 seconds:
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SoftwareProtectionPlatform" "InactivityShutdownDelay" "REG_DWORD" "4294967295"

   echo %alert_success%Task scheduler configurado.
   echo === END DESACTIVATE TASK SCHEDULER === >> "%log_file%"

) else if /i "%ts_set%"=="omit" (
   echo %alert_log%Task scheduler omitido.
   echo === TASK SCHEDULER OMITTED === >> "%log_file%"
)

REM CAPABILITIES/FEATURES ACTIONS
if /i "%cap_set%"=="act" (
   echo === ACTIVE CAPABILITIES === >> "%log_file%"
   echo %alert_log%Agregando Capabilities/features..

   call :run_ps "Add-WindowsCapability -Online -Name 'Print.Fax.Scan~~~~0.0.1.0'"
   call :run_ps "Add-WindowsCapability -Online -Name 'Print.Management.Console~~~~0.0.1.0'"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName Printing-PrintToPDFServices-Features -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName Printing-Foundation-Features -NoRestart"
   call :run_ps "Add-WindowsCapability -Online -Name 'Microsoft.Wallpapers.Extended~~~~0.0.1.0'"
   call :run_ps "Add-WindowsCapability -Online -Name 'OpenSSH.Client~~~~0.0.1.0'"
   call :run_ps "Add-WindowsCapability -Online -Name 'App.StepsRecorder~~~~0.0.1.0'"
   call :run_ps "Add-WindowsCapability -Online -Name 'Browser.InternetExplorer~~~~0.0.11.0'"
   call :run_ps "Add-WindowsCapability -Online -Name 'Hello.Face.20134~~~~0.0.1.0'"
   call :run_ps "Add-WindowsCapability -Online -Name 'MathRecognizer~~~~0.0.1.0'"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName WorkFolders-Client -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-RemoteDesktopConnection -NoRestart"
   call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName MSRDC-Infrastructure -NoRestart"
   REM call :run_ps "Enable-WindowsOptionalFeature -Online -FeatureName Recall -NoRestart"
   REM call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart"
   REM call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName SMBDirect -NoRestart"

   echo %alert_success%Capabilities/features agregadas.
   echo === END ACTIVE CAPABILITIES === >> "%log_file%"

) else if /i "%cap_set%"=="dct" (
   echo === REMOVE CAPABILITIES === >> "%log_file%"
   echo %alert_log%Desactivando Capabilities/features..

   REM WIN CAPABILITIES + WIN FEATURES
   call :run_ps "Remove-WindowsCapability -Online -Name 'Print.Fax.Scan~~~~0.0.1.0'"
   call :run_ps "Remove-WindowsCapability -Online -Name 'Print.Management.Console~~~~0.0.1.0'"
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName Printing-PrintToPDFServices-Features -NoRestart"
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName Printing-Foundation-Features -NoRestart"
   REM CONTENIDO DE TEMA AMPLIADO (win11 22H2+)
   call :run_ps "Remove-WindowsCapability -Online -Name 'Microsoft.Wallpapers.Extended~~~~0.0.1.0'"
   REM OPENSSH
   call :run_ps "Remove-WindowsCapability -Online -Name 'OpenSSH.Client~~~~0.0.1.0'"
   REM GRABACIONES DE ACCIONES DE USUARIO
   call :run_ps "Remove-WindowsCapability -Online -Name 'App.StepsRecorder~~~~0.0.1.0'"
   REM MODO DE INTERNET EXPLORER
   call :run_ps "Remove-WindowsCapability -Online -Name 'Browser.InternetExplorer~~~~0.0.11.0'"
   REM WINDOWS HELLO
   call :run_ps "Remove-WindowsCapability -Online -Name 'Hello.Face.20134~~~~0.0.1.0'"
   REM RECONOCEDOR MATEMATICO
   call :run_ps "Remove-WindowsCapability -Online -Name 'MathRecognizer~~~~0.0.1.0'"
   REM SINC. CARPETAS DE TRABAJO
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName WorkFolders-Client -NoRestart"
   REM HYPER-V
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -NoRestart"
   REM VIRTUALIZACION Y SUBSISTEMA LINUX
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -NoRestart"
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart"
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -NoRestart"
   REM ESCRITORIO REMOTO Y MS RDC
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName Microsoft-RemoteDesktopConnection -NoRestart"
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName MSRDC-Infrastructure -NoRestart"
   REM RECALL
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName Recall -NoRestart"
   REM SMB1
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart"
   REM SMB Direct
   call :run_ps "Disable-WindowsOptionalFeature -Online -FeatureName SMBDirect -NoRestart"

   echo %alert_success%Capabilities/features quitadas.
   echo === END REMOVE CAPABILITIES === >> "%log_file%"

) else if /i "%cap_set%"=="omit" (
   echo %alert_log%Capabilities/features omitido.
   echo === CAPABILITIES OMITTED === >> "%log_file%"
)

REM BLUETOOTH ACTIONS
if /i "%bt_set%"=="act" (
   echo === ACTIVE BLUETOOTH === >> "%log_file%"
   echo %alert_log%Activando Bluetooth..
   REM DeviceAssociationService - DeviceAssociationBrokerSvc - DevicePickerUserSvc - DevicesFlowUserSvc - DevQueryBroker
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'bthserv','BluetoothUserService','BluetoothUserService_*','DevicesFlowUserSvc','DevicesFlowUserSvc_*','BTHUSB','BTHPORT','BTHMODEM','BthMini','BthLEEnum','BthHFEnum','BthEnum','BthAvctpSvc','BthA2dp','BTAGService','Microsoft_Bluetooth_AvrcpTransport' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 3 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 3 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\bluetooth" "Value" "REG_SZ" "Allow"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\bluetoothSync" "Value" "REG_SZ" "Allow"

   echo %alert_success%Bluetooth configurado.
   echo === END ACTIVE BLUETOOTH === >> "%log_file%"

) else if /i "%bt_set%"=="dct" (
   echo === DESACTIVATE BLUETOOTH === >> "%log_file%"
   echo %alert_log%Desactivando Bluetooth..

   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'bthserv','BluetoothUserService','BluetoothUserService_*','DevicesFlowUserSvc','DevicesFlowUserSvc_*','BTHUSB','BTHPORT','BTHMODEM','BthMini','BthLEEnum','BthHFEnum','BthEnum','BthAvctpSvc','BthA2dp','BTAGService','Microsoft_Bluetooth_AvrcpTransport' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\bluetooth" "Value" "REG_SZ" "Deny"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\bluetoothSync" "Value" "REG_SZ" "Deny"

   echo %alert_success%Bluetooth configurado.
   echo === END DESACTIVATE BLUETOOTH === >> "%log_file%"

) else if /i "%bt_set%"=="omit" (
   echo %alert_log%Bluetooth omitido.
   echo === BLUETOOTH OMITTED === >> "%log_file%"
)

REM NOTIFICATION ACTIONS
if /i "%noti_set%"=="act" (
   echo === ACTIVE NOTIFICATIONS === >> "%log_file%"
   echo %alert_log%Activando Notificaciones..

   REM NOTIFICACIONES DEL SISTEMA
   REM Quitar las notificaciones y el Centro de actividades (Se requiere al menos Windows Server 2016 o Windows 10)
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableNotificationCenter"
   REM configuracion de equipo > plantillas administrativas > Menu inicio y barra de tareas > Notificaciones
   REM Desactivar las notificaciones del sistema
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" "NoToastApplicationNotification"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" "NoCloudApplicationNotification"
   call :reg_del_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\PushNotifications" "ToastEnabled"
   REM Permitir que las aplicaciones de Windows accedan a las notificaciones
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'WpnService','WpnUserService','WpnUserService_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 2 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 2 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   call :reg_del_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessNotifications"

   echo %alert_success%Notificaciones configurado.
   echo === END ACTIVE NOTIFICATIONS === >> "%log_file%"

) else if /i "%noti_set%"=="dct" (
   echo === DESACTIVATE NOTIFICATIONS === >> "%log_file%"
   echo %alert_log%Desactivando Notificaciones..

   REM NOTIFICACIONES DEL SISTEMA
   REM Quitar las notificaciones y el Centro de actividades (Se requiere al menos Windows Server 2016 o Windows 10)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableNotificationCenter" "REG_DWORD" "1"
   REM configuracion de equipo > plantillas administrativas > Menu inicio y barra de tareas > Notificaciones
   REM Desactivar las notificaciones del sistema
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" "NoToastApplicationNotification" "REG_DWORD" "1"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" "NoCloudApplicationNotification" "REG_DWORD" "1"
   call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\PushNotifications" "ToastEnabled" "REG_DWORD" "0"
   REM Permitir que las aplicaciones de Windows accedan a las notificaciones
   call :run_ps "$ok=0;$fail=0;$svc=Get-Service -Name 'WpnService','WpnUserService','WpnUserService_*' -ErrorAction SilentlyContinue; Write-Output ('[SVC]: Services found: '+$svc.Count); foreach($s in $svc){ try{ Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue; $key='HKLM:\SYSTEM\CurrentControlSet\Services\'+$s.Name; if(Test-Path $key){ Set-ItemProperty -Path $key -Name Start -Value 4 -ErrorAction Stop } else { New-Item -Path $key -Force -ErrorAction Stop | Out-Null; New-ItemProperty -Path $key -Name Start -PropertyType DWord -Value 4 -Force -ErrorAction Stop | Out-Null }; Write-Output ('[SVC]: OK '+$s.Name); $ok++ } catch { Write-Output ('[SVC]: FAIL '+$s.Name); $fail++ } }; Write-Output ('[SVC]: Summary - Ok='+$ok+' Failed='+$fail)"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessNotifications" "REG_DWORD" "2"

   echo %alert_success%Notificaciones configurado.
   echo === END DESACTIVATE NOTIFICATIONS === >> "%log_file%"

) else if /i "%noti_set%"=="omit" (
   echo %alert_log%Notificaciones omitido.
   echo === NOTIFICATIONS OMITTED === >> "%log_file%"
)

   start "" explorer.exe >nul 2>&1
   echo %alert_log%Ajustes adicionales completados.
   echo %alert_success%Todos los ajustes se han configurado. Puede revisar logs.
   echo === END MISCE REGKEYS === >> "%log_file%"
   pause
goto menu_system
REM ============================================= END MISCE REGKEYS

REM ============================================= END SCRIPT

REM =============================================
REM FUNCTIONS
REM =============================================
REM GET TIMESTAMP
REM =============================================
:get_ts
   set "ts=%iso_date%-%time:~0,2%:%time:~3,2%:%time:~6,2%"
   set "ts=%ts: =0%"
goto :eof
REM =============================================
REM RUN PS WITH PARAMETERS
REM =============================================
:run_ps
   "%SYSTEMROOT%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -Command "%~1" >> "%log_file%" 2>&1
goto :eof
REM =============================================
REM ADD/UPDATE REGLOG
REM Uso: call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSensitivity" REG_SZ "1"
REM COMPROBACION SI NO POSEE VALOR LA VARIABLE DATA (OPCIONAL)
REM if not defined data (echo [!ts!]-[AddModifyKey-ErrorNull] Data not defined - %key_path% - %value_name% - %value_type% >> "%log_file%" goto :eof)
REM =============================================
:reg_add_log
   set "key_path=%~1"
   set "value_name=%~2"
   set "value_type=%~3"
   set "data=%~4"
   call :get_ts

   REM comprobar existencia
   if not defined key_path (
      echo [!ts!]-[AddModifyKey-ErrorNull] Path not defined - %value_name% - %value_type% - %data% >> "%log_file%"
      goto :eof
   )
   REM caso especial (/ve)
   if /i "%value_name%"=="/ve" (
      reg add "%key_path%" /ve /f >nul 2>&1
      if !errorlevel! equ 0 (
         echo [!ts!]-[AddModifyKey-Ok] Value set - %key_path% >> "%log_file%"
      ) else (
         echo [!ts!]-[AddModifyKey-Error] Unexpected error - %key_path% >> "%log_file%"
      )
      goto :eof
   )
   if not defined value_name (
      echo [!ts!]-[AddModifyKey-ErrorNull] ValueName not defined - %key_path% - %value_type% - %data% >> "%log_file%"
      goto :eof
   )
   if not defined value_type (
      echo [!ts!]-[AddModifyKey-ErrorNull] ValueType not defined - %key_path% - %value_name% - %data% >> "%log_file%"
      goto :eof
   )
   REM if not defined data (
   REM echo [!ts!]-[AddModifyKey-ErrorNull] Data not defined - %key_path% - %value_name% - %value_type% >> "%log_file%"
   REM goto :eof

   REM ejecutar reg add y capturar salida
   reg add "%key_path%" /v "%value_name%" /t "%value_type%" /d "%data%" /f >nul 2>&1
   if !errorlevel! equ 0 (
      echo [!ts!]-[AddModifyKey-Ok] Value set - %key_path% - %value_name% - %value_type% - %data% >> "%log_file%"
   ) else (
      echo [!ts!]-[AddModifyKey-Error] Unexpected error - %key_path% - %value_name% - %value_type% - %data% >> "%log_file%"
   )
goto :eof

REM =============================================
REM DELETE VALUE/KEY REGLOG
REM Uso para borrar valor: call :reg_del_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSensitivity"
REM Uso para borrar clave: call :reg_del_log "HKEY_CURRENT_USER\Control Panel\Mouse"
REM =============================================
:reg_del_log
if "%~1"=="" ( goto :eof )
   set "key_path=%~1"
   set "value_name=%~2"
   call :get_ts

   reg query "%key_path%" >nul 2>&1
   if !errorlevel! neq 0 (
      echo [!ts!]-[DeletedKey-Error] Path not found - %key_path% >> "%log_file%"
      goto :eof
   )
   if defined value_name (
      REM comprobar el valor antes de borrar y tratarlo como idempotente
      reg query "%key_path%" /v "%value_name%" >nul 2>&1
      if !errorlevel! neq 0 (
         echo [!ts!]-[DeletedValue-NotFound] Already absent - %key_path% - %value_name% >> "%log_file%"
         goto :eof
      )
      REM borrar valor concreto
      reg delete "%key_path%" /v "%value_name%" /f >nul 2>&1
      if !errorlevel! equ 0 (
         echo [!ts!]-[DeletedValue-Ok] Deleted - %key_path% - %value_name% >> "%log_file%"
      ) else (
         echo [!ts!]-[DeletedValue-Error] Delete failed - %key_path% - %value_name% >> "%log_file%"
      )
   ) else (
      REM borrar clave completa
      reg delete "%key_path%" /f >nul 2>&1
      if !errorlevel! equ 0 (
         echo [!ts!]-[DeletedKey-Ok] Deleted - %key_path% >> "%log_file%"
      ) else (
         echo [!ts!]-[DeletedKey-Error] Delete failed - %key_path% >> "%log_file%"
      )
   )
goto :eof

REM =============================================
REM CLEAN AUTOLOGGERS
REM =============================================
:clean_autologger
set "key=%~1"
call :get_ts

echo [!ts!]-[Autologger] Stop autologger "%key%" >> "%log_file%"
REM Start=0 en la raíz
reg add "%key%" /v "Start" /t REG_DWORD /d 0 /f >nul 2>&1

REM Borrar todas las subclaves directas (reg delete elimina recursivamente)
for /f "skip=2 delims=" %%S in ('reg query "%key%" 2^>nul') do (
   echo %%S | findstr /b /c:"HKEY_" >nul
   if !errorlevel! equ 0 (
      echo [!ts!]-[Autologger] Deleting autologger subkey "%%S" >> "%log_file%"
      reg delete "%%S" /f >nul 2>&1
   )
)

goto :eof

REM =============================================
REM END FUNCTIONS & SCRIPT
REM =============================================

endlocal
exit /b 0
