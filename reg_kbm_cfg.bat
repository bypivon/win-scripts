@echo off
chcp 65001 >nul 2>&1
title bypivon_kbm_script - bypivon@protonmail.com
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
PowerShell -NoProfile -ExecutionPolicy Bypass -Command "$IsAdmin=([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator); if(-not $IsAdmin){try{Start-Process -FilePath '%~f0' -Verb RunAs}catch{Write-Error 'Elevacion rechazada o fallida.';exit 1}; exit 1}"
REM Si no es admin y falla la elevacion, cerrar el script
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
if not exist "%SYSTEMROOT%\System32\powercfg.exe" (
   echo [ERROR]: powercfg.exe not found.
   pause
   exit /b 1
)
REM =============================================
setlocal EnableDelayedExpansion
REM =============================================
REM Definir ruta logfile en el directorio ejecutable del script
set "log_file=%~dp0reglog_kbm.txt"
REM =============================================
REM Escape ANSI y Colores ANSI
set "ESC="
set "r=%ESC%[31m"
set "g=%ESC%[32m"
set "y=%ESC%[33m"
set "b=%ESC%[34m"
set "c=%ESC%[36m"
set "m=%ESC%[35m"
set "w=%ESC%[37m"
set "rset=%ESC%[0m"
REM ALERTS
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
:menu_kbm
cls
echo ------------------------------------------------------------------------------------------------------------------------
echo  MOUSE Y TECLADO - improves the feel of your peripherals
echo ------------------------------------------------------------------------------------------------------------------------
echo.
echo %alert_info% Aplicar mejoras para el mouse y teclado, ademas quita los sonidos del sistema.
echo.
echo 1. Aplicar tweaks
echo 2. Restablecer valores predeterminados
echo 3. Crear punto de restauracion
echo.
echo ------------------------------------------------------------------------------------------------------------------------
echo                                                                                                    S. Salir
echo ------------------------------------------------------------------------------------------------------------------------
choice /c 123s /n /m "%alert_question%Seleccione una opcion:"
if errorlevel 4 exit
if errorlevel 3 ( start "" "%SystemRoot%\System32\SystemPropertiesProtection.exe" & goto menu_kbm )
if errorlevel 2 goto opcion_2
if errorlevel 1 goto opcion_1
:opcion_1
 set "msg_alert=Aplicando ajustes"
 set "reset_values=0"
 set "apply_curve=0"
 set "apply_nosound=0"
 set "apply_suspend=0"
 set "apply_pcie=0"
 REM set "MouseFeedbackEnabled=0"
 set "MouseSensitivity=10"
 REM set "MouseDelay=0"
 set "MouseSpeed=0"
 set "KeyboardDelay=0"
 set "KeyboardSpeed=31"
 set "MouseThreshold1=0"
 set "MouseThreshold2=0"
 REM set "MouseTrails=0"
 set "DoubleClickSpeed=480"
 set "MouseHoverTime=200"
 set "ActiveWindowTracking=0"
 set "DataQueueSize=18"
 REM set "PrintScreenKeyForSnippingEnabled=0"
 set "WppRecorder=0"
 set "PointerShadow=0"
   echo %alert_info%Recomendado para Win10, si selecciona NO se usara la curva default.
   choice /c YNO /n /m "%alert_question%Desea aplicar el fix por MarkC? Y/N/O:"
   if errorlevel 3 goto menu_kbm
   if errorlevel 2 goto winsound
   if errorlevel 1 (
      set "apply_curve=1"
      set "SmoothMouseXCurve=0000000000000000c0cc0c0000000000809919000000000040662600000000000033330000000000"
      set "SmoothMouseYCurve=0000000000000000000038000000000000007000000000000000a800000000000000e00000000000"
   )
:winsound
   echo %alert_info%Desactiva los sonidos de Windows, asi evitar ruido inesperado.
   choice /c YNO /n /m "%alert_question%Desea desactivar todos los sonidos del sistema? Y/N/O:"
   if errorlevel 3 goto menu_kbm
   if errorlevel 2 goto apply_kbm_tweaks
   if errorlevel 1 (
      set "apply_nosound=1"
      set "WinSounds=.None"
      set "UserDuckingPreference=3"
      set "Beep=no"
      set "ExtendedSounds=no"
      goto apply_kbm_tweaks
   )
:opcion_2
 set "msg_alert=Restableciendo valores predeterminados"
 set "reset_values=1"
 set "apply_curve=1"
 set "apply_nosound=1"
 set "apply_suspend=1"
 set "apply_pcie=1"
 REM set "MouseFeedbackEnabled=1"
 set "MouseSensitivity=10"
 REM set "MouseDelay=1"
 set "MouseSpeed=1"
 set "KeyboardDelay=1"
 set "KeyboardSpeed=31"
 set "MouseThreshold1=6"
 set "MouseThreshold2=10"
 REM set "MouseTrails=0"
 set "MouseHoverTime=400"
 set "DoubleClickSpeed=500"
 set "ActiveWindowTracking=0"
 set "DataQueueSize=100"
 REM set "PrintScreenKeyForSnippingEnabled=1"
 set "WppRecorder=1"
 set "WinSounds=.Default"
 set "Beep=yes"
 set "ExtendedSounds=yes"
 set "UserDuckingPreference=1"
 set "SmoothMouseXCurve=0000000000000000156e000000000000004001000000000029dc0300000000000000280000000000"
 set "SmoothMouseYCurve=0000000000000000fd11010000000000002404000000000000fc12000000000000c0bb0100000000"
goto apply_kbm_tweaks

REM Curve Mouse fix credits MarkC (https://donewmouseaccel.blogspot.com/2010/04/markc-mouse-acceleration-fix-builder.html)
REM Si no usa el control deslizante de velocidad del puntero del ratón configurado en 6/11 y desea una precisión 1:1 en el juego, configure el juego para que habilite la opción "Mejorar la precisión del puntero" en el Panel de control.
REM Si desea la aceleración de Windows 2000+98+95 en el juego, configure el juego para que habilite la opción "Mejorar la precisión del puntero" en el Panel de control.
REM (Por ejemplo, en Counter-Strike: Source y otros juegos de Source, usa -useforcedmparms y no -noforcemspd.
REM En Half-Life y Counter-Strike 1.6, no uses -noforcemspd ni -noforcemparms).
REM ¡Disfruta de una respuesta exacta del ratón al puntero con la configuración personalizada de tu escritorio!)
REM Mouse and keyboard buffer sizes credits (https://sites.google.com/view/melodystweaks/home)
:apply_kbm_tweaks
   echo === Iniciando ajustes === >> "%log_file%"
   echo %alert_log% %msg_alert%..

   REM AJUSTES MOUSE
   REM https://www.elevenforum.com/t/enable-or-disable-mouse-haptic-feedback-in-windows-11.46083/
   REM call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Windows NT\CurrentVersion\Windows\EnhancedPenSupport" "MouseFeedbackEnabled" REG_DWORD "%MouseFeedbackEnabled%"

   REM LIMITACION DE LA FRECUENCIA DEL MOUSE PARA APPS EN 2DO PLANO (LAS APPS EN 2DO PLANO NO NECESITAN ALTAS TASAS DE SONDEO COMO LAS APPS EN 1ER PLANO)
   REM Podría ser útil en casos como el de un usuario con una CPU extremadamente lenta y un ratón de 8000 Hz.
   REM https://blogs.windows.com/windowsdeveloper/2023/05/26/delivering-delightful-performance-for-more-than-one-billion-users-worldwide/
   REM reg add "HKEY_CURRENT_USER\Control Panel\Mouse" /v "RawMouseThrottleEnabled" /t REG_DWORD /d 1 /f
   REM reg add "HKEY_CURRENT_USER\Control Panel\Mouse" /v "RawMouseThrottleDuration" /t REG_DWORD /d 20 /f

   REM MOUSE ACCEL
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSpeed" "REG_SZ" "%MouseSpeed%"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseThreshold1" "REG_SZ" "%MouseThreshold1%"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseThreshold2" "REG_SZ" "%MouseThreshold2%"
   REM MAS MOUSE
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSensitivity" "REG_SZ" "%MouseSensitivity%"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseHoverTime" "REG_SZ" "%MouseHoverTime%"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "DoubleClickSpeed" "REG_SZ" "%DoubleClickSpeed%"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseDelay" "REG_SZ" "%MouseDelay%"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseTrails" "REG_SZ" "%MouseTrails%"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "ActiveWindowTracking" "REG_DWORD" "%ActiveWindowTracking%"
   REM cantidad de eventos que pueden ser almacenados en la cola del controlador del mouse (tweak=16/more, defalut=100)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" "MouseDataQueueSize" "REG_DWORD" "%DataQueueSize%"

   REM AJUSTES TECLADO
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Keyboard" "KeyboardDelay" "REG_SZ" "%KeyboardDelay%"
   call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Keyboard" "KeyboardSpeed" "REG_SZ" "%KeyboardSpeed%"
   REM call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Keyboard" "PrintScreenKeyForSnippingEnabled" "REG_DWORD" "%PrintScreenKeyForSnippingEnabled%"
   REM cantidad de eventos que pueden ser almacenados en la cola del controlador del teclado (tweak=16/more, defalut=100)
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" "KeyboardDataQueueSize" "REG_DWORD" "%DataQueueSize%"

   REM Marcas de tiempo en cada evento registrado por los controladores del teclado/mouse
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" "WppRecorder_UseTimeStamp" "REG_DWORD" "%WppRecorder%"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\kbdhid\Parameters" "WppRecorder_UseTimeStamp" "REG_DWORD" "%WppRecorder%"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" "WppRecorder_UseTimeStamp" "REG_DWORD" "%WppRecorder%"
   call :reg_add_log "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" "WppRecorder_UseTimeStamp" "REG_DWORD" "%WppRecorder%"

   REM USB SELECTIVE SUSPEND
   call :usb_suspend_log "%apply_suspend%"

   REM PCI EXPRESS - LINK STATE POWER MANAGEMENT (ASPM)
   call :pcie_aspm_log "%apply_pcie%"

   if "%apply_curve%"=="1" (
      REM CURVA
      call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "SmoothMouseXCurve" "REG_BINARY" "%SmoothMouseXCurve%"
      call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "SmoothMouseYCurve" "REG_BINARY" "%SmoothMouseYCurve%"
   )
   if "%apply_nosound%"=="1" (
      REM SONIDOS DE WINDOWS
      call :reg_add_log "HKEY_CURRENT_USER\AppEvents\Schemes" "/ve" "REG_SZ" "%WinSounds%"
      REM Desactivar beep del sistema
      call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Sound" "Beep" "REG_SZ" "%Beep%"
      REM Sonidos extendidos (eventos de Windows)
      call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Sound" "ExtendedSounds" "REG_SZ" "%ExtendedSounds%"
      REM COMUNICACIONES (UserDuckingPreference - 0: Desactivar el resto de los sonidos cuando windows detecta actividad, 1: 80% reduccion, 2: 50% reduccion, 3: No hacer nada)
      call :reg_add_log "HKEY_CURRENT_USER\Software\Microsoft\Multimedia\Audio" "UserDuckingPreference" "REG_DWORD" "%UserDuckingPreference%"
   )
   if "%reset_values%"=="1" (
      call :reg_del_log "HKEY_CURRENT_USER\Control Panel\Desktop" "PointerShadow"
   ) else (
      REM https://www.ninjaone.com/blog/enable-or-disable-mouse-pointer-shadow-in-windows/
      call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Desktop" "PointerShadow" "REG_SZ" "%PointerShadow%"
   )

   echo %alert_log% Puedes revisar logs en el directorio de ejecucion del script.
   echo %alert_success% Ajustes completados. Reinicia.
   echo === Ajustes completados === >> "%log_file%"
   pause

goto menu_kbm

REM =============================================
REM FUNCTIONS
REM =============================================
REM GET TIMESTAMP YYYY-MM-DD-HH:mm:ss
REM =============================================
:get_ts
   for /f "tokens=2-4 delims=/ " %%a in ("%date%") do set "ts=%%c-%%b-%%a-%time:~0,2%:%time:~3,2%:%time:~6,2%"
goto :eof
REM =============================================
REM ADD/UPDATE REGLOG
REM Uso: call :reg_add_log "HKEY_CURRENT_USER\Control Panel\Mouse" "MouseSensitivity" REG_SZ "1"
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
   REM caso especial /ve
   if /i "%value_name%"=="/ve" (
      if "%data%"=="" (
         echo [!ts!]-[AddModifyKey-ErrorNull] Data not defined - %key_path% - %value_type% >> "%log_file%"
         goto :eof
      )
      reg add "%key_path%" /ve /d "%data%" /f >nul 2>&1
      if !errorlevel! equ 0 (
         echo [!ts!]-[AddModifyKey-Ok] Value set - %key_path% - %value_type% - %data% >> "%log_file%"
      ) else (
         echo [!ts!]-[AddModifyKey-Error] Unexpected error - %key_path% - %value_type% - %data% >> "%log_file%"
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
   if not defined data (
      echo [!ts!]-[AddModifyKey-ErrorNull] Data not defined - %key_path% - %value_name% - %value_type% >> "%log_file%"
      goto :eof
   )
   REM ejecutar reg add y capturar salida
   reg add "%key_path%" /v "%value_name%" /t "%value_type%" /d "%data%" /f >nul 2>&1
   if %errorlevel% equ 0 (
      echo [!ts!]-[AddModifyKey-Ok] Value set - %key_path% - %value_name% - %value_type% - %data% >> "%log_file%"
   ) else (
      echo [!ts!]-[AddModifyKey-Error] Unexpected error %key_path% - %value_name% - %value_type% - %data% >> "%log_file%"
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
   if %errorlevel% neq 0 (
      echo [!ts!]-[DeletedKey-Error] Path not found - %key_path% >> "%log_file%"
      goto :eof
   )
   if defined value_name (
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
REM USB SELECTIVE SUSPEND
REM Uso: call :usb_suspend_log "0"
REM 0 = Disabled / 1 = Enabled
REM =============================================
:usb_suspend_log
   set "usb_suspend=%~1"
   REM USB Power Settings GUIDs
   set "USB_SUBGROUP=2a737441-1930-4402-8d77-b2bebba308a3"
   set "USB_SELECTIVE=48e6b7a6-50f5-4782-a5d4-53bb8f07e226"
   call :get_ts

   REM AC
   powercfg /SETACVALUEINDEX SCHEME_CURRENT %USB_SUBGROUP% %USB_SELECTIVE% %usb_suspend% >nul 2>&1
   if !errorlevel! equ 0 (
      echo [!ts!]-[USBSuspend-Ok] AC Selective suspend - %usb_suspend% >> "%log_file%"
   ) else (
      echo [!ts!]-[USBSuspend-Error] Failed to apply AC - %usb_suspend% >> "%log_file%"
   )

   REM DC
   powercfg /SETDCVALUEINDEX SCHEME_CURRENT %USB_SUBGROUP% %USB_SELECTIVE% %usb_suspend% >nul 2>&1
   if !errorlevel! equ 0 (
      echo [!ts!]-[USBSuspend-Ok] DC Selective suspend - %usb_suspend% >> "%log_file%"
   ) else (
      echo [!ts!]-[USBSuspend-Error] Failed to apply DC - %usb_suspend% >> "%log_file%"
   )

   REM Apply current power scheme
   powercfg /SETACTIVE SCHEME_CURRENT >nul 2>&1
   if !errorlevel! equ 0 (
      echo [!ts!]-[USBSuspend-Ok] Current power scheme applied >> "%log_file%"
   ) else (
      echo [!ts!]-[USBSuspend-Error] Failed to apply current power scheme >> "%log_file%"
   )
   REM Verify AC/DC configuration
   REM powercfg /QUERY SCHEME_CURRENT %USB_SUBGROUP% %USB_SELECTIVE% >> "%log_file%" 2>&1
   REM echo [!ts!]-[USBSuspend-Verify] Expected AC/DC - %usb_suspend% >> "%log_file%"
goto :eof

REM =============================================
REM PCI EXPRESS - LINK STATE POWER MANAGEMENT
REM Uso: call :pcie_aspm_log "0"
REM 0 = Off / 1 = Moderate / 2 = Maximum
REM =============================================
:pcie_aspm_log
   set "pcie_aspm_value=%~1"
   REM PCI Express Power Settings GUIDs
   set "PCIE_SUBGROUP=501a4d13-42af-4429-9fd1-a8218c268e20"
   set "PCIE_ASPM=ee12f906-d277-404b-b6da-e5fa1a576df5"
   call :get_ts

   REM AC
   powercfg /SETACVALUEINDEX SCHEME_CURRENT %PCIE_SUBGROUP% %PCIE_ASPM% %pcie_aspm_value% >nul 2>&1
   if !errorlevel! equ 0 (
      echo [!ts!]-[PCIE-ASPM-Ok] AC Link State Power Management - %pcie_aspm_value% >> "%log_file%"
   ) else (
      echo [!ts!]-[PCIE-ASPM-Error] Failed to apply AC - %pcie_aspm_value% >> "%log_file%"
   )

   REM DC
   powercfg /SETDCVALUEINDEX SCHEME_CURRENT %PCIE_SUBGROUP% %PCIE_ASPM% %pcie_aspm_value% >nul 2>&1
   if !errorlevel! equ 0 (
      echo [!ts!]-[PCIE-ASPM-Ok] DC Link State Power Management - %pcie_aspm_value% >> "%log_file%"
   ) else (
      echo [!ts!]-[PCIE-ASPM-Error] Failed to apply DC - %pcie_aspm_value% >> "%log_file%"
   )

   REM Apply current power scheme
   powercfg /SETACTIVE SCHEME_CURRENT >nul 2>&1
   if !errorlevel! equ 0 (
      echo [!ts!]-[PCIE-ASPM-Ok] Current power scheme applied >> "%log_file%"
   ) else (
      echo [!ts!]-[PCIE-ASPM-Error] Failed to apply current power scheme >> "%log_file%"
   )
   REM Verify AC/DC configuration
   REM powercfg /QUERY SCHEME_CURRENT %PCIE_SUBGROUP% %PCIE_ASPM% >> "%log_file%" 2>&1
   REM echo [!ts!]-[PCIE-Verify] Expected AC/DC: %pcie_aspm% >> "%log_file%"
goto :eof

REM =============================================
REM END FUNCTIONS & SCRIPT
REM =============================================

endlocal
exit