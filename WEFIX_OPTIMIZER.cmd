@echo off
set "WEFIX_SELF=%~f0"
start "" powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -Command "$s=[IO.File]::ReadAllText($env:WEFIX_SELF); Invoke-Expression ($s.Substring($s.IndexOf('#PS'+'BEGIN')))"
exit /b
#PSBEGIN
# ==========================================================================
#  WEFIX OPTIMIZER  -  FPS / Ping / Packet-loss toolkit
#  Valorant  |  GTA V  |  FiveM  |  PUBG
# --------------------------------------------------------------------------
#  Created by WOLFIE.  (c) 2026 WOLFIE. All rights reserved.
#  WEFIX OPTIMIZER and the "WEFIX" name and layout belong to WOLFIE.
#  This is original work. You may use it on your own PC. You may NOT
#  copy, re-upload, resell, rebrand or redistribute this code or any
#  part of it, in whole or edited, without written permission.
#  Build: WEFIX-2026.12  -  Author tag: WOLFIE
#  Do not remove this notice. If you received this file renamed or
#  without this header, it is a stolen copy.
# ==========================================================================
$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# safety net: anything fatal during setup is written to the crash log, so nothing fails silently
trap {
    try {
        $cl = Join-Path ([Environment]::GetFolderPath('Desktop')) 'WEFIX_Backup\wefix_crashlog.txt'
        New-Item -ItemType Directory -Force -Path (Split-Path $cl) | Out-Null
        Add-Content -Path $cl -Value ("[{0}] STARTUP CRASH: {1}`r`n{2}`r`n{3}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $_.Exception.Message, [string]$_.InvocationInfo.PositionMessage, [string]$_.ScriptStackTrace) -ErrorAction SilentlyContinue
        [void][System.Windows.Forms.MessageBox]::Show(("WEFIX could not start and logged the error to:`n" + $cl), 'WEFIX OPTIMIZER', 'OK', 'Error')
    } catch {}
    continue
}

# ---------- admin ----------
$id = [Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    try { Start-Process -FilePath $env:WEFIX_SELF -Verb RunAs } catch {}
    exit
}

# ---------- paths ----------
$BK       = Join-Path ([Environment]::GetFolderPath('Desktop')) 'WEFIX_Backup'
$LogFile  = Join-Path $BK 'wefix_log.txt'
$CrashLog = Join-Path $BK 'wefix_crashlog.txt'
$FiveMDir = Join-Path $env:LOCALAPPDATA 'FiveM'
$GfxFiveM = Join-Path $env:APPDATA 'CitizenFX\gta5_settings.xml'
$GfxGta   = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Rockstar Games\GTA V\settings.xml'
$BackedUp = $false

# ---------- graphics presets (only nodes that already exist in your XML are changed) ----------
$G = @{
 'Potato' = 'TextureQuality=0;ShaderQuality=0;ShadowQuality=0;ReflectionQuality=0;ReflectionMSAA=0;SSAO=0;AnisotropicFiltering=0;MSAA=0;MSAAFragments=0;WaterQuality=0;ParticleQuality=0;GrassQuality=0;PostFX=0;Tessellation=0;FXAA_Enabled=false;TXAA_Enabled=false;DoF=false;Shadow_SoftShadows=0;Shadow_ParticleShadows=false;Shadow_LongShadows=false;Lighting_FogVolumes=false;Shader_SSA=false;MotionBlurStrength=0.000000;LodScale=0.500000;PedLodBias=0.000000;VehicleLodBias=0.000000;VSync=0'
 'Low-End' = 'TextureQuality=1;ShaderQuality=0;ShadowQuality=0;ReflectionQuality=0;ReflectionMSAA=0;SSAO=0;AnisotropicFiltering=0;MSAA=0;MSAAFragments=0;WaterQuality=0;ParticleQuality=0;GrassQuality=0;PostFX=0;Tessellation=0;FXAA_Enabled=false;TXAA_Enabled=false;DoF=false;Shadow_SoftShadows=0;Shadow_ParticleShadows=false;Shadow_LongShadows=false;Lighting_FogVolumes=false;Shader_SSA=false;MotionBlurStrength=0.000000;LodScale=0.750000;PedLodBias=0.200000;VehicleLodBias=0.200000;VSync=0'
 'Mid-Range' = 'TextureQuality=2;ShaderQuality=1;ShadowQuality=1;ReflectionQuality=0;ReflectionMSAA=0;SSAO=0;AnisotropicFiltering=4;MSAA=0;MSAAFragments=0;WaterQuality=1;ParticleQuality=1;GrassQuality=1;PostFX=1;Tessellation=0;FXAA_Enabled=true;TXAA_Enabled=false;DoF=false;Shadow_SoftShadows=1;Shadow_ParticleShadows=false;Shadow_LongShadows=false;Lighting_FogVolumes=false;Shader_SSA=false;MotionBlurStrength=0.000000;LodScale=1.000000;PedLodBias=0.500000;VehicleLodBias=0.500000;VSync=0'
 'High-End' = 'TextureQuality=2;ShaderQuality=2;ShadowQuality=2;ReflectionQuality=2;ReflectionMSAA=0;SSAO=1;AnisotropicFiltering=16;MSAA=0;MSAAFragments=0;WaterQuality=2;ParticleQuality=2;GrassQuality=2;PostFX=2;Tessellation=2;FXAA_Enabled=true;TXAA_Enabled=false;DoF=false;Shadow_SoftShadows=2;Shadow_ParticleShadows=true;Shadow_LongShadows=false;Lighting_FogVolumes=true;Shader_SSA=true;MotionBlurStrength=0.000000;LodScale=1.000000;PedLodBias=1.000000;VehicleLodBias=1.000000;VSync=0'
}
$G['Laptop'] = $G['Low-End']

# ---------- PUBG (0 = Very Low ... 4 = Ultra). Competitive: high AA + view distance for spotting, shadows/foliage/effects/post low ----------
$PubgIni = Join-Path $env:LOCALAPPDATA 'TslGame\Saved\Config\WindowsNoEditor\GameUserSettings.ini'
$PG = @{
 'Potato'    = @{ AntiAliasingQuality = 0; PostProcessQuality = 0; ShadowQuality = 0; TextureQuality = 0; EffectsQuality = 0; FoliageQuality = 0; ViewDistanceQuality = 0 }
 'Low-End'   = @{ AntiAliasingQuality = 1; PostProcessQuality = 0; ShadowQuality = 0; TextureQuality = 1; EffectsQuality = 0; FoliageQuality = 0; ViewDistanceQuality = 1 }
 'Mid-Range' = @{ AntiAliasingQuality = 3; PostProcessQuality = 0; ShadowQuality = 0; TextureQuality = 2; EffectsQuality = 0; FoliageQuality = 0; ViewDistanceQuality = 2 }
 'High-End'  = @{ AntiAliasingQuality = 4; PostProcessQuality = 0; ShadowQuality = 0; TextureQuality = 3; EffectsQuality = 0; FoliageQuality = 0; ViewDistanceQuality = 3 }
}
$PG['Laptop'] = $PG['Low-End']

# ==========================================================================
#  helpers
# ==========================================================================
function Log($m) {
    try { $LogBox.AppendText("$m`r`n") } catch {}
    try {
        if (-not (Test-Path $BK)) { New-Item -ItemType Directory -Force -Path $BK | Out-Null }
        Add-Content -Path $LogFile -Value ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -ErrorAction SilentlyContinue
    } catch {}
    [System.Windows.Forms.Application]::DoEvents()
}

function Write-Crash($context, $err) {
    try {
        if (-not (Test-Path $BK)) { New-Item -ItemType Directory -Force -Path $BK | Out-Null }
        $msg = if ($err -is [System.Management.Automation.ErrorRecord]) { $err.Exception.Message } else { [string]$err }
        $pos = ''; $trace = ''
        try { $pos = [string]$err.InvocationInfo.PositionMessage } catch {}
        try { $trace = [string]$err.ScriptStackTrace } catch {}
        $block = @(
            '================================================================',
            ("[{0}] CRASH / ERROR in: {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $context),
            ("Message : {0}" -f $msg)
        )
        if ($pos) { $block += "Where   : $pos" }
        if ($trace) { $block += "Stack   :"; $block += $trace }
        Add-Content -Path $CrashLog -Value ($block -join "`r`n") -ErrorAction SilentlyContinue
    } catch {}
    try { Log ("   ! logged to crash log: {0}" -f $context) } catch {}
}

function RegSet($path, $name, $value, $type = 'DWord') {
    try {
        if (-not (Test-Path -LiteralPath $path)) { New-Item -Path $path -Force | Out-Null }
        New-ItemProperty -LiteralPath $path -Name $name -Value $value -PropertyType $type -Force | Out-Null
    } catch { Log "   ! could not set $name" }
}

function Get-Hw {
    $ram  = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
    $gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'Basic|Remote|Virtual' } | ForEach-Object { $_.Name })
    $gpu  = $gpus -join ' + '
    $c    = @((Get-CimInstance Win32_SystemEnclosure).ChassisTypes)
    $lap  = [bool](@(8,9,10,14,30,31) | Where-Object { $c -contains $_ })
    $disc = [bool]($gpu -match 'NVIDIA|GeForce|GTX|RTX|Radeon RX|Arc A')
    $cpu  = ((Get-CimInstance Win32_Processor | Select-Object -First 1).Name).Trim()
    [pscustomobject]@{ Ram = $ram; Gpu = $gpu; Laptop = $lap; Discrete = $disc; Cpu = $cpu }
}

function Get-AutoTier($h) {
    if ($h.Laptop) { return 'Laptop' }
    if ((-not $h.Discrete) -or ($h.Ram -le 6)) { return 'Potato' }
    if ($h.Ram -le 8) { return 'Low-End' }
    $strongGpu = $h.Gpu -match 'RTX\s?(20[6-9]0|30[6-9]0|40[6-9]0|50[6-9]0)|RX\s?(6[7-9]\d0|7[6-9]\d0|9\d{3})|Arc B'
    if (($h.Ram -ge 15) -and $strongGpu) { return 'High-End' }
    return 'Mid-Range'
}

function Get-Tier {
    $sel = [string]$Combo.SelectedItem
    if ($sel -like 'Auto*') { return (Get-AutoTier $Hw) }
    return $sel
}

function Apply-Xml($file, $pairs) {
    try {
        $x = New-Object System.Xml.XmlDocument
        $x.Load($file)
        foreach ($kv in ($pairs -split ';')) {
            if ($kv) {
                $p = $kv -split '='
                $n = $x.SelectSingleNode('//' + $p[0])
                if ($n -ne $null) { $n.SetAttribute('value', $p[1]) }
            }
        }
        $x.Save($file)
        Log "   updated: $file"
    } catch { Log "   ! could not edit $file" }
}

function Find-Valorant {
    $c = @()
    $j = Join-Path $env:ProgramData 'Riot Games\RiotClientInstalls.json'
    if (Test-Path $j) {
        try {
            $o = Get-Content $j -Raw | ConvertFrom-Json
            $rc = $o.rc_default
            if (-not $rc) { $rc = $o.rc_live }
            if ($rc) {
                $root = Split-Path (Split-Path ($rc -replace '/', '\'))
                $c += (Join-Path $root 'VALORANT\live\ShooterGame\Binaries\Win64\VALORANT-Win64-Shipping.exe')
            }
        } catch {}
    }
    $c += 'C:\Riot Games\VALORANT\live\ShooterGame\Binaries\Win64\VALORANT-Win64-Shipping.exe'
    foreach ($p in $c) { if (Test-Path $p) { return $p } }
    return $null
}

function Find-GameExes {
    $l = New-Object System.Collections.ArrayList
    $fm = Join-Path $FiveMDir 'FiveM.exe'
    if (Test-Path $fm) { [void]$l.Add($fm) }
    Get-ChildItem (Join-Path $FiveMDir 'FiveM.app') -Filter 'FiveM*.exe' -ErrorAction SilentlyContinue | ForEach-Object { [void]$l.Add($_.FullName) }
    $ini = Join-Path $FiveMDir 'FiveM.app\CitizenFX.ini'
    if (Test-Path $ini) {
        $m = Select-String -Path $ini -Pattern '^IVPath=(.+)$' | Select-Object -First 1
        if ($m) {
            $p = Join-Path $m.Matches[0].Groups[1].Value.Trim() 'GTA5.exe'
            if (Test-Path $p) { [void]$l.Add($p) }
        }
    }
    foreach ($p in @('C:\Program Files\Rockstar Games\Grand Theft Auto V\GTA5.exe', 'C:\Program Files (x86)\Steam\steamapps\common\Grand Theft Auto V\GTA5.exe', 'C:\Program Files\Epic Games\GTAV\GTA5.exe')) {
        if ((Test-Path $p) -and (-not $l.Contains($p))) { [void]$l.Add($p) }
    }
    $v = Find-Valorant
    if ($v) { [void]$l.Add($v) }
    $pb = Find-Pubg
    if ($pb) { [void]$l.Add($pb) }
    return @($l)
}

function Get-SteamLibraries {
    $libs = New-Object System.Collections.ArrayList
    $sp = (Get-ItemProperty -Path 'HKCU:\Software\Valve\Steam' -Name 'SteamPath' -ErrorAction SilentlyContinue).SteamPath
    if ($sp) {
        $sp = $sp -replace '/', '\'
        [void]$libs.Add($sp)
        $vdf = Join-Path $sp 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"')) {
                $p = $m.Groups[1].Value -replace '\\\\', '\'
                if (-not $libs.Contains($p)) { [void]$libs.Add($p) }
            }
        }
    }
    foreach ($p in 'C:\Program Files (x86)\Steam', 'D:\Steam', 'D:\SteamLibrary', 'E:\SteamLibrary') {
        if ((Test-Path $p) -and (-not $libs.Contains($p))) { [void]$libs.Add($p) }
    }
    return @($libs)
}

function Find-Pubg {
    foreach ($lib in Get-SteamLibraries) {
        $p = Join-Path $lib 'steamapps\common\PUBG\TslGame\Binaries\Win64\TslGame.exe'
        if (Test-Path $p) { return $p }
    }
    return $null
}

function Apply-Pubg($vals) {
    if (-not (Test-Path $PubgIni)) { Log '   PUBG settings not found: start PUBG once, close it, then run again'; return }
    if (Get-Process -Name 'TslGame' -ErrorAction SilentlyContinue) { Log '   PUBG is running - close it first, skipped'; return }
    try {
        $sr = New-Object IO.StreamReader($PubgIni, $true)
        $raw = $sr.ReadToEnd(); [void]$sr.Peek(); $enc = $sr.CurrentEncoding; $sr.Close()
        $n = 0
        foreach ($k in $vals.Keys) {
            $rx = '(sg\.' + $k + '=)\d+(\.\d+)?'
            if ($raw -match $rx) { $raw = [regex]::Replace($raw, $rx, ('${1}' + $vals[$k])); $n++ }
        }
        foreach ($b in 'bUseVSync', 'bMotionBlur', 'bSharpen') {
            $rx = '(' + $b + '=)(True|False)'
            $want = 'False'; if ($b -eq 'bSharpen') { $want = 'True' }
            if ($raw -match $rx) { $raw = [regex]::Replace($raw, $rx, ('${1}' + $want)); $n++ }
        }
        $fi = Get-Item $PubgIni
        if ($fi.IsReadOnly) { $fi.IsReadOnly = $false }
        [IO.File]::WriteAllText($PubgIni, $raw, $enc)
        if ($n -eq 0) { Log '   PUBG file has no graphics values yet: change any graphics setting in game once, then run again' }
        else { Log ("   PUBG: {0} settings updated" -f $n) }
    } catch { Log '   ! could not edit PUBG settings' }
}

# ---------- PUBG extras: display, render scale, FPS cap, looting fix (only keys already in the file are changed) ----------
function Get-RefreshRate {
    $r = (Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Measure-Object -Property CurrentRefreshRate -Maximum).Maximum
    if (-not $r -or $r -lt 60) { $r = 60 }
    return [int]$r
}
function Get-PubgExtras {
    $cap = ('{0}.000000' -f ((Get-RefreshRate) + 3))
    [ordered]@{
        'ScreenScale'                        = '100.000000'
        'FullscreenMode'                     = '0'
        'LastConfirmedFullscreenMode'        = '0'
        'PreferredFullscreenMode'            = '0'
        'FrameRateLimit'                     = $cap
        'InGameCustomFrameRateLimit'         = $cap
        'bIsEnabledInventoryCharacterRender' = 'False'
        'bInventoryCharacterRender'          = 'False'
    }
}
function Apply-PubgExtras {
    if (-not (Test-Path $PubgIni)) { Log '   PUBG settings not found: start PUBG once, close it, then run again'; return }
    if (Get-Process -Name 'TslGame' -ErrorAction SilentlyContinue) { Log '   PUBG is running - close it first, skipped'; return }
    try {
        $sr = New-Object IO.StreamReader($PubgIni, $true)
        $raw = $sr.ReadToEnd(); [void]$sr.Peek(); $enc = $sr.CurrentEncoding; $sr.Close()
        $x = Get-PubgExtras; $done = @(); $miss = @()
        foreach ($k in $x.Keys) {
            $rx = '(?m)^(\s*' + $k + '=)[^\r\n]*'
            if ($raw -match $rx) { $raw = [regex]::Replace($raw, $rx, ('${1}' + $x[$k])); $done += $k } else { $miss += $k }
        }
        $fi = Get-Item $PubgIni
        if ($fi.IsReadOnly) { $fi.IsReadOnly = $false }
        [IO.File]::WriteAllText($PubgIni, $raw, $enc)
        Log ("   PUBG: Fullscreen, Render Scale 100, FPS cap {0} ({1} Hz + 3), inventory render off" -f $x['FrameRateLimit'].Split('.')[0], (Get-RefreshRate))
        Log ("   updated: {0}" -f $(if ($done) { $done -join ', ' } else { 'none' }))
        if ($done.Count -eq 0) { Log '   none of these are saved in your PUBG file yet: set them once in game (see Guides)' }
    } catch { Log '   ! could not edit PUBG settings' }
}

function Set-ExeFlags($exe) {
    & reg.exe add 'HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers' /v $exe /t REG_SZ /d '~ DISABLEDXMAXIMIZEDWINDOWEDMODE' /f | Out-Null
    & reg.exe add 'HKCU\Software\Microsoft\DirectX\UserGpuPreferences' /v $exe /t REG_SZ /d 'GpuPreference=2;' /f | Out-Null
    Log "   flagged: $exe"
}

# ---------- backup (originals are never overwritten) ----------
# runs a slow block in a background job while keeping the window repainting (no "Not Responding")
function Invoke-Pumped($block, $arg, $timeoutSec = 120) {
    try {
        $j = Start-Job -ScriptBlock $block -ArgumentList $arg
        $sw = [Diagnostics.Stopwatch]::StartNew()
        while ($j.State -eq 'Running' -and $sw.Elapsed.TotalSeconds -lt $timeoutSec) {
            Start-Sleep -Milliseconds 250
            [System.Windows.Forms.Application]::DoEvents()
        }
        $out = @(Receive-Job $j -ErrorAction SilentlyContinue)
        Stop-Job $j -ErrorAction SilentlyContinue
        Remove-Job $j -Force -ErrorAction SilentlyContinue
        if ($out.Count -gt 0) { return $out[-1] }
        return $null
    } catch { return $null }
}

function New-WefixRestorePoint($label) {
    Log '   creating restore point (the window may say Not Responding for up to a minute - that is normal, let it finish)...'
    $ok = Invoke-Pumped {
        param($lbl)
        try {
            Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction Stop
            New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore' -Name 'SystemRestorePointCreationFrequency' -Value 0 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
            Checkpoint-Computer -Description $lbl -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
            'ok'
        } catch { 'fail:' + $_.Exception.Message }
    } $label 120
    if ($ok -eq 'ok') { Log '   restore point created'; return $true }
    Log '   restore point skipped (System Protection may be off, or one was made recently)'
    return $false
}
function Start-WefixRestorePoint {
    Set-Busy $true
    Log ''
    Log '[*] Creating a System Restore point now...'
    [void](New-WefixRestorePoint 'WEFIX OPTIMIZER - manual')
    Set-Busy $false
}
function Start-WefixBackup {
    if ($script:BackedUp) { return }
    Log '[*] Creating restore point + registry backups...'
    New-Item -ItemType Directory -Force -Path $BK | Out-Null
    [void](New-WefixRestorePoint 'WEFIX OPTIMIZER')
    $keys = [ordered]@{
        mouse          = 'HKCU\Control Panel\Mouse'
        keyboard       = 'HKCU\Control Panel\Keyboard'
        desktop        = 'HKCU\Control Panel\Desktop'
        windowmetrics  = 'HKCU\Control Panel\Desktop\WindowMetrics'
        visualfx       = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects'
        personalize    = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
        contentdeliv   = 'HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
        bgapps         = 'HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications'
        gamedvr        = 'HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR'
        gamebar        = 'HKCU\Software\Microsoft\GameBar'
        gameconfig     = 'HKCU\System\GameConfigStore'
        gpupref        = 'HKCU\Software\Microsoft\DirectX\UserGpuPreferences'
        layers         = 'HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers'
        mmcss          = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
        priority       = 'HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl'
        mouclass       = 'HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters'
        kbdclass       = 'HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters'
        telemetry      = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection'
        deliveryopt    = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization'
        powerthrottle  = 'HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling'
        schedmaint     = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance'
        settingsync    = 'HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\SettingSync'
        inputpers      = 'HKCU\SOFTWARE\Microsoft\InputPersonalization'
        classicctx     = 'HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}'
        winsearchpol   = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search'
        cloudcontent   = 'HKCU\Software\Policies\Microsoft\Windows\CloudContent'
        cloudcontentlm = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent'
        advinfo        = 'HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'
        penws          = 'HKCU\Software\Microsoft\Windows\CurrentVersion\PenWorkspace'
        spotlightexp   = 'HKLM\SOFTWARE\Microsoft\PolicyManager\default\Experience'
        dwm            = 'HKLM\SOFTWARE\Microsoft\Windows\Dwm'
        ndisparam      = 'HKLM\SYSTEM\CurrentControlSet\Services\NDIS\Parameters'
        netbt          = 'HKLM\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces'
        autologger     = 'HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger'
        fve            = 'HKLM\SOFTWARE\Policies\Microsoft\FVE'
        wuux           = 'HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
        wupolicy       = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
        tcpsvcprov     = 'HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider'
        tcpparams      = 'HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters'
        csrssifeo      = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe'
        accessibility  = 'HKCU\Control Panel\Accessibility'
        usbsvc         = 'HKLM\SYSTEM\CurrentControlSet\Services\USB'
        ndusvc         = 'HKLM\SYSTEM\CurrentControlSet\Services\Ndu'
        nvfts          = 'HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS'
        memmgmt        = 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    }
    foreach ($k in $keys.GetEnumerator()) {
        $f = Join-Path $BK ($k.Key + '.reg')
        if (-not (Test-Path $f)) { & reg.exe export $k.Value $f /y 2>$null | Out-Null }
    }
    if ((Test-Path $GfxFiveM) -and (-not (Test-Path "$BK\gta5_settings.fivem.bak"))) { Copy-Item $GfxFiveM "$BK\gta5_settings.fivem.bak" -Force }
    if (-not (Test-Path "$BK\hwschmode.txt")) {
        $h = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name 'HwSchMode' -ErrorAction SilentlyContinue).HwSchMode
        if ($h -eq $null) { $h = 'none' }
        Set-Content -Path "$BK\hwschmode.txt" -Value $h
    }
    if ((Test-Path $GfxGta)   -and (-not (Test-Path "$BK\settings.gtav.bak")))       { Copy-Item $GfxGta   "$BK\settings.gtav.bak" -Force }
    if ((Test-Path $PubgIni)  -and (-not (Test-Path "$BK\pubg_GameUserSettings.ini.bak"))) { Copy-Item $PubgIni "$BK\pubg_GameUserSettings.ini.bak" -Force }
    $script:BackedUp = $true
}

# ---------- cleaner helpers ----------
$Freed = [int64]0
function Add-Freed($b) { $script:Freed += [int64]$b }
function Fmt-Size($b) {
    if ($b -ge 1GB) { return ('{0:N2} GB' -f ($b / 1GB)) }
    return ('{0:N1} MB' -f ($b / 1MB))
}
function Get-RecycleBytes {
    $t = [int64]0
    try { foreach ($i in (New-Object -ComObject Shell.Application).NameSpace(10).Items()) { $t += [int64]$i.Size } } catch {}
    return $t
}
function Test-FiveMRunning { return [bool](Get-Process -Name 'FiveM*' -ErrorAction SilentlyContinue) }
function Clear-Folder($path, [string[]]$keep = @()) {
    $total = [int64]0
    if (-not $path) { return $total }
    if (-not (Test-Path -LiteralPath $path)) { return $total }
    foreach ($e in @(Get-ChildItem -LiteralPath $path -Force -ErrorAction SilentlyContinue)) {
        if ($keep -contains $e.Name) { continue }
        $sz = [int64]0
        if ($e.PSIsContainer) {
            $m = Get-ChildItem -LiteralPath $e.FullName -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
            if ($m.Sum) { $sz = [int64]$m.Sum }
        } else { $sz = [int64]$e.Length }
        Remove-Item -LiteralPath $e.FullName -Recurse -Force -ErrorAction SilentlyContinue
        if (-not (Test-Path -LiteralPath $e.FullName)) { $total += $sz }
        [System.Windows.Forms.Application]::DoEvents()
    }
    Log ("   {0}  ->  {1} freed" -f $path, (Fmt-Size $total))
    return $total
}

# ---------- game priority (FiveM names its game process by build) ----------
$GamePrioExes = @('GTA5.exe', 'GTA5_Enhanced.exe', 'FiveM_GTAProcess.exe', 'FiveM_b2802_GTAProcess.exe', 'FiveM_b2944_GTAProcess.exe', 'FiveM_b3095_GTAProcess.exe', 'FiveM_b3258_GTAProcess.exe', 'FiveM_b3407_GTAProcess.exe', 'FiveM_b3570_GTAProcess.exe', 'TslGame.exe')

# ---------- debloat app list (Xbox, Store, Photos, Calculator etc. are never touched) ----------
$BloatApps = @('Microsoft.BingNews', 'Microsoft.BingWeather', 'Microsoft.GetHelp', 'Microsoft.Getstarted', 'Microsoft.MicrosoftSolitaireCollection', 'Microsoft.WindowsFeedbackHub', 'Microsoft.MixedReality.Portal', 'Microsoft.SkypeApp', 'Microsoft.People', 'Clipchamp.Clipchamp', 'Microsoft.549981C3F5F10', 'Microsoft.MicrosoftOfficeHub', 'Microsoft.PowerAutomateDesktop', 'Microsoft.Windows.DevHome', 'Microsoft.WindowsMaps', 'Microsoft.BingSports', 'Microsoft.BingFinance', 'Microsoft.Microsoft3DViewer')

# ---------- 100% CPU helpers ----------
$CpuTasks = @(
    @('\Microsoft\Windows\Application Experience\', 'Microsoft Compatibility Appraiser'),
    @('\Microsoft\Windows\Application Experience\', 'ProgramDataUpdater'),
    @('\Microsoft\Windows\Application Experience\', 'StartupAppTask'),
    @('\Microsoft\Windows\Customer Experience Improvement Program\', 'Consolidator'),
    @('\Microsoft\Windows\Customer Experience Improvement Program\', 'UsbCeip')
)

$CpuHints = [ordered]@{
    'MsMpEng'           = 'Windows Defender scanning. WEFIX limits scan CPU to 20%; let the scan finish.'
    'CompatTelRunner'   = 'Compatibility telemetry. Fixed by "Compatibility telemetry tasks off".'
    'SearchIndexer'     = 'Search indexing. Tick "Windows Search indexing off" if it stays high.'
    'SearchHost'        = 'Windows Search. Usually settles after a few minutes.'
    'SysMain'           = 'Superfetch. Fixed by "SysMain (Superfetch) off".'
    'TiWorker'          = 'Windows Update installing. Let it finish, then restart.'
    'TrustedInstaller'  = 'Windows Update installing. Let it finish, then restart.'
    'MoUsoCoreWorker'   = 'Windows Update checking. Let it finish.'
    'WmiPrvSE'          = 'WMI. Usually caused by RGB / monitoring / OEM tools - close or uninstall them.'
    'RuntimeBroker'     = 'Store-app permissions. Background apps off (Debloat) helps.'
    'chrome'            = 'Chrome. Close tabs and extensions before gaming.'
    'msedge'            = 'Edge. Close it before gaming.'
    'steamwebhelper'    = 'Steam UI. Close Steam if you are not using it.'
    'EpicGamesLauncher' = 'Epic launcher. Close it before gaming.'
    'Discord'           = 'Discord. Turn off its overlay and hardware acceleration.'
    'System'            = 'Drivers. Update chipset, network and GPU drivers from the maker.'
    'Interrupts'        = 'Drivers / hardware. Update chipset and USB drivers.'
}

function Start-WefixCpuCheck {
    Set-Busy $true
    Log ''
    Log '=== CPU USAGE CHECK (5 second sample) ==='
    $cores = [Environment]::ProcessorCount
    $a = @{}
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) { try { if ($p.CPU -ne $null) { $a[$p.Id] = $p.CPU } } catch {} }
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($sw.ElapsedMilliseconds -lt 5000) { Start-Sleep -Milliseconds 200; [System.Windows.Forms.Application]::DoEvents() }
    $secs = $sw.Elapsed.TotalSeconds
    $rows = @()
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        try {
            if ($a.ContainsKey($p.Id) -and $p.CPU -ne $null) {
                $pct = [math]::Round(100 * ($p.CPU - $a[$p.Id]) / $secs / $cores, 1)
                if ($pct -gt 0) { $rows += [pscustomobject]@{ Name = $p.ProcessName; Pct = $pct } }
            }
        } catch {}
    }
    $grp = @($rows | Group-Object Name | ForEach-Object { [pscustomobject]@{ Name = $_.Name; Pct = [math]::Round(($_.Group | Measure-Object Pct -Sum).Sum, 1) } } | Sort-Object Pct -Descending)
    $sum = [math]::Round(($grp | Measure-Object Pct -Sum).Sum, 0)
    Log ("Total CPU in use: about {0}%  ({1} threads)" -f $sum, $cores)
    Log 'Top processes:'
    foreach ($r in ($grp | Select-Object -First 8)) { Log ("   {0,-24} {1,5}%" -f $r.Name, $r.Pct) }
    Log ''
    Log 'ADVICE:'
    $any = $false
    foreach ($r in ($grp | Where-Object { $_.Pct -ge 5 })) {
        foreach ($k in $CpuHints.Keys) {
            if ($r.Name -like "$k*") { Log (" - {0}: {1}" -f $r.Name, $CpuHints[$k]); $any = $true; break }
        }
    }
    if ($sum -ge 85) { Log ' - CPU is near 100%. Apply the "100% CPU USAGE FIX" section, close the apps above and restart.'; $any = $true }
    $s = @(Get-CimInstance Win32_StartupCommand -ErrorAction SilentlyContinue)
    if ($s.Count -gt 8) { Log (" - {0} apps start with Windows. Task Manager > Startup apps: disable what you don't need." -f $s.Count); $any = $true }
    if (-not $any) { Log ' - No CPU problem right now. If it spikes in-game, run this check while the game is open.' }
    Log '=== END ==='
    Set-Busy $false
}

# ---------- Game Prep: apps closed before gaming ----------
# always safe to close (they restart by themselves or when you open them)
# cncmd and amdow go first: they are AMD watchdogs that respawn the other AMD apps
$PrepAlways = @('cncmd', 'amdow', 'OneDrive', 'Teams', 'ms-teams', 'Widgets', 'PhoneExperienceHost', 'GameBarFTServer', 'YourPhone',
    'Spotify', 'WhatsApp', 'WhatsApp.Root', 'RadeonSoftware', 'AMDRSSrcExt', 'AMDRSServ', 'AMDNoiseSuppression',
    'cpumetricsserver', 'GCC', 'LEDKeeper2', 'MSI.CentralServer', 'MSI.TerminalServer', 'CC_Engine_x64')

# ---------- services: original state is saved once, so Restore always returns to how the PC was before WEFIX ----------
$SvcBackupFile = Join-Path $BK 'services_backup.json'
function Load-SvcBackup {
    $b = @{ Services = @{}; Tasks = @{}; Split = 'unset'; NoiseStartup = 'unset'; Mtu = @{} }
    if (Test-Path $SvcBackupFile) {
        try {
            $j = Get-Content $SvcBackupFile -Raw | ConvertFrom-Json
            foreach ($p in $j.Services.PSObject.Properties) { $b.Services[$p.Name] = $p.Value }
            foreach ($p in $j.Tasks.PSObject.Properties) { $b.Tasks[$p.Name] = $p.Value }
            if ($j.Split -ne $null) { $b.Split = $j.Split }
            if ($j.NoiseStartup -ne $null) { $b.NoiseStartup = $j.NoiseStartup }
            if ($j.Mtu) { foreach ($p in $j.Mtu.PSObject.Properties) { $b.Mtu[$p.Name] = $p.Value } }
        } catch {}
    }
    return $b
}
function Save-SvcBackup($b) {
    New-Item -ItemType Directory -Force -Path $BK | Out-Null
    $b | ConvertTo-Json -Depth 5 | Set-Content -Path $SvcBackupFile -Encoding UTF8
}
function Set-SvcSafe([string[]]$names, [string]$type) {
    $b = Load-SvcBackup
    foreach ($n in $names) {
        $s = Get-Service -Name $n -ErrorAction SilentlyContinue
        if (-not $s) { $s = Get-Service -DisplayName $n -ErrorAction SilentlyContinue | Select-Object -First 1 }
        if (-not $s) { continue }
        if (-not $b.Services.ContainsKey($s.Name)) { $b.Services[$s.Name] = $s.StartType.ToString() }
        if ($s.Status -eq 'Running') { $r = Invoke-Pumped { param($svc) try { Stop-Service -Name $svc -Force -ErrorAction Stop; 'ok' } catch { 'fail' } } $s.Name 30; if ($r -ne 'ok') { Log "   ! could not stop $($s.Name) (left running)" } }
        try { Set-Service -Name $s.Name -StartupType $type -ErrorAction Stop; Log "   $type : $($s.Name)" } catch { Log "   ! could not change $($s.Name)" }
    }
    Save-SvcBackup $b
}
function Disable-TasksSafe($list) {
    $b = Load-SvcBackup
    foreach ($t in $list) {
        $task = Get-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction SilentlyContinue
        if (-not $task) { continue }
        $key = $t[0] + $t[1]
        if (-not $b.Tasks.ContainsKey($key)) { $b.Tasks[$key] = $task.State.ToString() }
        if ($task.State -eq 'Running') { Stop-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction SilentlyContinue }
        if ($task.State -ne 'Disabled') {
            try { Disable-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction Stop | Out-Null; Log "   task off: $key" } catch { Log "   ! could not disable task $key" }
        }
    }
    Save-SvcBackup $b
}
function Restore-Services {
    if (-not (Test-Path $SvcBackupFile)) { return }
    $b = Load-SvcBackup
    foreach ($n in $b.Services.Keys) {
        $map = @{ Automatic = 'auto'; Manual = 'demand'; Disabled = 'disabled' }
        $v = $map[[string]$b.Services[$n]]
        if ($v) { & sc.exe config "$n" start= $v | Out-Null }
    }
    foreach ($k in $b.Tasks.Keys) {
        if ([string]$b.Tasks[$k] -ne 'Disabled') {
            $i = $k.LastIndexOf('\')
            try { Enable-ScheduledTask -TaskPath $k.Substring(0, $i + 1) -TaskName $k.Substring($i + 1) -ErrorAction Stop | Out-Null } catch {}
        }
    }
    $ctl = 'HKLM:\SYSTEM\CurrentControlSet\Control'
    if ($b.Split -eq 'none') { Remove-ItemProperty -Path $ctl -Name 'SvcHostSplitThresholdInKB' -ErrorAction SilentlyContinue }
    elseif ($b.Split -ne 'unset') { RegSet $ctl 'SvcHostSplitThresholdInKB' ([int]$b.Split) }
    $sa = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
    if ($b.NoiseStartup -eq 'none') { Remove-ItemProperty -Path $sa -Name 'AMDNoiseSuppression' -ErrorAction SilentlyContinue }
    elseif ($b.NoiseStartup -ne 'unset') { Set-ItemProperty -Path $sa -Name 'AMDNoiseSuppression' -Value ([Convert]::FromBase64String($b.NoiseStartup)) -Type Binary -ErrorAction SilentlyContinue }
    foreach ($n in $b.Mtu.Keys) {
        try { & netsh interface ipv4 set subinterface "$n" mtu=$([int]$b.Mtu[$n]) store=persistent | Out-Null } catch {}
    }
    Log '   services, tasks and svchost setting restored'
}
# asked first, because closing them can drop a voice call, a mouse profile or unsaved work
$PrepAsk = @(
    @{ Label = 'Discord';                    Note = 'drops voice calls';        Names = @('Discord', 'DiscordSystemHelper') },
    @{ Label = 'Razer Synapse';              Note = 'mouse/keyboard profiles';  Names = @('RazerAppEngine', 'Razer Synapse', 'Razer Synapse 3') },
    @{ Label = 'Logitech G HUB';             Note = 'mouse profiles';           Names = @('lghub', 'lghub_agent', 'lghub_system_tray') },
    @{ Label = 'Antigravity IDE';            Note = 'SAVE YOUR WORK FIRST';     Names = @('Antigravity', 'language_server', 'sidecar-web-server', 'android-cli', 'adb') },
    @{ Label = 'VS Code';                    Note = 'SAVE YOUR WORK FIRST';     Names = @('Code') },
    @{ Label = 'Google Chrome';              Note = 'closes all tabs';          Names = @('chrome') },
    @{ Label = 'Microsoft Edge';             Note = 'closes all tabs';          Names = @('msedge') },
    @{ Label = 'Steam (if not playing PUBG)';Note = 'Steam games need it open'; Names = @('steam', 'steamwebhelper') },
    @{ Label = 'Riot Client (if not Valorant)'; Note = 'Valorant needs it open'; Names = @('RiotClientServices', 'RiotClientUx', 'RiotClientUxRender', 'Riot Client') }
)

function Get-PrepStats {
    $os = Get-CimInstance Win32_OperatingSystem
    [pscustomobject]@{
        Processes = @(Get-Process -ErrorAction SilentlyContinue).Count
        FreeGB    = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
        UsedGB    = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1MB, 2)
    }
}

function Stop-AppGroup([string[]]$names) {
    foreach ($n in $names) {
        $ps = @(Get-Process -Name $n -ErrorAction SilentlyContinue)
        if ($ps.Count -gt 0) {
            $mb = [math]::Round((($ps | Measure-Object WorkingSet64 -Sum).Sum) / 1MB)
            $ps | Stop-Process -Force -ErrorAction SilentlyContinue
            Log ("   closed: {0} ({1} process(es), {2} MB)" -f $n, $ps.Count, $mb)
        }
    }
}

function Ask-PrepApps([string]$skip) {
    $running = @()
    foreach ($g in $PrepAsk) {
        if ($skip -and ($g.Label -like "*$skip*")) { continue }
        $ps = @(foreach ($n in $g.Names) { Get-Process -Name $n -ErrorAction SilentlyContinue })
        if ($ps.Count -gt 0) {
            $mb = [math]::Round((($ps | Measure-Object WorkingSet64 -Sum).Sum) / 1MB)
            $running += [pscustomobject]@{ G = $g; Mb = $mb }
        }
    }
    if ($running.Count -eq 0) { return @() }
    $d = New-Object System.Windows.Forms.Form
    $d.Text = 'WEFIX - Game Prep'; $d.StartPosition = 'CenterParent'; $d.BackColor = $bg; $d.ForeColor = $txt
    $d.FormBorderStyle = 'FixedDialog'; $d.MaximizeBox = $false; $d.MinimizeBox = $false
    $d.ClientSize = New-Object System.Drawing.Size(460, (110 + 30 * $running.Count))
    $d.Font = New-Object System.Drawing.Font('Segoe UI', 9.5)
    $d.Controls.Add((New-Label 'Also close these apps? (tick to close)' 16 12 420 22 (New-Object System.Drawing.Font('Segoe UI Semibold', 10)) $acc))
    $boxes = @(); $y = 44
    foreach ($r in $running) {
        $c = New-Object System.Windows.Forms.CheckBox
        $c.Text = ("{0}  -  {1} MB  ({2})" -f $r.G.Label, $r.Mb, $r.G.Note)
        $c.Location = New-Object System.Drawing.Point(18, $y); $c.Size = New-Object System.Drawing.Size(430, 24)
        $c.ForeColor = $txt; $c.Tag = $r.G
        $d.Controls.Add($c); $boxes += $c; $y += 30
    }
    $ok = New-Btn 'Close ticked + continue' 16 ($y + 12) 220 34 $true
    $ok.DialogResult = 'OK'; $d.AcceptButton = $ok; $d.Controls.Add($ok)
    $no = New-Btn 'Keep all' 248 ($y + 12) 120 34 $false
    $no.DialogResult = 'Cancel'; $d.CancelButton = $no; $d.Controls.Add($no)
    if ($d.ShowDialog($form) -ne 'OK') { return @() }
    return @($boxes | Where-Object { $_.Checked } | ForEach-Object { $_.Tag })
}

function Boost-Ram([string]$skip = '') {
    $before = Get-PrepStats
    Log ''
    Log '=== GAME PREP ==='
    Log ("Before: {0} processes | RAM used {1} GB | free {2} GB" -f $before.Processes, $before.UsedGB, $before.FreeGB)
    $pick = Ask-PrepApps $skip
    Stop-AppGroup $PrepAlways
    foreach ($g in $pick) { Stop-AppGroup $g.Names }
    if (-not ('WefixMem' -as [type])) {
        Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class WefixMem { [DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr h); }'
    }
    Get-Process -ErrorAction SilentlyContinue | ForEach-Object { try { [void][WefixMem]::EmptyWorkingSet($_.Handle) } catch {} }
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($sw.ElapsedMilliseconds -lt 1000) { Start-Sleep -Milliseconds 100; [System.Windows.Forms.Application]::DoEvents() }
    $after = Get-PrepStats
    Log ("After:  {0} processes (dropped {1}) | RAM used {2} GB | free {3} GB (freed {4} GB)" -f $after.Processes, ($before.Processes - $after.Processes), $after.UsedGB, $after.FreeGB, [math]::Round($after.FreeGB - $before.FreeGB, 2))
    Log '=== END (RAM trim is temporary: it frees memory for the game launch) ==='
}

function Start-WefixGamePrep {
    Set-Busy $true
    Boost-Ram
    Set-Busy $false
}

# ==========================================================================
#  network diagnostic
# ==========================================================================
function Ping-Stats($target, $n = 20) {
    $p = New-Object System.Net.NetworkInformation.Ping
    $t = @(); $lost = 0
    for ($i = 0; $i -lt $n; $i++) {
        try {
            $r = $p.Send($target, 1000)
            if ($r.Status -eq 'Success') { $t += $r.RoundtripTime } else { $lost++ }
        } catch { $lost++ }
        Start-Sleep -Milliseconds 150
        [System.Windows.Forms.Application]::DoEvents()
    }
    $avg = 0; $jit = 0
    if ($t.Count -gt 0) {
        $avg = [math]::Round(($t | Measure-Object -Average).Average, 1)
        if ($t.Count -gt 1) {
            $d = @()
            for ($i = 1; $i -lt $t.Count; $i++) { $d += [math]::Abs($t[$i] - $t[$i - 1]) }
            $jit = [math]::Round(($d | Measure-Object -Average).Average, 1)
        }
    }
    [pscustomobject]@{ Avg = $avg; Jitter = $jit; Loss = [math]::Round(100 * $lost / $n); Ok = $t.Count }
}

function Tcp-Ms($target, $port = 443, $n = 3) {
    $t = @()
    for ($i = 0; $i -lt $n; $i++) {
        $c = New-Object System.Net.Sockets.TcpClient
        $sw = [Diagnostics.Stopwatch]::StartNew()
        try {
            $ar = $c.BeginConnect($target, $port, $null, $null)
            if ($ar.AsyncWaitHandle.WaitOne(1500) -and $c.Connected) { $sw.Stop(); $t += $sw.ElapsedMilliseconds }
        } catch {} finally { $c.Close() }
        [System.Windows.Forms.Application]::DoEvents()
    }
    if ($t.Count -gt 0) { return [int](($t | Measure-Object -Minimum).Minimum) }
    return $null
}

function Start-WefixDiagnose {
    Set-Busy $true
    Log ''
    Log '=== NETWORK DIAGNOSTIC (about 40 seconds) ==='
    $wifi = $false
    $up = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
    if ($up) {
        $wifi = [bool]($up.PhysicalMediaType -match '802.11')
        $kind = 'Ethernet'; if ($wifi) { $kind = 'Wi-Fi' }
        Log ("Connection : {0} ({1})" -f $up.Name, $kind)
    }
    $gw = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop
    $g = $null
    if ($gw) {
        $g = Ping-Stats $gw 20
        Log ("Router     : {0} ms avg | {1} ms jitter | {2}% loss" -f $g.Avg, $g.Jitter, $g.Loss)
    }
    $c = Ping-Stats '1.1.1.1' 20
    Log ("Cloudflare : {0} ms avg | {1} ms jitter | {2}% loss" -f $c.Avg, $c.Jitter, $c.Loss)
    $d = Ping-Stats '8.8.8.8' 20
    Log ("Google     : {0} ms avg | {1} ms jitter | {2}% loss" -f $d.Avg, $d.Jitter, $d.Loss)

    Log ''
    Log 'Region latency (approximate, to nearest cloud datacentre):'
    $regions = @(
        @('Mumbai', 'ap-south-1'), @('Singapore', 'ap-southeast-1'), @('Tokyo', 'ap-northeast-1'),
        @('Hong Kong', 'ap-east-1'), @('Sydney', 'ap-southeast-2'), @('Frankfurt', 'eu-central-1'),
        @('London', 'eu-west-2'), @('Paris', 'eu-west-3'), @('Bahrain', 'me-south-1'),
        @('N. Virginia', 'us-east-1'), @('Oregon', 'us-west-2'), @('Sao Paulo', 'sa-east-1')
    )
    $res = @()
    foreach ($r in $regions) {
        $ms = Tcp-Ms ("dynamodb.{0}.amazonaws.com" -f $r[1])
        if ($ms -ne $null) { $res += [pscustomobject]@{ Name = $r[0]; Ms = $ms } }
    }
    $res = @($res | Sort-Object Ms)
    foreach ($r in $res) { Log ("   {0,-12} {1,4} ms" -f $r.Name, $r.Ms) }

    Log ''
    Log 'VERDICT:'
    $found = $false
    $gwKnown = ($g -ne $null) -and ($g.Ok -gt 0)
    if ($gwKnown -and $g.Loss -gt 0) {
        Log ' - Packet loss on YOUR LOCAL LINK (router / Wi-Fi / cable). Use Ethernet, move closer or use 5 GHz, restart the router.'
        $found = $true
    } elseif (($c.Loss -gt 0) -or ($d.Loss -gt 0)) {
        Log ' - Loss starts BEYOND your router: ISP or routing. Restart modem, compare on a phone hotspot, give these numbers to your ISP.'
        $found = $true
    }
    if (($c.Jitter -gt 15) -or ($d.Jitter -gt 15)) {
        Log ' - High jitter (unstable ping). Pause downloads/streams on the network and avoid Wi-Fi if possible.'
        $found = $true
    }
    if ($wifi) { Log ' - You are on Wi-Fi: switching to Ethernet is the single biggest ping and packet-loss fix.'; $found = $true }
    if (-not $found) { Log ' - No packet loss or jitter problems detected on your connection.' }
    if ($res.Count -gt 0) { Log (" - Lowest latency region: {0} ({1} ms). Choose the matching server/region in-game." -f $res[0].Name, $res[0].Ms) }
    Log '=== END ==='
    Set-Busy $false
}

# ==========================================================================
#  tweak list
# ==========================================================================
$Hw = Get-Hw

$Items = @(
 @{ G='PERFORMANCE / FPS'; Id='power'; On=$true; T='High-performance power plan';
    D='Full CPU clocks, USB + PCIe power saving off, core parking off, Wi-Fi power saving off.';
    Run={
        & powercfg -setactive SCHEME_MIN 2>$null
        if ($LASTEXITCODE -ne 0) {
            $o = & powercfg -duplicatescheme 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
            $g = [regex]::Match(($o -join ' '), '[0-9a-fA-F-]{36}').Value
            if ($g) { & powercfg -setactive $g }
        }
        & powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
        & powercfg -setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ee12f906-d277-404b-b6da-e5fa1a576df5 0
        & powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100
        & powercfg -setacvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0
        & powercfg -setactive SCHEME_CURRENT
    } },
 @{ G='PERFORMANCE / FPS'; Id='ultimate'; On=$false; T='HIGH-END: Ultimate Performance power plan';
    D='Highest-clock Windows plan for desktops with good cooling. More heat and power use. Ticked automatically for High-End.';
    Run={
        if ($Hw.Laptop) { Log '   laptop detected - skipped to avoid overheating'; return }
        $list = (& powercfg /list) -join "`n"
        $m = [regex]::Match($list, '([0-9a-fA-F-]{36})\s+\(Ultimate Performance\)')
        $g = $m.Groups[1].Value
        if (-not $g) {
            $o = & powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61
            $g = [regex]::Match(($o -join ' '), '[0-9a-fA-F-]{36}').Value
        }
        if (-not $g) { Log '   Ultimate Performance not available on this Windows edition - High performance kept'; return }
        & powercfg -setactive $g
        & powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
        & powercfg -setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ee12f906-d277-404b-b6da-e5fa1a576df5 0
        & powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100
        & powercfg -setactive SCHEME_CURRENT
        Log '   Ultimate Performance active'
    } },
 @{ G='PERFORMANCE / FPS'; Id='thermal'; On=$Hw.Laptop; T='Laptop thermal limits';
    D='Caps CPU at 95% plugged in / 80% on battery to stop heat throttling. Best for laptops only.';
    Run={
        & powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 95
        & powercfg -setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 80
        & powercfg -setactive SCHEME_CURRENT
    } },
 @{ G='PERFORMANCE / FPS'; Id='gamemode'; On=$true; T='Game Mode on, Game Bar recording off';
    D='Windows prioritises the game and stops background capture that eats FPS.';
    Run={
        RegSet 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled' 1
        RegSet 'HKCU:\Software\Microsoft\GameBar' 'AllowAutoGameMode' 1
        RegSet 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0
    } },
 @{ G='PERFORMANCE / FPS'; Id='mmcss'; On=$true; T='CPU / GPU game priority (registry)';
    D='MMCSS game task priority + foreground boost. Lowers input delay and frame-time spikes.';
    Run={
        $p = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
        RegSet $p 'SystemResponsiveness' 10
        RegSet "$p\Tasks\Games" 'GPU Priority' 8
        RegSet "$p\Tasks\Games" 'Priority' 6
        RegSet "$p\Tasks\Games" 'Scheduling Category' 'High' 'String'
        RegSet "$p\Tasks\Games" 'SFIO Priority' 'High' 'String'
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl' 'Win32PrioritySeparation' 38
    } },
 @{ G='PERFORMANCE / FPS'; Id='vfx'; On=$true; T='Visual effects off';
    D='Turns off transparency and animations so more GPU/CPU goes to the game.';
    Run={
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting' 2
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' 0
        RegSet 'HKCU:\Control Panel\Desktop' 'MenuShowDelay' '0' 'String'
        RegSet 'HKCU:\Control Panel\Desktop\WindowMetrics' 'MinAnimate' '0' 'String'
    } },
 @{ G='PERFORMANCE / FPS'; Id='input'; On=$true; T='Mouse + keyboard latency';
    D='Pointer acceleration off (raw 1:1 aim), fastest key repeat, smaller input queues. 1000 Hz: see Guides.';
    Run={
        $m = 'HKCU:\Control Panel\Mouse'
        RegSet $m 'MouseSpeed' '0' 'String'
        RegSet $m 'MouseThreshold1' '0' 'String'
        RegSet $m 'MouseThreshold2' '0' 'String'
        RegSet $m 'MouseSensitivity' '10' 'String'
        RegSet 'HKCU:\Control Panel\Keyboard' 'KeyboardDelay' '0' 'String'
        RegSet 'HKCU:\Control Panel\Keyboard' 'KeyboardSpeed' '31' 'String'
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Services\mouclass\Parameters' 'MouseDataQueueSize' 20
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters' 'KeyboardDataQueueSize' 20
    } },

 @{ G='PERFORMANCE / FPS'; Id='silk'; On=($Hw.Gpu -match 'NVIDIA|GeForce|GTX|RTX'); T='Unhide NVIDIA SILK Smoothness';
    D='Unlocks the hidden "SILK Smoothness" option in the NVIDIA Control Panel (frame pacing). NVIDIA only. Reverted by Restore. Needs a restart.';
    Run={
        if ($Hw.Gpu -notmatch 'NVIDIA|GeForce|GTX|RTX') { Log '   no NVIDIA GPU - skipped'; return }
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS' 'EnableRID61684' 1
        Log '   SILK Smoothness unhidden in NVIDIA Control Panel (restart needed)'
    } },
 @{ G='PERFORMANCE / FPS'; Id='amdulps'; On=($Hw.Gpu -match 'Radeon|AMD'); T='AMD Radeon: disable ULPS (stutter / clock-drop fix)';
    D='Turns off Ultra Low Power State on Radeon cards - a common cause of micro-stutter and clock drops in games. AMD only. Reverted by Restore. Needs a restart.';
    Run={
        if ($Hw.Gpu -notmatch 'Radeon|AMD') { Log '   no AMD / Radeon GPU - skipped'; return }
        $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
        $done = 0
        Get-ChildItem $base -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.PSChildName -notmatch '^\d{4}$') { return }
            $p = Join-Path $base $_.PSChildName
            $desc = (Get-ItemProperty -LiteralPath $p -Name 'DriverDesc' -ErrorAction SilentlyContinue).DriverDesc
            if ($desc -match 'Radeon|AMD') { RegSet $p 'EnableUlps' 0; RegSet $p 'EnableUlps_NA' '0' 'String'; $done++ }
        }
        if ($done -gt 0) { Log ('   ULPS disabled on ' + $done + ' Radeon adapter(s) (restart needed)') } else { Log '   no Radeon adapter registry key found' }
    } },
 @{ G='PERFORMANCE / FPS'; Id='msimode'; On=$true; T='GPU MSI mode (lower GPU latency)';
    D='Puts the graphics card in Message-Signaled Interrupt mode. Same thing the "MSI Utility" tool does - set here in the registry, no extra program needed. Needs a restart.';
    Run={
        $n = 0
        foreach ($g in (Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.PNPDeviceID -match '^PCI\\VEN_' })) {
            $base = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($g.PNPDeviceID)"
            if (Test-Path $base) {
                RegSet "$base\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties" 'MSISupported' 1
                $n++
            }
        }
        Log ("   MSI mode set for {0} GPU(s) (restart needed)" -f $n)
    } },
 @{ G='PERFORMANCE / FPS'; Id='ndu'; On=$true; T='Disable Ndu (network data usage) service';
    D='Turns off the Network Data Usage service, a known cause of a slow memory leak. Safe on a gaming PC. Reverted by Restore.';
    Run={ RegSet 'HKLM:\SYSTEM\CurrentControlSet\Services\Ndu' 'Start' 4 } },
 @{ G='PERFORMANCE / FPS'; Id='pagingexec'; On=($Hw.Ram -ge 8); T='Keep the kernel in RAM (DisablePagingExecutive)';
    D='Stops Windows paging kernel code to disk, for snappier response. Best with 8 GB+ RAM. Reverted by Restore. Needs a restart.';
    Run={ RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' 'DisablePagingExecutive' 1 } },

 @{ G='PERFORMANCE / FPS'; Id='powerthrottle'; On=$true; T='Disable CPU power throttling';
    D='Stops Windows throttling app CPU to save power, so games run at full speed. Reverted by Restore.';
    Run={ RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling' 'PowerThrottlingOff' 1 } },
 @{ G='PERFORMANCE / FPS'; Id='appresponse'; On=$true; T='Faster app close + menu response';
    D='Instant menus and quicker closing of hung apps (AutoEndTasks, lower kill timeouts). Safe everyday tweak.';
    Run={
        RegSet 'HKCU:\Control Panel\Desktop' 'AutoEndTasks' '1' 'String'
        RegSet 'HKCU:\Control Panel\Desktop' 'HungAppTimeout' '1000' 'String'
        RegSet 'HKCU:\Control Panel\Desktop' 'WaitToKillAppTimeout' '2000' 'String'
        RegSet 'HKCU:\Control Panel\Desktop' 'LowLevelHooksTimeout' '1000' 'String'
        RegSet 'HKCU:\Control Panel\Desktop' 'MenuShowDelay' '0' 'String'
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control' 'WaitToKillServiceTimeout' '2000' 'String'
    } },
 @{ G='PERFORMANCE / FPS'; Id='hibernate'; On=(-not $Hw.Laptop); T='Disable hibernation (frees disk space)';
    D='Turns off hibernation and deletes hiberfil.sys (often several GB). Off on laptops, since they use it for sleep.';
    Run={
        if ($Hw.Laptop) { Log '   laptop - kept (used for sleep)'; return }
        & powercfg -h off 2>$null
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' 'HibernateEnabled' 0
    } },
 @{ G='PERFORMANCE / FPS'; Id='automaint'; On=$false; T='ADVANCED: disable automatic maintenance';
    D='Stops Windows running scheduled maintenance (defrag, scans) on its own - no surprise mid-game slowdowns. Run them manually instead. Off by default.';
    Run={ RegSet 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance' 'MaintenanceDisabled' 1 } },
 @{ G='PERFORMANCE / FPS'; Id='startupmgr'; On=$false; T='Startup manager (choose what launches at boot)';
    D='Opens a list of everything that starts with Windows. Untick what you do not need to speed up boot. Fully reversible - re-tick and Apply. Disabled items are backed up.';
    Run={
        $disabledKey = 'HKCU:\Software\WEFIX\DisabledStartup'
        $bakFolder = Join-Path $BK 'DisabledStartup'
        $entries = New-Object System.Collections.Generic.List[object]
        foreach ($rp in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run') {
            if (Test-Path $rp) {
                $gp = Get-ItemProperty -Path $rp -ErrorAction SilentlyContinue
                foreach ($pr in $gp.PSObject.Properties) { if ($pr.Name -notmatch '^PS') { $entries.Add([pscustomobject]@{ Name = $pr.Name; Kind = 'reg'; Path = $rp; Value = $pr.Value; Enabled = $true }) } }
            }
        }
        foreach ($sf in "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup", "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup") {
            if (Test-Path $sf) { Get-ChildItem -Path $sf -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object { $entries.Add([pscustomobject]@{ Name = $_.Name; Kind = 'file'; Path = $_.FullName; Value = $sf; Enabled = $true }) } }
        }
        if (Test-Path $disabledKey) {
            $dg = Get-ItemProperty -Path $disabledKey -ErrorAction SilentlyContinue
            foreach ($pr in $dg.PSObject.Properties) { if ($pr.Name -notmatch '^PS') { $entries.Add([pscustomobject]@{ Name = $pr.Name; Kind = 'reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'; Value = $pr.Value; Enabled = $false }) } }
        }
        if (Test-Path $bakFolder) { Get-ChildItem -Path $bakFolder -File -ErrorAction SilentlyContinue | ForEach-Object { $entries.Add([pscustomobject]@{ Name = $_.Name; Kind = 'file'; Path = $_.FullName; Value = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"; Enabled = $false }) } }
        if ($entries.Count -eq 0) { [void][System.Windows.Forms.MessageBox]::Show('No startup programs found.', 'WEFIX - Startup manager'); return }
        $dlg = New-Object System.Windows.Forms.Form
        $dlg.Text = 'WEFIX - Startup manager'
        $dlg.ClientSize = New-Object System.Drawing.Size(560, 500)
        $dlg.StartPosition = 'CenterScreen'
        $dlg.BackColor = [System.Drawing.Color]::FromArgb(20, 24, 33)
        $dlg.ForeColor = [System.Drawing.Color]::White
        $lbl = New-Object System.Windows.Forms.Label
        $lbl.Text = 'Ticked = starts with Windows. Untick to disable (reversible: re-tick and Apply).'
        $lbl.SetBounds(12, 10, 536, 34)
        $clb = New-Object System.Windows.Forms.CheckedListBox
        $clb.SetBounds(12, 48, 536, 388)
        $clb.CheckOnClick = $true
        $clb.BackColor = [System.Drawing.Color]::FromArgb(28, 33, 44)
        $clb.ForeColor = [System.Drawing.Color]::White
        foreach ($e in $entries) { [void]$clb.Items.Add(($e.Name + '   [' + $e.Kind + ']'), [bool]$e.Enabled) }
        $ok = New-Object System.Windows.Forms.Button
        $ok.Text = 'Apply'; $ok.SetBounds(372, 450, 84, 34); $ok.DialogResult = 'OK'
        $cx = New-Object System.Windows.Forms.Button
        $cx.Text = 'Cancel'; $cx.SetBounds(464, 450, 84, 34); $cx.DialogResult = 'Cancel'
        $dlg.Controls.AddRange(@($lbl, $clb, $ok, $cx))
        $dlg.AcceptButton = $ok; $dlg.CancelButton = $cx
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Log '   startup manager: cancelled'; return }
        if (-not (Test-Path $disabledKey)) { New-Item -Path $disabledKey -Force | Out-Null }
        if (-not (Test-Path $bakFolder)) { New-Item -ItemType Directory -Path $bakFolder -Force | Out-Null }
        $dis = 0; $ena = 0
        for ($i = 0; $i -lt $entries.Count; $i++) {
            $e = $entries[$i]; $checked = $clb.GetItemChecked($i)
            if ($e.Enabled -and -not $checked) {
                try {
                    if ($e.Kind -eq 'reg') { RegSet $disabledKey $e.Name ([string]$e.Value) 'String'; Remove-ItemProperty -Path $e.Path -Name $e.Name -ErrorAction SilentlyContinue }
                    else { Move-Item -Path $e.Path -Destination (Join-Path $bakFolder (Split-Path $e.Path -Leaf)) -Force -ErrorAction SilentlyContinue }
                    $dis++; Log ('   disabled startup: ' + $e.Name)
                } catch {}
            } elseif (-not $e.Enabled -and $checked) {
                try {
                    if ($e.Kind -eq 'reg') { RegSet $e.Path $e.Name ([string]$e.Value) 'String'; Remove-ItemProperty -Path $disabledKey -Name $e.Name -ErrorAction SilentlyContinue }
                    else { Move-Item -Path $e.Path -Destination (Join-Path $e.Value (Split-Path $e.Path -Leaf)) -Force -ErrorAction SilentlyContinue }
                    $ena++; Log ('   re-enabled startup: ' + $e.Name)
                } catch {}
            }
        }
        Log ('   startup manager: ' + $dis + ' disabled, ' + $ena + ' re-enabled (restart to see effect)')
    } },
 @{ G='PERFORMANCE / FPS'; Id='obsprep'; On=$false; T='OBS / streaming prep (lower CPU while live)';
    D='Sets OBS to Above Normal priority (persistent) and turns on hardware GPU scheduling so streaming uses less CPU; also bumps OBS now if it is running. Tip: in OBS set Encoder to NVENC. Off by default - tick it if you stream. Reverted by Restore.';
    Run={
        foreach ($exe in 'obs64.exe', 'obs32.exe') {
            RegSet "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$exe\PerfOptions" 'CpuPriorityClass' 6
        }
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' 2
        Get-Process obs64, obs32 -ErrorAction SilentlyContinue | ForEach-Object { try { $_.PriorityClass = 'AboveNormal' } catch {} }
        if ($Hw.Gpu -match 'NVIDIA|GeForce|GTX|RTX') { Log '   NVIDIA GPU found - in OBS set Encoder to NVIDIA NVENC H.264 (Settings > Output) to move encoding off the CPU' }
        elseif ($Hw.Gpu -match 'Radeon|AMD') { Log '   AMD GPU found - in OBS set Encoder to AMD HW H.264 (AVC) (Settings > Output) to move encoding off the CPU' }
        else { Log '   no hardware encoder GPU - in OBS use x264 preset veryfast at 720p to keep CPU down' }
        Log '   OBS set to Above Normal priority; hardware GPU scheduling on (restart needed)'
        $threads = 0
        try { $threads = [int](Get-CimInstance Win32_Processor | Measure-Object -Property NumberOfLogicalProcessors -Sum).Sum } catch {}
        if ($threads -gt 0 -and $threads -le 4) {
            $lt = "Your CPU has only $threads thread(s), so streaming + gaming together is tight and can drop frames.`n`nTo stop frame drops while live:`n  - OBS Encoder = your GPU encoder: NVIDIA NVENC or AMD HW H.264 / AVC (NOT x264)`n  - Cap in-game FPS (NVIDIA Control Panel, or Radeon Chill / Max FPS)`n  - Enable XMP / DOCP / EXPO in BIOS so RAM runs at full speed`n  - Stream at 720p, not 1080p (saves GPU + VRAM)`n  - Close Chrome and extra apps before going live`n`nA GPU encoder + DOCP usually fix it on their own."
            [void][System.Windows.Forms.MessageBox]::Show($lt, 'WEFIX - Low-thread CPU + streaming', 'OK', 'Warning')
            Log ('   NOTE: low-thread CPU (' + $threads + ' threads) - NVENC + 720p strongly recommended for streaming')
        }
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='tcp'; On=$true; T='TCP stack tuning';
    D='Receive scaling on, ECN/timestamps/RSC off. Less buffering delay, steadier ping.';
    Run={
        & netsh int tcp set global autotuninglevel=normal
        & netsh int tcp set global rss=enabled
        & netsh int tcp set global ecn=disabled
        & netsh int tcp set global timestamps=disabled
        & netsh int tcp set global rsc=disabled
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='throttle'; On=$true; T='Remove network throttling';
    D='Windows limits network packet rate while multimedia plays. This switches that limit off.';
    Run={
        RegSet 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' 'NetworkThrottlingIndex' 0xffffffff
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='nic'; On=$true; T='Network adapter: power saving off';
    D='Stops the adapter sleeping or throttling (also Energy-Efficient Ethernet). Fixes random lag spikes and drops.';
    Run={
        Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
            $nm = $_.Name
            $pnp = $_.PnPDeviceID
            try {
                Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction Stop | Where-Object { $_.InstanceName -like ($pnp + '*') } | ForEach-Object { Set-CimInstance -InputObject $_ -Property @{ Enable = $false } }
            } catch {}
            Get-NetAdapterAdvancedProperty -Name $nm -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -match 'Energy.Efficient|Green Ethernet|Advanced EEE|Power Saving|Ultra Low Power|Gigabit Lite|^EEE' } | ForEach-Object {
                $set = $false
                foreach ($dv in 'Disabled', 'Off', 'No', 'Maximum Performance') {
                    if (-not $set) { try { Set-NetAdapterAdvancedProperty -Name $nm -DisplayName $_.DisplayName -DisplayValue $dv -ErrorAction Stop; $set = $true } catch {} }
                }
                if (-not $set -and $_.RegistryKeyword) { try { Set-NetAdapterAdvancedProperty -Name $nm -RegistryKeyword $_.RegistryKeyword -RegistryValue 0 -ErrorAction Stop } catch {} }
            }
        }
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='mtu'; On=$false; T='Auto-find + set best MTU (anti-fragmentation)';
    D='Tests packet sizes to find the largest that does not fragment, then sets your adapter MTU to match. Can steady a flaky connection and cut packet loss. Affects the whole adapter, not one game. Reverted by Restore. Off by default.';
    Run={
        $b = Load-SvcBackup
        $adapters = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' })
        if ($adapters.Count -eq 0) { Log '   ! no active network adapter found'; return }
        Log '   finding best MTU (testing packet sizes to 8.8.8.8, about 10s)...'
        $payload = Invoke-Pumped {
            param($target)
            $lo = 1300; $hi = 1472; $best = 0
            while ($lo -le $hi) {
                $mid = [int](($lo + $hi) / 2)
                $r = & ping $target -f -l $mid -n 1 -w 1000 2>$null | Out-String
                if ($r -match 'TTL=' -and $r -notmatch 'fragment') { $best = $mid; $lo = $mid + 1 } else { $hi = $mid - 1 }
            }
            $best
        } '8.8.8.8' 60
        if (-not $payload -or ([int]$payload) -lt 1300) { Log '   ! could not measure MTU (no ping reply / ICMP blocked) - MTU left unchanged'; return }
        $mtu = [int]$payload + 28
        if ($mtu -gt 1500) { $mtu = 1500 }
        Log ('   best payload ' + $payload + ' bytes  ->  MTU ' + $mtu)
        foreach ($a in $adapters) {
            $nm = $a.Name
            try {
                $cur = (Get-NetIPInterface -InterfaceAlias $nm -AddressFamily IPv4 -ErrorAction Stop).NlMtu
                if (-not $b.Mtu.ContainsKey($nm)) { $b.Mtu[$nm] = [int]$cur }
            } catch {}
            & netsh interface ipv4 set subinterface "$nm" mtu=$mtu store=persistent 2>&1 | Out-Null
            Log ('   ' + $nm + ' : MTU set to ' + $mtu + ' (restart recommended)')
        }
        Save-SvcBackup $b
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='nagle'; On=$true; T='Disable Nagle delay (TCP)';
    D='Sends small TCP packets immediately. Helps launchers/chat; game UDP traffic is unaffected.';
    Run={
        Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' -ErrorAction SilentlyContinue | ForEach-Object {
            $p = Get-ItemProperty $_.PSPath
            if ($p.DhcpIPAddress -or ($p.IPAddress -and $p.IPAddress -ne '0.0.0.0')) {
                RegSet $_.PSPath 'TcpAckFrequency' 1
                RegSet $_.PSPath 'TCPNoDelay' 1
            }
        }
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='dnsflush'; On=$true; T='Flush DNS + ARP cache';
    D='Clears stale network lookups that can cause connection hiccups.';
    Run={
        & ipconfig /flushdns
        & netsh interface ip delete arpcache
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='dnsset'; On=$true; T='Fast DNS (Cloudflare 1.1.1.1)';
    D='Faster name lookups for launchers and matchmaking. Restore button puts your original DNS back.';
    Run={
        Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
            Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses '1.1.1.1', '1.0.0.1'
        }
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='do'; On=$true; T='Stop Windows uploading updates to others';
    D='Turns off Delivery Optimization peer sharing, which can eat your upload and cause lag/packet loss.';
    Run={
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' 'DODownloadMode' 0
        RegSet 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Settings' 'DownloadMode' 0
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='netpriority'; On=$true; T='Reinforce network name-resolution priority';
    D='Makes Windows prefer local / hosts / DNS lookups in the fastest order (the TCP Optimizer "Host Resolution Priority" values). Reverted by Restore.';
    Run={
        $k = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider'
        RegSet $k 'LocalPriority' 4
        RegSet $k 'HostsPriority' 5
        RegSet $k 'DnsPriority' 6
        RegSet $k 'NetbtPriority' 7
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='tcpadv'; On=$true; T='Advanced TCP tuning (TCP Optimizer)';
    D='Scaling heuristics off, CTCP congestion control, TCP Chimney off - the SpeedGuide TCP Optimizer "optimal" network settings.';
    Run={
        & netsh int tcp set heuristics disabled | Out-Null
        & netsh int tcp set global chimney=disabled 2>$null | Out-Null
        try { Set-NetTCPSetting -SettingName Internet -CongestionProvider CTCP -ErrorAction Stop } catch { & netsh int tcp set supplemental Internet congestionprovider=ctcp 2>$null | Out-Null }
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='tcpports'; On=$true; T='More ephemeral ports + faster port reuse';
    D='MaxUserPort 65534 and TcpTimedWaitDelay 30 - lets Windows open more connections and reuse ports faster. Reverted by Restore.';
    Run={
        $k = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters'
        RegSet $k 'MaxUserPort' 65534
        RegSet $k 'TcpTimedWaitDelay' 30
    } },
 @{ G='NETWORK: PING / LATENCY / PACKET LOSS'; Id='winsock'; On=$false; T='ADVANCED: reset Winsock + IP stack';
    D='Fixes corrupt network settings. Needs a restart and may reset VPN/proxy setups. Off by default.';
    Run={
        & netsh winsock reset
        & netsh int ip reset
    } },

 @{ G='GAMES: VALORANT / GTA V / FIVEM / PUBG'; Id='gfx'; On=$true; T='GTA V + FiveM graphics preset';
    D='Writes a low-lag graphics preset for your profile into FiveM and GTA V settings (backed up first).';
    Run={
        $tier = Get-Tier
        Log "   preset: $tier"
        $n = 0
        foreach ($f in @($GfxFiveM, $GfxGta)) { if (Test-Path $f) { Apply-Xml $f $G[$tier]; $n++ } }
        if ($n -eq 0) { Log '   settings file not found: start FiveM once, close it, then run again' }
    } },
 @{ G='GAMES: VALORANT / GTA V / FIVEM / PUBG'; Id='pubg'; On=$true; T='PUBG competitive graphics preset';
    D='Shadows, foliage, effects + post-processing low for FPS; anti-aliasing + view distance kept up so enemies are easier to spot. Backed up first.';
    Run={
        $tier = Get-Tier
        Log "   preset: $tier"
        Apply-Pubg $PG[$tier]
    } },
 @{ G='GAMES: VALORANT / GTA V / FIVEM / PUBG'; Id='pubgx'; On=$true; T='PUBG display, render scale, FPS cap + looting fix';
    D='True Fullscreen, Render Scale 100 (sharp enemies), FPS cap = your refresh rate + 3 (steadier frames), inventory character render off (no drops while looting).';
    Run={ Apply-PubgExtras } },
 @{ G='GAMES: VALORANT / GTA V / FIVEM / PUBG'; Id='flags'; On=$true; T='Force GPU + fullscreen flags (all 4 games)';
    D='Runs Valorant, FiveM, GTA V and PUBG on the fast GPU and disables fullscreen optimization. Never touches Vanguard or BattlEye.';
    Run={
        $exes = Find-GameExes
        if ($exes.Count -eq 0) { Log '   no game installs found' }
        foreach ($e in $exes) { Set-ExeFlags $e }
    } },
 @{ G='GAMES: VALORANT / GTA V / FIVEM / PUBG'; Id='gpuprio'; On=$true; T='GPU + game process high priority';
    D='Max GPU priority for games, hardware GPU scheduling on, GTA V / FiveM / PUBG always start at High priority. Valorant is left to Vanguard.';
    Run={
        $mm = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games'
        RegSet $mm 'GPU Priority' 8
        RegSet $mm 'Priority' 6
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' 2
        foreach ($n in $GamePrioExes) {
            $k = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$n\PerfOptions"
            RegSet $k 'CpuPriorityClass' 3
            RegSet $k 'IoPriority' 3
        }
        Log '   GPU priority 8, hardware GPU scheduling on (restart needed; ignored on GPUs that do not support it)'
    } },
 @{ G='KEYBOARD + MOUSE (KBM) LATENCY'; Id='csrss'; On=$true; T='KBM driver priority high (CSRSS)';
    D='Raises CPU + I/O priority of csrss.exe, which handles keyboard/mouse input. Lowers input latency. Reverted by Restore.';
    Run={
        $k = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions'
        RegSet $k 'CpuPriorityClass' 4
        RegSet $k 'IoPriority' 3
    } },
 @{ G='KEYBOARD + MOUSE (KBM) LATENCY'; Id='kbdaccess'; On=$true; T='Disable Sticky / Filter / Toggle keys';
    D='Turns off the accessibility key pop-ups (Shift x5 Sticky Keys, etc) that interrupt games, plus fast key repeat. No more accidental pop-ups mid-game.';
    Run={
        RegSet 'HKCU:\Control Panel\Keyboard' 'KeyboardDelay' '0' 'String'
        RegSet 'HKCU:\Control Panel\Keyboard' 'KeyboardSpeed' '31' 'String'
        RegSet 'HKCU:\Control Panel\Accessibility\Keyboard Response' 'Flags' '122' 'String'
        RegSet 'HKCU:\Control Panel\Accessibility\ToggleKeys' 'Flags' '58' 'String'
        RegSet 'HKCU:\Control Panel\Accessibility\StickyKeys' 'Flags' '506' 'String'
        RegSet 'HKCU:\Control Panel\Accessibility\MouseKeys' 'Flags' '0' 'String'
    } },
 @{ G='KEYBOARD + MOUSE (KBM) LATENCY'; Id='usbpower'; On=$true; T='Disable USB power saving (per controller)';
    D='Stops USB controllers from suspending ports (selective suspend, idle D3). Prevents the mouse/keyboard "waking up" lag. Reverted by Restore.';
    Run={
        foreach ($u in (Get-CimInstance Win32_USBController -ErrorAction SilentlyContinue)) {
            $dp = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($u.PNPDeviceID)\Device Parameters"
            if ($u.PNPDeviceID -match '^PCI\\VEN_' -and (Test-Path $dp)) {
                foreach ($v in 'AllowIdleIrpInD3', 'D3ColdSupported', 'DeviceSelectiveSuspended', 'EnableSelectiveSuspend', 'EnhancedPowerManagementEnabled', 'SelectiveSuspendEnabled', 'SelectiveSuspendOn') {
                    RegSet $dp $v 0
                }
            }
        }
        RegSet 'HKLM:\SYSTEM\CurrentControlSet\Services\USB' 'DisableSelectiveSuspend' 1
        Log '   USB power saving off (restart needed)'
    } },

 @{ G='WINDOWS CACHE'; Id='usertemp'; On=$true; Clean='win'; T='User temp files (%temp%)';
    D='Empties your %temp% folder. Files in use by open apps are skipped automatically.';
    Run={ Add-Freed (Clear-Folder $env:TEMP) } },
 @{ G='WINDOWS CACHE'; Id='systemp'; On=$true; Clean='win'; T='System temp + crash dumps';
    D='Empties C:\Windows\Temp and old app crash dumps.';
    Run={
        Add-Freed (Clear-Folder "$env:SystemRoot\Temp")
        Add-Freed (Clear-Folder (Join-Path $env:LOCALAPPDATA 'CrashDumps'))
    } },
 @{ G='WINDOWS CACHE'; Id='prefetch'; On=$true; Clean='win'; T='Prefetch';
    D='Clears C:\Windows\Prefetch. Windows rebuilds it; the first launch of each app is a little slower once.';
    Run={ Add-Freed (Clear-Folder "$env:SystemRoot\Prefetch") } },
 @{ G='WINDOWS CACHE'; Id='wucache'; On=$true; Clean='win'; T='Windows Update download cache';
    D='Deletes update files Windows already installed (SoftwareDistribution\Download). Often several GB. Updates still work.';
    Run={
        Stop-Service -Name @('wuauserv', 'bits') -Force -ErrorAction SilentlyContinue
        Add-Freed (Clear-Folder "$env:SystemRoot\SoftwareDistribution\Download")
        Start-Service -Name @('bits', 'wuauserv') -ErrorAction SilentlyContinue
    } },
 @{ G='WINDOWS CACHE'; Id='shadercache'; On=$false; Clean='win'; T='ADVANCED: DirectX / NVIDIA shader cache';
    D='Use after a GPU driver update if games stutter. Games rebuild shaders, so the first match may stutter. Off by default.';
    Run={
        Add-Freed (Clear-Folder (Join-Path $env:LOCALAPPDATA 'D3DSCache'))
        Add-Freed (Clear-Folder (Join-Path $env:LOCALAPPDATA 'NVIDIA\DXCache'))
        Add-Freed (Clear-Folder (Join-Path $env:LOCALAPPDATA 'NVIDIA\GLCache'))
        Add-Freed (Clear-Folder (Join-Path $env:LOCALAPPDATA 'AMD\DxCache'))
    } },
 @{ G='WINDOWS CACHE'; Id='recycle'; On=$false; Clean='win'; T='ADVANCED: empty the Recycle Bin';
    D='Permanently deletes everything in the Recycle Bin on every drive. Check it first. Off by default.';
    Run={
        $b = Get-RecycleBytes
        try { Clear-RecycleBin -Force -ErrorAction Stop; Add-Freed $b; Log ("   Recycle Bin emptied ({0})" -f (Fmt-Size $b)) } catch { Log '   Recycle Bin already empty' }
    } },

 @{ G='FIVEM CACHE'; Id='fivemserver'; On=$false; Clean='fivem'; T='FiveM server cache';
    D='Clears server-cache, server-cache-priv and nui-storage. Fixes stutter, texture loss and join crashes.';
    Run={
        if (Test-FiveMRunning) { Log '   FiveM is running - close it first, skipped'; return }
        foreach ($d in 'server-cache', 'server-cache-priv', 'nui-storage') {
            Add-Freed (Clear-Folder (Join-Path $FiveMDir "FiveM.app\data\$d"))
        }
    } },
 @{ G='FIVEM CACHE'; Id='fivemcache'; On=$false; Clean='fivem'; T='FiveM cache, logs + crash files';
    D='Clears FiveM data\cache (keeps the "game" folder so nothing re-downloads), logs and crash dumps.';
    Run={
        if (Test-FiveMRunning) { Log '   FiveM is running - close it first, skipped'; return }
        Add-Freed (Clear-Folder (Join-Path $FiveMDir 'FiveM.app\data\cache') @('game'))
        Add-Freed (Clear-Folder (Join-Path $FiveMDir 'FiveM.app\logs'))
        Add-Freed (Clear-Folder (Join-Path $FiveMDir 'FiveM.app\crashes'))
    } },
 @{ G='FIVEM CACHE'; Id='fivemfull'; On=$false; Clean='fivem'; T='ADVANCED: FiveM full reset (game cache too)';
    D='Also deletes data\cache\game. Fixes stubborn crashes, but FiveM re-downloads its game files (can be several GB). Off by default.';
    Run={
        if (Test-FiveMRunning) { Log '   FiveM is running - close it first, skipped'; return }
        Add-Freed (Clear-Folder (Join-Path $FiveMDir 'FiveM.app\data\cache'))
    } },

 @{ G='FIVEM ERROR FIXES'; Id='fivemfw'; On=$true; T='Allow FiveM + GTA through the firewall';
    D='Fixes handshake / "failed to connect" / connection error codes. Adds Windows Firewall allow rules for FiveM and GTA5. Removed by Restore.';
    Run={
        $exes = @(Join-Path $FiveMDir 'FiveM.exe') + @(Find-GameExes | Where-Object { $_ -match 'FiveM|GTA5' })
        $exes = @($exes | Where-Object { Test-Path $_ } | Select-Object -Unique)
        if ($exes.Count -eq 0) { Log '   FiveM / GTA not found'; return }
        foreach ($e in $exes) {
            foreach ($dir in 'Inbound', 'Outbound') {
                $nm = "WEFIX $([IO.Path]::GetFileName($e)) $dir"
                if (-not (Get-NetFirewallRule -DisplayName $nm -ErrorAction SilentlyContinue)) {
                    New-NetFirewallRule -DisplayName $nm -Direction $dir -Program $e -Action Allow -Profile Any -ErrorAction SilentlyContinue | Out-Null
                }
            }
        }
        Log ("   firewall allow rules added for {0} file(s)" -f $exes.Count)
    } },
 @{ G='FIVEM ERROR FIXES'; Id='fivemav'; On=$true; T='Stop antivirus deleting FiveM files';
    D='Adds a Windows Defender exclusion for the FiveM folder. Fixes FilePathOpenFailed, missing DLLs and files vanishing after an update. Removed by Restore.';
    Run={
        if (-not (Test-Path $FiveMDir)) { Log '   FiveM not installed'; return }
        try { Add-MpPreference -ExclusionPath $FiveMDir -ErrorAction Stop; Log '   FiveM folder excluded from Defender' } catch { Log '   skipped (third-party antivirus or policy)' }
    } },
 @{ G='FIVEM ERROR FIXES'; Id='fivemblack'; On=$true; T='Fix FiveM/GTA black screen on alt-tab (minimise)';
    D='Stops the ~5 second black screen when you alt-tab or minimise FiveM / GTA V. Disables MPO (the usual cause) and sets the games to fast fullscreen flags. Tip: set Screen Type to Borderless in game (see Guides). Reverted by Restore.';
    Run={
        RegSet 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode' 5
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' 'AllowGameDVR' 0
        $exes = @(Join-Path $FiveMDir 'FiveM.exe') + @(Find-GameExes | Where-Object { $_ -match 'FiveM|GTA5' })
        foreach ($e in ($exes | Where-Object { Test-Path $_ } | Select-Object -Unique)) { Set-ExeFlags $e }
        Log '   MPO off + Game DVR forced off + fullscreen flags set. In GTA/FiveM set Screen Type = Borderless for instant alt-tab (see Guides).'
    } },
 @{ G='FIVEM ERROR FIXES'; Id='fivemcachexml'; On=$false; T='Force FiveM to re-verify files (caches.xml)';
    D='Deletes caches.xml so FiveM re-checks its files next launch. Fixes "couldnt load component" and corrupt-cache error codes. Off by default.';
    Run={
        if (Test-FiveMRunning) { Log '   FiveM is running - close it first, skipped'; return }
        foreach ($f in 'FiveM.app\caches.xml', 'FiveM.app\data\cache\caches.xml') {
            $fp = Join-Path $FiveMDir $f
            if (Test-Path $fp) { Remove-Item $fp -Force -ErrorAction SilentlyContinue; Log "   deleted $f" }
        }
    } },
 @{ G='FIVEM ERROR FIXES'; Id='pagefile'; On=$false; T='ADVANCED: let Windows manage the pagefile';
    D='Fixes FiveM "out of memory" / sysmem error codes caused by a disabled or tiny pagefile. Needs a restart. Off by default.';
    Run={
        try {
            $c = Get-CimInstance Win32_ComputerSystem
            if (-not $c.AutomaticManagedPagefile) {
                Get-CimInstance Win32_ComputerSystem | Set-CimInstance -Property @{ AutomaticManagedPagefile = $true } -ErrorAction Stop
                Log '   Windows will manage the pagefile (restart needed)'
            } else { Log '   pagefile is already managed by Windows' }
        } catch { Log '   ! could not change the pagefile setting' }
    } },

 @{ G='100% CPU USAGE FIX'; Id='sysmain'; On=$true; T='SysMain (Superfetch) off';
    D='Stops background preloading that often causes 100% CPU / disk on low-RAM PCs and HDDs.';
    Run={
        Stop-Service SysMain -Force -ErrorAction SilentlyContinue
        Set-Service SysMain -StartupType Disabled -ErrorAction SilentlyContinue
    } },
 @{ G='100% CPU USAGE FIX'; Id='compattel'; On=$true; T='Compatibility telemetry tasks off';
    D='Disables CompatTelRunner / Appraiser scheduled tasks, a well-known cause of random CPU spikes.';
    Run={
        Stop-Process -Name CompatTelRunner -Force -ErrorAction SilentlyContinue
        foreach ($t in $CpuTasks) {
            try { Disable-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction Stop | Out-Null } catch {}
        }
    } },
 @{ G='100% CPU USAGE FIX'; Id='defender'; On=$true; T='Limit Defender scan CPU to 20%';
    D='Defender stays fully on; background scans just use less CPU (MsMpEng spikes). Real-time protection untouched.';
    Run={
        try { Set-MpPreference -ScanAvgCPULoadFactor 20 -ErrorAction Stop } catch { Log '   skipped (third-party antivirus or Defender policy)' }
    } },
 @{ G='100% CPU USAGE FIX'; Id='browserbg'; On=$true; T='Stop Edge + Chrome running in background';
    D='Browsers keep processes alive after you close them. This stops that and Edge startup boost.';
    Run={
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'BackgroundModeEnabled' 0
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'StartupBoostEnabled' 0
        RegSet 'HKLM:\SOFTWARE\Policies\Google\Chrome' 'BackgroundModeEnabled' 0
    } },
 @{ G='100% CPU USAGE FIX'; Id='search'; On=$false; T='ADVANCED: Windows Search indexing off';
    D='Stops SearchIndexer CPU load. Start-menu search still works, but file search is slower. Off by default.';
    Run={
        Stop-Service WSearch -Force -ErrorAction SilentlyContinue
        Set-Service WSearch -StartupType Disabled -ErrorAction SilentlyContinue
    } },

 @{ G='LATENCY TWEAKS (ADVANCED)'; Id='adspotlight'; On=$true; T='Extra ad / Spotlight / suggestion blocking';
    D='Stronger policy keys to kill Windows Spotlight, tips, third-party app suggestions and the advertising ID.';
    Run={
        RegSet 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsConsumerFeatures' 1
        RegSet 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableThirdPartySuggestions' 1
        RegSet 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableTailoredExperiencesWithDiagnosticData' 1
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsConsumerFeatures' 1
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 0
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PenWorkspace' 'PenWorkspaceAppSuggestionsEnabled' 0
        foreach ($v in 'AllowWindowsSpotlight', 'AllowThirdPartySuggestionsInWindowsSpotlight', 'AllowWindowsTips', 'AllowSpotlightCollection') {
            RegSet 'HKLM:\SOFTWARE\Microsoft\PolicyManager\default\Experience' $v 0
        }
    } },
 @{ G='LATENCY TWEAKS (ADVANCED)'; Id='mpo'; On=$false; T='Disable MPO (fix flicker / stutter)';
    D='Turns off Multi-Plane Overlay. Common fix for flickering, black flashes and stutter on multi-monitor / G-Sync. Toggle off (Restore) if it does not help.';
    Run={ RegSet 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode' 5 } },
 @{ G='LATENCY TWEAKS (ADVANCED)'; Id='cstates'; On=(-not $Hw.Laptop); T='Disable CPU C-states / standby';
    D='Keeps the CPU at full speed for lower latency (SUB_PROCESSOR min 100%, no standby). More heat + power. Off by default on laptops.';
    Run={
        if ($Hw.Laptop) { Log '   laptop detected - skipped to avoid heat / battery drain'; return }
        & powercfg -setacvalueindex scheme_current SUB_SLEEP AWAYMODE 0
        & powercfg -setacvalueindex scheme_current SUB_SLEEP ALLOWSTANDBY 0
        & powercfg -setacvalueindex scheme_current SUB_SLEEP HYBRIDSLEEP 0
        & powercfg -setacvalueindex scheme_current SUB_PROCESSOR PROCTHROTTLEMIN 100
        & powercfg /setactive SCHEME_CURRENT
    } },
 @{ G='LATENCY TWEAKS (ADVANCED)'; Id='netbios'; On=$true; T='Disable NetBIOS over TCP/IP';
    D='Turns off an old file-sharing protocol on every network adapter. Slightly less network overhead; safe for gaming PCs.';
    Run={
        Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces' -ErrorAction SilentlyContinue | ForEach-Object { RegSet $_.PSPath 'NetbiosOptions' 2 }
    } },
 @{ G='LATENCY TWEAKS (ADVANCED)'; Id='buffernbl'; On=$true; T='Disable NDIS buffer-list tracking';
    D='Turns off a network-driver debug feature (TrackNblOwner). Small reduction in network stack overhead.';
    Run={ RegSet 'HKLM:\SYSTEM\CurrentControlSet\Services\NDIS\Parameters' 'TrackNblOwner' 0 } },
 @{ G='LATENCY TWEAKS (ADVANCED)'; Id='devpower'; On=$false; T='Disable power saving on ALL devices';
    D='Stops every device (not just the network card) sleeping to save power. Lower latency, more idle power use. Off by default.';
    Run={
        Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue | ForEach-Object { try { Set-CimInstance -InputObject $_ -Property @{ Enable = $false } -ErrorAction Stop } catch {} }
        Log '   device power saving off'
    } },
 @{ G='LATENCY TWEAKS (ADVANCED)'; Id='hosts'; On=$false; T='Block Dropbox / Spotify telemetry (hosts file)';
    D='Adds telemetry domains to the hosts file so they resolve nowhere. Removed by Restore. Off by default.';
    Run={
        $hp = "$env:WINDIR\System32\drivers\etc\hosts"
        $doms = 'telemetry.dropbox.com', 'telemetry.v.dropbox.com', 'spclient.wg.spotify.com'
        try {
            if (Test-Path $hp) { try { (Get-Item $hp -Force).Attributes = 'Normal' } catch {} }
            $cur = ''; if (Test-Path $hp) { $cur = Get-Content $hp -Raw -ErrorAction SilentlyContinue }
            $add = @(); foreach ($d in $doms) { if ($cur -notmatch [regex]::Escape($d)) { $add += "0.0.0.0 $d `# WEFIX" } }
            if ($add.Count -gt 0) { Add-Content -Path $hp -Value $add -ErrorAction Stop }
            $chk = ''; if (Test-Path $hp) { $chk = Get-Content $hp -Raw -ErrorAction SilentlyContinue }
            if ($chk -match 'spclient\.wg\.spotify\.com') { Log '   telemetry domains blocked in hosts file' }
            else { Log '   ! hosts file not written - allow it in Windows Security > Controlled folder access' }
        } catch {
            Log '   ! could not write hosts file (Controlled Folder Access or antivirus is blocking it)'
        }
    } },

 @{ G='LATENCY TWEAKS (ADVANCED)'; Id='timers'; On=$false; T='ADVANCED: timer tweaks (dynamic tick / HPET)';
    D='Disables dynamic tick and forces the platform tick. HIT OR MISS - helps some PCs, causes stutter on others. Test it, Restore if worse. Needs a restart. Off by default.';
    Run={
        & bcdedit /set disabledynamictick yes | Out-Null
        & bcdedit /deletevalue useplatformclock 2>$null | Out-Null
        & bcdedit /set useplatformtick yes | Out-Null
        Log '   timer tweaks applied (restart needed; Restore reverts if it feels worse)'
    } },
 @{ G='SECURITY TRADE-OFFS (RISKY - OFF BY DEFAULT)'; Id='vbs'; On=$false; T='Disable VBS / Isolated User Mode';
    D='Turns off Virtualization-Based Security (isolatedcontext). Can raise FPS on some CPUs, but LOWERS Windows security. Needs a restart. Off by default.';
    Run={ & bcdedit /set isolatedcontext No | Out-Null; Log '   VBS isolated user mode off (restart needed)' } },
 @{ G='SECURITY TRADE-OFFS (RISKY - OFF BY DEFAULT)'; Id='dmaprotect'; On=$false; T='Disable DMA memory protection';
    D='Turns off VBS launch + external-DMA protection. Small latency win, but REMOVES a defence against physical attacks. Needs a restart. Off by default.';
    Run={
        & bcdedit /set vsmlaunchtype Off | Out-Null
        & bcdedit /set vm No | Out-Null
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\FVE' 'DisableExternalDMAUnderLock' 0
        Log '   DMA / VBS protection off (restart needed)'
    } },
 @{ G='SECURITY TRADE-OFFS (RISKY - OFF BY DEFAULT)'; Id='kernelmit'; On=$false; T='Disable kernel memory mitigations';
    D='Turns off kernel exploit mitigations for a small latency gain. LOWERS security against malware. Needs a restart. Off by default.';
    Run={ & bcdedit /set allowedinmemorysettings 0x0 | Out-Null; Log '   kernel memory mitigations off (restart needed)' } },
 @{ G='SECURITY TRADE-OFFS (RISKY - OFF BY DEFAULT)'; Id='autologgers'; On=$false; T='Disable Windows event / trace logging';
    D='Turns off background ETW autologgers (event log, Wi-Fi, spooler traces). Frees a little CPU/disk but breaks Event Viewer and troubleshooting. Off by default.';
    Run={
        foreach ($sname in 'EventLog-System', 'EventLog-Application', 'WiFiSession', 'LwtNetLog', 'SpoolerLogger', 'SetupPlatform') {
            RegSet "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\$sname" 'Start' 0
        }
        Log '   event / trace autologgers off (restart needed)'
    } },

 @{ G='REPAIR / HEALTH'; Id='logson'; On=$false; Repair=$true; T='Turn Windows event / trace logging back ON';
    D='Re-enables Windows event log + trace autologgers (Event Viewer, Wi-Fi, spooler). Run this if logging was ever switched off. Safe - only turns logging on.';
    Run={
        foreach ($sname in 'EventLog-System', 'EventLog-Application', 'WiFiSession', 'LwtNetLog', 'SpoolerLogger', 'SetupPlatform') {
            RegSet "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\$sname" 'Start' 1
        }
        try { Set-Service -Name 'EventLog' -StartupType Automatic -ErrorAction Stop } catch {}
        try { Start-Service -Name 'EventLog' -ErrorAction SilentlyContinue } catch {}
        Log '   Windows event / trace logging turned back ON (restart needed)'
    } },
 @{ G='REPAIR / HEALTH'; Id='ddunv'; On=$false; T='Clean-remove NVIDIA driver (DDU-style)';
    D='Fully removes the NVIDIA display driver and its leftovers (packages, folders, registry) so you can install a fresh one. Asks first and makes a restore point. NVIDIA only. After it finishes, RESTART and install the new driver.';
    Run={
        if ($Hw.Gpu -notmatch 'NVIDIA|GeForce|GTX|RTX') { Log '   no NVIDIA GPU detected - skipped'; return }
        $msg = "Clean-remove the NVIDIA display driver (DDU-style)?`n`nBefore continuing:`n  1. Download the driver you will reinstall (keep it offline).`n  2. Save your work.`n`nThe screen may flicker or drop to low resolution during removal. When it finishes, RESTART and install the fresh driver.`n`nA restore point is made first."
        $ans = [System.Windows.Forms.MessageBox]::Show($msg, 'WEFIX - Clean NVIDIA driver', 'YesNo', 'Warning', 'Button2')
        if ("$ans" -ne 'Yes') { Log '   NVIDIA driver removal cancelled.'; return }
        New-WefixRestorePoint 'before NVIDIA driver removal'
        Log '[*] Clean-removing NVIDIA driver (please wait)...'
        foreach ($svc in 'NVDisplay.ContainerLocalSystem', 'NvContainerLocalSystem', 'nvagent', 'NvTelemetryContainer') { try { Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue } catch {} }
        foreach ($pn in 'nvcontainer', 'nvsphelper64', 'nvtelemetrycontainer') { Get-Process -Name $pn -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue }
        [System.Windows.Forms.Application]::DoEvents()
        $n = Invoke-Pumped {
            $count = 0; $cur = ''
            foreach ($l in (& pnputil.exe /enum-drivers)) {
                if ($l -match 'Published Name\s*:\s*(oem\d+\.inf)') { $cur = $Matches[1] }
                elseif ($cur -and $l -match 'Provider Name\s*:\s*(.+?)\s*$' -and $Matches[1] -match 'NVIDIA') { & pnputil.exe /delete-driver $cur /uninstall /force 2>&1 | Out-Null; $count++; $cur = '' }
            }
            $count
        } $null 240
        if ([int]$n -gt 0) {
            foreach ($p in @("$env:ProgramFiles\NVIDIA Corporation", "${env:ProgramFiles(x86)}\NVIDIA Corporation", "$env:ProgramData\NVIDIA Corporation", "$env:ProgramData\NVIDIA")) { if (Test-Path $p) { try { Remove-Item $p -Recurse -Force -ErrorAction SilentlyContinue } catch {} } }
            foreach ($rk in 'HKLM:\SOFTWARE\NVIDIA Corporation', 'HKLM:\SOFTWARE\WOW6432Node\NVIDIA Corporation') { if (Test-Path $rk) { try { Remove-Item $rk -Recurse -Force -ErrorAction SilentlyContinue } catch {} } }
            Log ('   removed ' + $n + ' NVIDIA driver package(s) + folders + registry')
            [System.Windows.Forms.MessageBox]::Show("NVIDIA driver removed ($n package(s)).`n`nRESTART the PC now, then install the fresh driver you downloaded.`n`nLow screen resolution until then is normal.", 'WEFIX - NVIDIA driver removed', 'OK', 'Information') | Out-Null
        } else {
            Log '   no NVIDIA driver packages matched - nothing removed'
            [System.Windows.Forms.MessageBox]::Show("No NVIDIA driver packages were found to remove.`n`nIf the driver is still present, use DDU in Safe Mode for a full clean.", 'WEFIX - NVIDIA driver', 'OK', 'Warning') | Out-Null
        }
    } },
 @{ G='REPAIR / HEALTH'; Id='dismcheck'; On=$false; Repair=$true; T='DISM - quick health check';
    D='Checks the Windows image for corruption without fixing. Fast. Run this first if Windows acts up.';
    Cmd='DISM /Online /Cleanup-Image /ScanHealth' },
 @{ G='REPAIR / HEALTH'; Id='dismrestore'; On=$true; Repair=$true; T='DISM - repair Windows image';
    D='Downloads clean copies from Windows Update and repairs the system image. Needs internet. 5-20 min.';
    Cmd='DISM /Online /Cleanup-Image /RestoreHealth' },
 @{ G='REPAIR / HEALTH'; Id='sfc'; On=$true; Repair=$true; T='SFC - fix corrupt system files';
    D='System File Checker repairs damaged Windows files (fixes crashes, errors, broken features). Run after DISM. 5-15 min.';
    Cmd='sfc /scannow' },
 @{ G='REPAIR / HEALTH'; Id='optdrives'; On=$false; Repair=$true; T='Optimize drives (SSD TRIM / HDD defrag)';
    D='Runs Windows drive optimization on every fixed drive - TRIM on SSDs, defragment on HDDs. Windows picks the right one per drive. Safe; HDDs can take a while.';
    Cmd=@'
echo Optimizing all fixed drives (TRIM on SSDs, defrag on HDDs)...
powershell -NoProfile -Command "Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' } | ForEach-Object { Write-Host ('Optimizing ' + $_.DriveLetter + ':'); Optimize-Volume -DriveLetter $_.DriveLetter -Verbose }"
'@ },
 @{ G='REPAIR / HEALTH'; Id='chkdsk'; On=$false; Repair=$true; T='CHKDSK - scan the system drive';
    D='Read-only check of the C: drive for file-system errors. Safe, no restart. Reports problems to fix.';
    Cmd='chkdsk %SystemDrive% /scan' },
 @{ G='REPAIR / HEALTH'; Id='vcredist'; On=$false; Repair=$true; T='Fix game DLL errors (Visual C++ Redistributables)';
    D='Fixes VCRUNTIME140.dll / MSVCP140.dll "missing" errors in games. Downloads the official x64 + x86 packages from Microsoft and installs them.';
    Cmd=@'
echo Fixing game DLL errors - installing Visual C++ Redistributables.
echo Source: official Microsoft links (aka.ms).
echo Downloading Visual C++ x64...
curl -L -o "%TEMP%\wefix_vc_x64.exe" https://aka.ms/vs/17/release/vc_redist.x64.exe
"%TEMP%\wefix_vc_x64.exe" /install /quiet /norestart
echo Downloading Visual C++ x86...
curl -L -o "%TEMP%\wefix_vc_x86.exe" https://aka.ms/vs/17/release/vc_redist.x86.exe
"%TEMP%\wefix_vc_x86.exe" /install /quiet /norestart
echo Visual C++ Redistributables installed.
'@ },
 @{ G='REPAIR / HEALTH'; Id='directx'; On=$false; Repair=$true; T='Fix DirectX DLL errors (d3dx9, xinput)';
    D='Opens the official Microsoft DirectX End-User Runtime page. Installs older DirectX DLLs that some games need (d3dx9_43.dll, xinput1_3.dll).';
    Cmd=@'
echo Opening the official Microsoft DirectX download page in your browser.
echo Run the installer it gives you to add the older DirectX DLLs.
start "" https://www.microsoft.com/en-us/download/details.aspx?id=35
'@ },

 @{ G='SERVICES (BACKED UP, RESTORABLE)'; Id='vendorsvc'; On=$true; T='Vendor bloat services + tasks off';
    D='AMD iGPU helpers (kept if your main card is a Radeon), Razer/Edge/Google updaters to Manual, AMD, Gigabyte, Adobe, Ubisoft startup tasks off.';
    Run={
        if ($Hw.Gpu -match 'Radeon RX|Radeon Pro') { Log '   Radeon graphics card detected - AMD services kept (FreeSync and Radeon features need them)' }
        else { Set-SvcSafe @('AMD Crash Defender Service', 'AMD External Events Utility', 'AmdAppCompatSvc') 'Disabled' }
        $upd = @(Get-Service -Name 'GoogleUpdaterService*', 'GoogleUpdaterInternalService*' -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
        Set-SvcSafe (@('Razer Game Manager Service 3', 'edgeupdate', 'edgeupdatem') + $upd) 'Manual'
        Disable-TasksSafe @(
            @('\', 'AMDRyzenMasterSDKTask'), @('\', 'StartCN'), @('\', 'StartDVR'), @('\', 'GCC'),
            @('\', 'Launch Adobe CCXProcess'), @('\Ubisoft\', 'Ubisoft Connect Background Update')
        )
        $sa = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
        if (Test-Path $sa) {
            $b = Load-SvcBackup
            if ($b.NoiseStartup -eq 'unset') {
                $cur = (Get-ItemProperty -Path $sa -Name 'AMDNoiseSuppression' -ErrorAction SilentlyContinue).AMDNoiseSuppression
                if ($cur) { $b.NoiseStartup = [Convert]::ToBase64String([byte[]]$cur) } else { $b.NoiseStartup = 'none' }
                Save-SvcBackup $b
            }
            Set-ItemProperty -Path $sa -Name 'AMDNoiseSuppression' -Value ([byte[]](3,0,0,0,0,0,0,0,0,0,0,0)) -Type Binary -ErrorAction SilentlyContinue
            Log '   AMD Noise Suppression removed from startup'
        }
        Stop-AppGroup @('cncmd', 'amdow', 'AMDRSSrcExt', 'AMDRSServ', 'RadeonSoftware', 'AMDNoiseSuppression', 'cpumetricsserver', 'GCC', 'MSI.TerminalServer', 'CC_Engine_x64')
    } },
 @{ G='SERVICES (BACKED UP, RESTORABLE)'; Id='winsvc'; On=$true; T='Unused Windows background services';
    D='Off: link tracking, location, NFC payments, offline maps. To Manual (start when needed): scanner/camera, diagnostics hosts, network discovery, WebDAV.';
    Run={
        Set-SvcSafe @('TrkWks', 'lfsvc', 'SEMgrSvc', 'MapsBroker') 'Disabled'
        Set-SvcSafe @('stisvc', 'WdiServiceHost', 'WdiSystemHost', 'SSDPSRV', 'WebClient') 'Manual'
    } },
 @{ G='SERVICES (BACKED UP, RESTORABLE)'; Id='safesvc'; On=$true; T='More safe services (set to Manual, start on demand)';
    D='Sets rarely-used services to Manual so they do not run at boot but still start if ever needed (zero breakage): Fax, biometrics, smart card, AllJoyn, Wallet, Phone, error reporting, compat assistant, WMP sharing, diagnostics hub. Also disables RemoteRegistry + RetailDemo (safe). Backed up + restorable.';
    Run={
        Set-SvcSafe @('Fax', 'WbioSrvc', 'WMPNetworkSvc', 'WalletService', 'PhoneSvc', 'AJRouter', 'SCardSvr', 'ScDeviceEnum', 'SCPolicySvc', 'WerSvc', 'PcaSvc', 'diagnosticshub.standardcollector.service') 'Manual'
        Set-SvcSafe @('RemoteRegistry', 'RetailDemo') 'Disabled'
    } },
 @{ G='SERVICES (BACKED UP, RESTORABLE)'; Id='rgbsvc'; On=$false; T='ADVANCED: RGB + case LCD services off';
    D='MSI Mystic Light / MSI Center / LightKeeper / Aorus LCD. RGB falls back to default, and MSI Center fan or performance modes stop applying. Off by default.';
    Run={
        Set-SvcSafe @('LightKeeperService', 'Mystic_Light_Service', 'MSI_Case_Service', 'MSI_Center_Service', 'AorusLcdService') 'Disabled'
        Stop-AppGroup @('LEDKeeper2', 'MSI.CentralServer')
    } },
 @{ G='SERVICES (BACKED UP, RESTORABLE)'; Id='riskysvc'; On=$false; T='ADVANCED: Diagnostics, data usage + connected devices off';
    D='DPS, DusmSvc, CDPSvc. Can break the network troubleshooter, data-usage limits, Bluetooth extras, Phone Link and clipboard sync. Off by default.';
    Run={ Set-SvcSafe @('DPS', 'DusmSvc', 'CDPSvc') 'Disabled' } },
 @{ G='SERVICES (BACKED UP, RESTORABLE)'; Id='svchost'; On=$false; T='ADVANCED: merge svchost processes (after restart)';
    D='Drops Task Manager process count by about 50. Mostly cosmetic: one crashing service can then take others down with it. Off by default.';
    Run={
        $ctl = 'HKLM:\SYSTEM\CurrentControlSet\Control'
        $b = Load-SvcBackup
        if ($b.Split -eq 'unset') {
            $cur = (Get-ItemProperty -Path $ctl -Name 'SvcHostSplitThresholdInKB' -ErrorAction SilentlyContinue).SvcHostSplitThresholdInKB
            if ($cur -eq $null) { $b.Split = 'none' } else { $b.Split = [string]$cur }
            Save-SvcBackup $b
        }
        RegSet $ctl 'SvcHostSplitThresholdInKB' 33554432
        Log '   svchost merge set (takes effect after restart)'
    } },
 @{ G='DEBLOAT (SAFE)'; Id='xboxremove'; On=$false; T='Remove Xbox app + Game Bar (optional)';
    D='Uninstalls the Xbox app, Game Bar and Gaming Services for this user. OFF by default - some games and Game Pass need them. Asks first, and you can bring them back with the Install option below.';
    Run={
        $msg = "Remove the Xbox app, Game Bar and Gaming Services?`n`nSome games and Game Pass use these for overlay, achievements, captures and sign-in. If a game needs them, run 'Install / restore Xbox + Game Bar' to bring them back.`n`nRemove them now?"
        $ans = [System.Windows.Forms.MessageBox]::Show($msg, 'WEFIX - Remove Xbox / Game Bar', 'YesNo', 'Warning', 'Button2')
        if ("$ans" -ne 'Yes') { Log '   Xbox / Game Bar removal cancelled.'; return }
        $pkgs = 'Microsoft.XboxGamingOverlay', 'Microsoft.GamingApp', 'Microsoft.XboxGameOverlay', 'Microsoft.XboxSpeechToTextOverlay', 'Microsoft.Xbox.TCUI', 'Microsoft.XboxIdentityProvider', 'Microsoft.XboxApp', 'Microsoft.GamingServices'
        $n = 0
        foreach ($p in $pkgs) { Get-AppxPackage -Name $p -ErrorAction SilentlyContinue | ForEach-Object { try { Remove-AppxPackage -Package $_.PackageFullName -ErrorAction Stop; $n++; Log ('   removed: ' + $p) } catch {} } }
        Log ('   Xbox / Game Bar: removed ' + $n + ' package(s). Use the Install option to restore them.')
    } },
 @{ G='DEBLOAT (SAFE)'; Id='xboxinstall'; On=$false; T='Install / restore Xbox app + Game Bar';
    D='Brings Xbox, Game Bar and Gaming Services back if they were removed. Re-registers them if still on the PC, otherwise opens the Microsoft Store pages so you can reinstall. Use this for clients who need Xbox services.';
    Run={
        Log '[*] Restoring Xbox + Game Bar...'
        $pkgs = 'Microsoft.XboxGamingOverlay', 'Microsoft.GamingApp', 'Microsoft.XboxGameOverlay', 'Microsoft.XboxSpeechToTextOverlay', 'Microsoft.Xbox.TCUI', 'Microsoft.XboxIdentityProvider', 'Microsoft.GamingServices'
        $done = 0
        foreach ($p in $pkgs) {
            Get-AppxPackage -AllUsers -Name $p -ErrorAction SilentlyContinue | ForEach-Object {
                $mani = Join-Path $_.InstallLocation 'AppXManifest.xml'
                if (Test-Path $mani) { try { Add-AppxPackage -DisableDevelopmentMode -Register $mani -ErrorAction Stop; $done++; Log ('   restored: ' + $p) } catch {} }
            }
        }
        $missing = @($pkgs | Where-Object { -not (Get-AppxPackage -Name $_ -ErrorAction SilentlyContinue) })
        if ($missing.Count -gt 0) {
            Log ('   ' + $missing.Count + ' package(s) not on the PC - opening Microsoft Store to reinstall...')
            Start-Process 'ms-windows-store://pdp/?productid=9MV0B5HZVK9Z' -ErrorAction SilentlyContinue
            Start-Process 'ms-windows-store://pdp/?productid=9NZKPSTSNW4P' -ErrorAction SilentlyContinue
            Start-Process 'ms-windows-store://pdp/?productid=9MWPM2CQNLHN' -ErrorAction SilentlyContinue
            [System.Windows.Forms.MessageBox]::Show("Re-registered $done package(s).`n`nSome were fully removed, so I opened the Microsoft Store pages for Xbox, Game Bar and Gaming Services - click Get / Install on each.", 'WEFIX - Install Xbox / Game Bar', 'OK', 'Information') | Out-Null
        } else {
            Log ('   Xbox + Game Bar restored (' + $done + ' package(s)).')
            [System.Windows.Forms.MessageBox]::Show("Xbox + Game Bar restored ($done package(s)). You may need to sign in again in the Xbox app.", 'WEFIX - Install Xbox / Game Bar', 'OK', 'Information') | Out-Null
        }
    } },
 @{ G='DEBLOAT (SAFE)'; Id='telemetry'; On=$true; T='Telemetry + useless services off';
    D='Disables DiagTrack, Maps, Retail Demo services. Keeps Defender, Store, Xbox, Search, Update.';
    Run={
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' 0
        foreach ($s in 'DiagTrack', 'dmwappushservice', 'MapsBroker', 'RetailDemo') {
            if (Get-Service -Name $s -ErrorAction SilentlyContinue) {
                Stop-Service $s -Force -ErrorAction SilentlyContinue
                Set-Service $s -StartupType Disabled -ErrorAction SilentlyContinue
            }
        }
    } },
 @{ G='DEBLOAT (SAFE)'; Id='bg'; On=$true; T='Background apps + ad suggestions off';
    D='Stops apps running in the background and Start-menu ads. Frees RAM and CPU.';
    Run={
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' 'GlobalUserDisabled' 1
        foreach ($v in 'SubscribedContent-338388Enabled', 'SubscribedContent-338389Enabled', 'SubscribedContent-310093Enabled', 'SilentInstalledAppsEnabled', 'SystemPaneSuggestionsEnabled') {
            RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' $v 0
        }
    } },
 @{ G='DEBLOAT (SAFE)'; Id='widgets'; On=$true; T='Widgets + News feed off';
    D='Removes the Widgets/news panel from the taskbar and stops its background process (Widgets.exe).';
    Run={
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' 'AllowNewsAndInterests' 0
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds' 'ShellFeedsTaskbarViewMode' 2
        Stop-Process -Name @('Widgets', 'WidgetService') -Force -ErrorAction SilentlyContinue
    } },
 @{ G='DEBLOAT (SAFE)'; Id='copilot'; On=$true; T='Copilot + Recall (AI snapshots) off';
    D='Hides Copilot and turns off Recall screen snapshots, which use CPU, disk and RAM in the background.';
    Run={
        RegSet 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowCopilotButton' 0
        RegSet 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' 1
    } },
 @{ G='DEBLOAT (SAFE)'; Id='bingsearch'; On=$true; T='Bing web results in Start search off';
    D='Start-menu search only searches your PC. Faster, and no web requests every time you type.';
    Run={
        RegSet 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions' 1
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'BingSearchEnabled' 0
    } },
 @{ G='DEBLOAT (SAFE)'; Id='privacy'; On=$true; T='Ads, tips + activity tracking off';
    D='Advertising ID, tailored ads, Windows tips/welcome pop-ups and activity history off.';
    Run={
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 0
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy' 'TailoredExperiencesWithDiagnosticDataEnabled' 0
        foreach ($v in 'SubscribedContent-338393Enabled', 'SubscribedContent-353694Enabled', 'SubscribedContent-353696Enabled', 'SoftLandingEnabled') {
            RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' $v 0
        }
        RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement' 'ScoobeSystemSettingEnabled' 0
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'PublishUserActivities' 0
    } },
 @{ G='DEBLOAT (SAFE)'; Id='privacyplus'; On=$true; T='Extra privacy (sync, speech, typing, app access)';
    D='Turns off settings sync, online speech, inking/typing data, activity upload and app access to notifications/location/account info.';
    Run={
        RegSet 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SettingSync' 'SyncPolicy' 5
        foreach ($g in 'Personalization', 'BrowserSettings', 'Credentials', 'Accessibility', 'Windows') { RegSet "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SettingSync\Groups\$g" 'Enabled' 0 }
        RegSet 'HKCU:\SOFTWARE\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy' 'HasAccepted' 0
        RegSet 'HKCU:\SOFTWARE\Microsoft\InputPersonalization' 'RestrictImplicitInkCollection' 1
        RegSet 'HKCU:\SOFTWARE\Microsoft\InputPersonalization' 'RestrictImplicitTextCollection' 1
        RegSet 'HKCU:\SOFTWARE\Microsoft\InputPersonalization\TrainedDataStore' 'HarvestContacts' 0
        RegSet 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_TrackProgs' 0
        RegSet 'HKCU:\Control Panel\International\User Profile' 'HttpAcceptLanguageOptOut' 1
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'UploadUserActivities' 0
        foreach ($c in 'location', 'appDiagnostics', 'userAccountInformation') { RegSet "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\$c" 'Value' 'Deny' 'String' }
    } },
 @{ G='DEBLOAT (SAFE)'; Id='classicctx'; On=$true; T='Classic right-click menu (Windows 11)';
    D='Brings back the full right-click menu instead of "Show more options". The most-requested Windows 11 tweak. Restarts Explorer. Reverted by Restore.';
    Run={
        $k = 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32'
        if (-not (Test-Path $k)) { New-Item -Path $k -Force | Out-Null }
        Set-ItemProperty -Path $k -Name '(default)' -Value '' -ErrorAction SilentlyContinue
        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        Start-Process explorer
        Log '   classic context menu on (Explorer restarted)'
    } },
 @{ G='DEBLOAT (SAFE)'; Id='reservedstorage'; On=$false; T='ADVANCED: disable Reserved Storage (frees ~7 GB)';
    D='Frees the ~7 GB Windows holds back for updates. Updates still install (may need temporary free space). Off by default.';
    Run={
        $o = (& dism /Online /Set-ReservedStorageState /State:Disabled 2>&1) -join ' '
        if ($o -match 'completed successfully|disabled') { Log '   Reserved Storage disabled (~7 GB freed)' } else { Log '   could not change Reserved Storage (not supported on this build)' }
    } },
 @{ G='DEBLOAT (SAFE)'; Id='cortana'; On=$true; T='Disable Cortana';
    D='Turns Cortana off by policy. Start-menu search still works. Reverted by Restore.';
    Run={ RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search' 'AllowCortana' 0 } },
 @{ G='DEBLOAT (SAFE)'; Id='onedrive'; On=$false; T='ADVANCED: stop OneDrive starting with Windows';
    D='OneDrive stays installed and works when you open it; it just stops syncing in the background while gaming. Off by default.';
    Run={
        Stop-Process -Name OneDrive -Force -ErrorAction SilentlyContinue
        if ((Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'OneDrive' -ErrorAction SilentlyContinue) -ne $null) {
            Set-Content -Path "$BK\onedrive_was_on.txt" -Value '1'
        }
        Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'OneDrive' -ErrorAction SilentlyContinue
        RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive' 'DisableFileSyncNGSC' 1
    } },
 @{ G='DEBLOAT (SAFE)'; Id='appx'; On=$false; T='ADVANCED: remove preinstalled apps';
    D='Removes News, Weather, Solitaire, Get Help, Clipchamp, Cortana, Office Hub, Dev Home etc. Xbox, Store, Photos, Calculator kept. Off by default.';
    Run={
        $r = [System.Windows.Forms.MessageBox]::Show("Remove these preinstalled apps?`n`n" + (($BloatApps | ForEach-Object { $_ -replace '^Microsoft\.', '' }) -join ', ') + "`n`nXbox, Store, Photos, Calculator, Notepad, Terminal and Teams are kept. You can reinstall any of them from the Microsoft Store.", 'WEFIX OPTIMIZER', 'YesNo', 'Question')
        if ($r -ne 'Yes') { Log '   skipped'; return }
        foreach ($a in $BloatApps) {
            $pk = @(Get-AppxPackage -Name $a -AllUsers -ErrorAction SilentlyContinue)
            if ($pk.Count -gt 0) {
                $pk | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
                Log "   removed: $a"
            }
        }
    } },

 @{ G='WINDOWS UPDATE CONTROL'; Id='pauseupdate'; On=$true; T='Pause Windows Update for 35 days';
    D='Stops updates downloading or interrupting you while gaming, for 35 days. Fully reversible (Restore un-pauses). You still get security patches when you choose to update.';
    Run={
        $now = (Get-Date).ToUniversalTime()
        $start = $now.ToString('yyyy-MM-ddTHH:mm:ssZ')
        $end = $now.AddDays(35).ToString('yyyy-MM-ddTHH:mm:ssZ')
        $k = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
        RegSet $k 'PauseUpdatesStartTime' $start 'String'
        RegSet $k 'PauseUpdatesExpiryTime' $end 'String'
        RegSet $k 'PauseFeatureUpdatesStartTime' $start 'String'
        RegSet $k 'PauseFeatureUpdatesEndTime' $end 'String'
        RegSet $k 'PauseQualityUpdatesStartTime' $start 'String'
        RegSet $k 'PauseQualityUpdatesEndTime' $end 'String'
        Log ("   Windows Update paused until {0}" -f $now.AddDays(35).ToString('yyyy-MM-dd'))
    } },
 @{ G='WINDOWS UPDATE CONTROL'; Id='noreboot'; On=$true; T='Stop auto-restart after updates';
    D='Windows will not reboot by itself to finish an update while you are signed in. No more surprise restarts mid-game.';
    Run={ RegSet 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' 'NoAutoRebootWithLoggedOnUsers' 1 } },
 @{ G='WINDOWS UPDATE CONTROL'; Id='blockupdate'; On=$false; T='ADVANCED: fully block Windows Update';
    D='Turns OFF Windows Update completely (like Windows Update Blocker). You STOP getting security patches - only for a dedicated gaming PC. Off by default. Restore turns it back on.';
    Run={
        $r = [System.Windows.Forms.MessageBox]::Show("Fully disable Windows Update?`n`nYou will STOP receiving security patches until you turn it back on (Restore).`n`nOnly do this on a PC you do not bank or work on.", 'WEFIX OPTIMIZER', 'YesNo', 'Warning')
        if ($r -ne 'Yes') { Log '   skipped'; return }
        Set-SvcSafe @('wuauserv', 'WaaSMedicSvc', 'UsoSvc', 'DoSvc') 'Disabled'
        Log '   Windows Update fully disabled (Restore re-enables it)'
    } }
)

# ==========================================================================
#  PC scan: checks what is already done before anything is changed (read-only)
# ==========================================================================
function St($s, $m) { [pscustomobject]@{ S = $s; M = $m } }
function Chk($ok, $doneMsg, $todoMsg) { if ($ok) { St 'done' $doneMsg } else { St 'todo' $todoMsg } }
function RegVal($p, $n) { (Get-ItemProperty -LiteralPath $p -Name $n -ErrorAction SilentlyContinue).$n }
function SvcCheck([string[]]$names, [string]$type) {
    $found = 0; $bad = @()
    foreach ($n in $names) {
        $s = Get-Service -Name $n -ErrorAction SilentlyContinue
        if (-not $s) { $s = Get-Service -DisplayName $n -ErrorAction SilentlyContinue | Select-Object -First 1 }
        if ($s) { $found++; if ($s.StartType.ToString() -ne $type) { $bad += $s.Name } }
    }
    [pscustomobject]@{ Found = $found; Bad = $bad }
}
function TaskCheck($list) {
    $found = 0; $bad = @()
    foreach ($t in $list) {
        $task = Get-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction SilentlyContinue
        if ($task) { $found++; if ($task.State.ToString() -ne 'Disabled') { $bad += $t[1] } }
    }
    [pscustomobject]@{ Found = $found; Bad = $bad }
}
function SvcStatus($r, $doneMsg) {
    if ($r.Found -eq 0) { return (St 'na' 'none of these services are installed') }
    Chk ($r.Bad.Count -eq 0) $doneMsg ('still on: ' + ($r.Bad -join ', '))
}
function Get-FolderBytes($path, [string[]]$keep = @()) {
    $t = [int64]0
    if (-not $path -or -not (Test-Path -LiteralPath $path)) { return $t }
    foreach ($e in @(Get-ChildItem -LiteralPath $path -Force -ErrorAction SilentlyContinue)) {
        if ($keep -contains $e.Name) { continue }
        if ($e.PSIsContainer) {
            $m = Get-ChildItem -LiteralPath $e.FullName -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
            if ($m.Sum) { $t += [int64]$m.Sum }
        } else { $t += [int64]$e.Length }
    }
    return $t
}
function CleanStatus([int64]$bytes) {
    if ($bytes -lt 50MB) { return (St 'done' ('clean (' + (Fmt-Size $bytes) + ')')) }
    St 'todo' ((Fmt-Size $bytes) + ' can be cleaned')
}
$VendorTasks = @(@('\', 'AMDRyzenMasterSDKTask'), @('\', 'StartCN'), @('\', 'StartDVR'), @('\', 'GCC'), @('\', 'Launch Adobe CCXProcess'), @('\Ubisoft\', 'Ubisoft Connect Background Update'))
$MM = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'

$Checks = @{
 'powerthrottle' = { Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling' 'PowerThrottlingOff') -eq 1) 'power throttling off' 'power throttling on' }
 'appresponse' = { Chk ((RegVal 'HKCU:\Control Panel\Desktop' 'AutoEndTasks') -eq '1') 'fast app/menu response' 'default timeouts' }
 'hibernate' = {
    if ($Hw.Laptop) { return (St 'na' 'kept on laptops (sleep)') }
    Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' 'HibernateEnabled') -eq 0) 'hibernation off' 'hibernation on' }
 'automaint' = { Chk ((RegVal 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance' 'MaintenanceDisabled') -eq 1) 'auto maintenance off' 'auto maintenance on' }
 'timers' = { St 'na' 'hit-or-miss timer tweak (test it)' }
 'classicctx' = { Chk (Test-Path 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32') 'classic menu on' 'Windows 11 menu' }
 'reservedstorage' = { St 'na' 'run to free ~7 GB reserved for updates' }
 'cortana' = { Chk ((RegVal 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search' 'AllowCortana') -eq 0) 'Cortana off' 'Cortana on' }
 'privacyplus' = { Chk ((RegVal 'HKCU:\SOFTWARE\Microsoft\InputPersonalization' 'RestrictImplicitTextCollection') -eq 1) 'extra privacy on' 'extra privacy off' }
 'power' = {
    $a = (& powercfg /getactivescheme) -join ' '
    Chk ($a -match '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c|e9a42b02-d5df-448d-aa00-03f14749eb61|High performance|Ultimate Performance') 'High performance plan active' ('current plan: ' + ($a -replace '^.*\(|\).*$', '')) }
 'ultimate' = {
    if ($Hw.Laptop) { return (St 'na' 'not used on laptops') }
    $a = (& powercfg /getactivescheme) -join ' '
    Chk ($a -match 'Ultimate Performance|e9a42b02-d5df-448d-aa00-03f14749eb61') 'Ultimate Performance active' 'not active' }
 'thermal' = {
    if (-not $Hw.Laptop) { return (St 'na' 'desktop PC') }
    $m = [regex]::Matches(((& powercfg /query SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX) -join "`n"), '0x([0-9a-fA-F]{8})')
    if ($m.Count -lt 2) { return (St 'na' 'could not read CPU limit') }
    $ac = [Convert]::ToInt32($m[$m.Count - 2].Groups[1].Value, 16)
    Chk ($ac -lt 100) "CPU capped at $ac%" 'CPU runs uncapped at 100%' }
 'gamemode' = {
    Chk (((RegVal 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled') -eq 0) -and ((RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled') -eq 0)) 'background recording off' 'Game Bar background recording still on' }
 'mmcss' = {
    Chk (((RegVal $MM 'SystemResponsiveness') -eq 10) -and ((RegVal "$MM\Tasks\Games" 'GPU Priority') -eq 8) -and ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl' 'Win32PrioritySeparation') -eq 38)) 'game priority set' 'Windows default priority' }
 'vfx' = {
    Chk (((RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting') -eq 2) -and ((RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency') -eq 0)) 'effects + transparency off' 'animations / transparency still on' }
 'input' = {
    Chk (((RegVal 'HKCU:\Control Panel\Mouse' 'MouseSpeed') -eq '0') -and ((RegVal 'HKCU:\Control Panel\Keyboard' 'KeyboardDelay') -eq '0')) 'acceleration off, fast key repeat' 'mouse acceleration still on' }
 'silk' = {
    if ($Hw.Gpu -notmatch 'NVIDIA|GeForce|GTX|RTX') { return (St 'na' 'no NVIDIA GPU') }
    Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS' 'EnableRID61684') -eq 1) 'SILK Smoothness unhidden' 'SILK Smoothness hidden' }
 'amdulps' = {
    if ($Hw.Gpu -notmatch 'Radeon|AMD') { return (St 'na' 'no AMD / Radeon GPU') }
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
    $ulps = $null
    Get-ChildItem $base -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.PSChildName -notmatch '^\d{4}$') { return }
        $p = Join-Path $base $_.PSChildName
        if ((Get-ItemProperty -LiteralPath $p -Name 'DriverDesc' -ErrorAction SilentlyContinue).DriverDesc -match 'Radeon|AMD') { $ulps = (Get-ItemProperty -LiteralPath $p -Name 'EnableUlps' -ErrorAction SilentlyContinue).EnableUlps }
    }
    if ($ulps -eq 0) { St 'done' 'ULPS off (no clock-drop stutter)' } else { St 'todo' 'ULPS on (can cause Radeon stutter)' } }
 'msimode' = {
    $gpu = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.PNPDeviceID -match '^PCI\\VEN_' })
    if ($gpu.Count -eq 0) { return (St 'na' 'no PCI GPU found') }
    $on = 0
    foreach ($g in $gpu) { if ((RegVal "HKLM:\SYSTEM\CurrentControlSet\Enum\$($g.PNPDeviceID)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties" 'MSISupported') -eq 1) { $on++ } }
    Chk ($on -gt 0) 'GPU MSI mode on' 'GPU MSI mode off' }
 'ndu' = { Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Services\Ndu' 'Start') -eq 4) 'Ndu disabled' 'Ndu service on' }
 'pagingexec' = { Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' 'DisablePagingExecutive') -eq 1) 'kernel kept in RAM' 'kernel can page to disk' }
 'obsprep' = {
    $k = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\obs64.exe\PerfOptions'
    $v = (Get-ItemProperty -LiteralPath $k -Name 'CpuPriorityClass' -ErrorAction SilentlyContinue).CpuPriorityClass
    if ($v -eq 6) { St 'done' 'OBS set to Above Normal priority' } else { St 'todo' 'OBS process priority not set for streaming' } }
 'tcp' = {
    try {
        $o = Get-NetOffloadGlobalSetting -ErrorAction Stop
        $t = Get-NetTCPSetting -SettingName Internet -ErrorAction Stop | Select-Object -First 1
        Chk (($o.ReceiveSegmentCoalescing.ToString() -eq 'Disabled') -and ($t.EcnCapability.ToString() -eq 'Disabled')) 'tuned' 'Windows default TCP settings'
    } catch { St 'na' 'could not read TCP settings' } }
 'throttle' = {
    $v = RegVal $MM 'NetworkThrottlingIndex'
    Chk (($v -eq -1) -or ($v -eq 4294967295)) 'throttling off' 'Windows limits network packets during media' }
 'nic' = {
    $on = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | ForEach-Object { Get-NetAdapterAdvancedProperty -Name $_.Name -ErrorAction SilentlyContinue } |
        Where-Object { $_.DisplayName -match 'Energy.Efficient|Green Ethernet|Advanced EEE|Power Saving|Ultra Low Power|Gigabit Lite|^EEE' -and $_.DisplayValue -notmatch 'Disabled|Off|No|Maximum Performance' })
    Chk ($on.Count -eq 0) 'no power saving on the adapter' ('still on: ' + (($on | ForEach-Object { $_.DisplayName }) -join ', ')) }
 'mtu' = {
    $a = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
    if (-not $a) { return (St 'na' 'no active adapter detected') }
    $m = (Get-NetIPInterface -InterfaceAlias $a.Name -AddressFamily IPv4 -ErrorAction SilentlyContinue).NlMtu
    St 'na' ('current MTU ' + $m + ' on ' + $a.Name + ' - run to auto-tune') }
 'nagle' = {
    $miss = 0
    Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' -ErrorAction SilentlyContinue | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath
        if (($p.DhcpIPAddress -or ($p.IPAddress -and $p.IPAddress -ne '0.0.0.0')) -and $p.TcpAckFrequency -ne 1) { $miss++ }
    }
    Chk ($miss -eq 0) 'Nagle off' 'Nagle delay still on' }
 'dnsflush' = { St 'na' 'one-time action, runs each time' }
 'dnsset' = {
    $d = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | ForEach-Object { (Get-DnsClientServerAddress -InterfaceIndex $_.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses })
    if ($d.Count -eq 0) { return (St 'na' 'no active connection found') }
    Chk ($d -contains '1.1.1.1') 'Cloudflare DNS' ('DNS: ' + ($d -join ', ')) }
 'do' = { Chk ((RegVal 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' 'DODownloadMode') -eq 0) 'update sharing off' 'Windows may upload updates to other PCs' }
 'netpriority' = { Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider' 'DnsPriority') -eq 6) 'name-resolution priority set' 'default priority' }
 'tcpadv' = {
    try { $t = Get-NetTCPSetting -SettingName Internet -ErrorAction Stop | Select-Object -First 1; Chk ($t.ScalingHeuristics.ToString() -eq 'Disabled') 'advanced TCP tuned' 'default TCP settings' } catch { St 'na' 'could not read TCP settings' } }
 'tcpports' = { Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' 'MaxUserPort') -eq 65534) 'ports widened' 'default ports' }
 'winsock' = { St 'na' 'only needed if your network is broken' }
 'gfx' = {
    $tier = Get-Tier
    $files = @(@($GfxFiveM, $GfxGta) | Where-Object { Test-Path $_ })
    if ($files.Count -eq 0) { return (St 'na' 'GTA V / FiveM settings not found yet') }
    $bad = 0
    foreach ($f in $files) {
        try {
            $x = New-Object System.Xml.XmlDocument; $x.Load($f)
            foreach ($kv in ($G[$tier] -split ';')) {
                if ($kv) { $p = $kv -split '='; $n = $x.SelectSingleNode('//' + $p[0]); if ($n -ne $null -and $n.GetAttribute('value') -ne $p[1]) { $bad++ } }
            }
        } catch {}
    }
    Chk ($bad -eq 0) "$tier preset applied" "$bad settings differ from the $tier preset" }
 'pubg' = {
    if (-not (Test-Path $PubgIni)) { return (St 'na' 'PUBG settings not found yet') }
    $tier = Get-Tier; $raw = [IO.File]::ReadAllText($PubgIni); $bad = 0; $seen = 0
    foreach ($k in $PG[$tier].Keys) {
        $m = [regex]::Match($raw, 'sg\.' + $k + '=(\d+)')
        if ($m.Success) { $seen++; if ([int]$m.Groups[1].Value -ne $PG[$tier][$k]) { $bad++ } }
    }
    if ($seen -eq 0) { return (St 'na' 'PUBG has no graphics values saved yet') }
    Chk ($bad -eq 0) "$tier preset applied" "$bad settings differ from the $tier preset" }
 'pubgx' = {
    if (-not (Test-Path $PubgIni)) { return (St 'na' 'PUBG settings not found yet') }
    $raw = [IO.File]::ReadAllText($PubgIni); $x = Get-PubgExtras; $seen = 0; $bad = @()
    foreach ($k in $x.Keys) {
        $m = [regex]::Match($raw, '(?m)^\s*' + $k + '=([^\r\n]*)')
        if ($m.Success) { $seen++; if ($m.Groups[1].Value.Trim() -ne $x[$k]) { $bad += $k } }
    }
    if ($seen -eq 0) { return (St 'na' 'these PUBG settings are not saved in the file yet') }
    Chk ($bad.Count -eq 0) 'Fullscreen, render scale, FPS cap set' ('differs: ' + ($bad -join ', ')) }
 'flags' = {
    $exes = @(Find-GameExes)
    if ($exes.Count -eq 0) { return (St 'na' 'no supported games found') }
    $l = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers' -ErrorAction SilentlyContinue
    $miss = @($exes | Where-Object { -not $l -or -not $l.PSObject.Properties[$_] -or ([string]$l.PSObject.Properties[$_].Value) -notmatch 'DISABLEDXMAXIMIZEDWINDOWEDMODE' })
    Chk ($miss.Count -eq 0) ("{0} game(s) flagged" -f $exes.Count) ("{0} of {1} game(s) not flagged" -f $miss.Count, $exes.Count) }
 'gpuprio' = {
    Chk (((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode') -eq 2) -and ((RegVal "$MM\Tasks\Games" 'GPU Priority') -eq 8) -and
         ((RegVal 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\GTA5.exe\PerfOptions' 'CpuPriorityClass') -eq 3)) 'GPU + game priority set' 'GPU scheduling / game priority not set' }
 'csrss' = { Chk ((RegVal 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions' 'CpuPriorityClass') -eq 4) 'KBM priority high' 'default priority' }
 'kbdaccess' = { Chk ((RegVal 'HKCU:\Control Panel\Accessibility\StickyKeys' 'Flags') -eq '506') 'accessibility keys off' 'Sticky / Filter keys still on' }
 'usbpower' = { Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Services\USB' 'DisableSelectiveSuspend') -eq 1) 'USB power saving off' 'USB selective suspend on' }
 'usertemp' = { CleanStatus (Get-FolderBytes $env:TEMP) }
 'systemp' = { CleanStatus ((Get-FolderBytes "$env:SystemRoot\Temp") + (Get-FolderBytes (Join-Path $env:LOCALAPPDATA 'CrashDumps'))) }
 'prefetch' = { CleanStatus (Get-FolderBytes "$env:SystemRoot\Prefetch") }
 'fivemserver' = {
    if (-not (Test-Path (Join-Path $FiveMDir 'FiveM.app'))) { return (St 'na' 'FiveM not installed') }
    $b = [int64]0; foreach ($d in 'server-cache', 'server-cache-priv', 'nui-storage') { $b += Get-FolderBytes (Join-Path $FiveMDir "FiveM.app\data\$d") }
    CleanStatus $b }
 'fivemcache' = {
    if (-not (Test-Path (Join-Path $FiveMDir 'FiveM.app'))) { return (St 'na' 'FiveM not installed') }
    CleanStatus ((Get-FolderBytes (Join-Path $FiveMDir 'FiveM.app\data\cache') @('game')) + (Get-FolderBytes (Join-Path $FiveMDir 'FiveM.app\logs')) + (Get-FolderBytes (Join-Path $FiveMDir 'FiveM.app\crashes'))) }
 'wucache' = { CleanStatus (Get-FolderBytes "$env:SystemRoot\SoftwareDistribution\Download") }
 'recycle' = {
    $b = Get-RecycleBytes
    if ($b -lt 1MB) { return (St 'done' 'Recycle Bin is empty') }
    St 'na' ((Fmt-Size $b) + ' in the Recycle Bin (only emptied when ticked)') }
 'fivemfull' = {
    if (-not (Test-Path (Join-Path $FiveMDir 'FiveM.app'))) { return (St 'na' 'FiveM not installed') }
    St 'na' ((Fmt-Size (Get-FolderBytes (Join-Path $FiveMDir 'FiveM.app\data\cache\game'))) + ' of FiveM game cache (only reset when ticked)') }
 'shadercache' = {
    $b = [int64]0; foreach ($d in 'D3DSCache', 'NVIDIA\DXCache', 'NVIDIA\GLCache', 'AMD\DxCache') { $b += Get-FolderBytes (Join-Path $env:LOCALAPPDATA $d) }
    St 'na' ((Fmt-Size $b) + ' of shader cache (only clean after a driver update)') }
 'fivemfw' = {
    if (-not (Test-Path (Join-Path $FiveMDir 'FiveM.exe'))) { return (St 'na' 'FiveM not installed') }
    $n = @(Get-NetFirewallRule -DisplayName 'WEFIX *' -ErrorAction SilentlyContinue).Count
    Chk ($n -gt 0) 'firewall allow rules present' 'no firewall allow rules yet' }
 'fivemav' = {
    if (-not (Test-Path $FiveMDir)) { return (St 'na' 'FiveM not installed') }
    try { $ex = (Get-MpPreference -ErrorAction Stop).ExclusionPath; Chk ($ex -contains $FiveMDir) 'FiveM excluded from Defender' 'FiveM not excluded (antivirus may delete files)' } catch { St 'na' 'Defender not in use (other antivirus)' } }
 'fivemcachexml' = {
    if (-not (Test-Path (Join-Path $FiveMDir 'FiveM.app'))) { return (St 'na' 'FiveM not installed') }
    St 'na' 'run only when FiveM throws a component / cache error' }
 'pagefile' = {
    $m = (Get-CimInstance Win32_ComputerSystem).AutomaticManagedPagefile
    Chk $m 'pagefile managed by Windows' 'pagefile is off or custom (can cause out-of-memory)' }
 'adspotlight' = { Chk ((RegVal 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsConsumerFeatures') -eq 1) 'extra ad blocking on' 'extra ad / Spotlight blocking off' }
 'mpo' = { Chk ((RegVal 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode') -eq 5) 'MPO disabled' 'MPO on (Windows default)' }
 'fivemblack' = {
    if ((RegVal 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode') -eq 5) { St 'done' 'MPO off - alt-tab black screen fixed' } else { St 'todo' 'MPO on (causes black screen on alt-tab)' } }
 'cstates' = {
    if ($Hw.Laptop) { return (St 'na' 'skipped on laptops (heat / battery)') }
    $m = [regex]::Match(((& powercfg /query SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN) -join "`n"), 'Current AC.*?0x([0-9a-fA-F]+)')
    if (-not $m.Success) { return (St 'na' 'could not read CPU min state') }
    Chk ([Convert]::ToInt32($m.Groups[1].Value, 16) -eq 100) 'CPU held at full speed' 'CPU can drop to low-power states' }
 'netbios' = {
    $bad = 0
    Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces' -ErrorAction SilentlyContinue | ForEach-Object { if ((Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).NetbiosOptions -ne 2) { $bad++ } }
    Chk ($bad -eq 0) 'NetBIOS off' 'NetBIOS still on' }
 'buffernbl' = { Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Services\NDIS\Parameters' 'TrackNblOwner') -eq 0) 'buffer tracking off' 'buffer tracking on (default)' }
 'devpower' = { St 'na' 'run to stop all devices power-saving (not auto-detected)' }
 'hosts' = {
    $hp = "$env:WINDIR\System32\drivers\etc\hosts"
    $cur = ''; if (Test-Path $hp) { $cur = Get-Content $hp -Raw }
    Chk ($cur -match 'spclient\.wg\.spotify\.com') 'telemetry domains blocked' 'telemetry domains not blocked' }
 'vbs' = { St 'na' 'run only if you accept lower security (FPS tweak)' }
 'dmaprotect' = { St 'na' 'run only if you accept lower security' }
 'kernelmit' = { St 'na' 'run only if you accept lower security' }
 'autologgers' = { St 'na' 'run to stop Windows trace logging' }
 'logson' = { St 'na' 'run to turn Windows logging back on' }
 'optdrives' = { St 'na' 'run to TRIM SSDs / defrag HDDs' }
 'startupmgr' = { St 'na' 'open to choose what starts with Windows' }
 'safesvc' = {
    $svcs = @('Fax', 'WbioSrvc', 'WMPNetworkSvc', 'WalletService', 'PhoneSvc', 'AJRouter', 'SCardSvr', 'ScDeviceEnum', 'SCPolicySvc', 'WerSvc', 'PcaSvc', 'diagnosticshub.standardcollector.service', 'RemoteRegistry', 'RetailDemo')
    $auto = @($svcs | ForEach-Object { Get-Service -Name $_ -ErrorAction SilentlyContinue } | Where-Object { $_.StartType -eq 'Automatic' })
    Chk ($auto.Count -eq 0) 'extra services on-demand / off' (([string]$auto.Count) + ' extra service(s) still auto-start') }
 'xboxremove' = {
    if (@('Microsoft.XboxGamingOverlay', 'Microsoft.GamingApp', 'Microsoft.GamingServices' | Where-Object { Get-AppxPackage -Name $_ -ErrorAction SilentlyContinue }).Count -gt 0) { St 'na' 'Xbox / Game Bar installed - tick to remove' } else { St 'na' 'Xbox / Game Bar already removed' } }
 'xboxinstall' = {
    if (Get-AppxPackage -Name 'Microsoft.GamingApp' -ErrorAction SilentlyContinue) { St 'na' 'Xbox app present' } else { St 'na' 'Xbox app missing - tick to restore' } }
 'ddunv' = {
    if ($Hw.Gpu -notmatch 'NVIDIA|GeForce|GTX|RTX') { return (St 'na' 'no NVIDIA GPU') }
    St 'na' 'manual - clean-removes the NVIDIA driver, then reboot + reinstall' }
 'sysmain' = { SvcStatus (SvcCheck @('SysMain') 'Disabled') 'SysMain off' }
 'compattel' = {
    $r = TaskCheck $CpuTasks
    if ($r.Found -eq 0) { return (St 'na' 'tasks not present') }
    Chk ($r.Bad.Count -eq 0) 'telemetry tasks off' ("{0} telemetry task(s) still on" -f $r.Bad.Count) }
 'defender' = {
    try { $v = (Get-MpPreference -ErrorAction Stop).ScanAvgCPULoadFactor; Chk ($v -le 20) "scan CPU limit $v%" "scan CPU limit $v% (Windows default is 50%)" }
    catch { St 'na' 'Defender not in use (other antivirus)' } }
 'browserbg' = { Chk ((RegVal 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'BackgroundModeEnabled') -eq 0) 'browsers stay closed' 'Edge / Chrome keep running after closing' }
 'search' = { SvcStatus (SvcCheck @('WSearch') 'Disabled') 'indexing off' }
 'dismcheck'   = { St 'na' 'run when Windows misbehaves (read-only check)' }
 'dismrestore' = { St 'na' 'run when Windows is broken (repairs the image)' }
 'sfc'         = { St 'na' 'run when files are corrupt (repairs system files)' }
 'chkdsk'      = { St 'na' 'run to scan the C: drive for errors' }
 'vcredist'    = {
    $n = @(Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes' -ErrorAction SilentlyContinue).Count
    if ($n -gt 0) { St 'done' ("{0} Visual C++ runtime(s) installed" -f $n) } else { St 'todo' 'Visual C++ Redistributables not found (causes game DLL errors)' } }
 'directx'     = { St 'na' 'run if a game reports a d3dx9 / xinput DLL error' }
 'vendorsvc' = {
    $bad = @(); $found = 0
    if ($Hw.Gpu -notmatch 'Radeon RX|Radeon Pro') { $r = SvcCheck @('AMD Crash Defender Service', 'AMD External Events Utility', 'AmdAppCompatSvc') 'Disabled'; $found += $r.Found; $bad += $r.Bad }
    $upd = @(Get-Service -Name 'GoogleUpdaterService*', 'GoogleUpdaterInternalService*' -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
    $r = SvcCheck (@('Razer Game Manager Service 3', 'edgeupdate', 'edgeupdatem') + $upd) 'Manual'; $found += $r.Found; $bad += $r.Bad
    $t = TaskCheck $VendorTasks; $found += $t.Found; $bad += $t.Bad
    if ($found -eq 0) { return (St 'na' 'no vendor bloat found') }
    Chk ($bad.Count -eq 0) 'vendor bloat already off' ('still on: ' + ($bad -join ', ')) }
 'winsvc' = {
    $a = SvcCheck @('TrkWks', 'lfsvc', 'SEMgrSvc', 'MapsBroker') 'Disabled'
    $b = SvcCheck @('stisvc', 'WdiServiceHost', 'WdiSystemHost', 'SSDPSRV', 'WebClient') 'Manual'
    SvcStatus ([pscustomobject]@{ Found = $a.Found + $b.Found; Bad = @($a.Bad) + @($b.Bad) }) 'unused services off' }
 'rgbsvc' = { SvcStatus (SvcCheck @('LightKeeperService', 'Mystic_Light_Service', 'MSI_Case_Service', 'MSI_Center_Service', 'AorusLcdService') 'Disabled') 'RGB services off' }
 'riskysvc' = { SvcStatus (SvcCheck @('DPS', 'DusmSvc', 'CDPSvc') 'Disabled') 'services off' }
 'svchost' = { Chk ((RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control' 'SvcHostSplitThresholdInKB') -eq 33554432) 'svchost merged' 'Windows default (split)' }
 'telemetry' = {
    $s = Get-Service DiagTrack -ErrorAction SilentlyContinue
    Chk (((RegVal 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry') -eq 0) -and ((-not $s) -or $s.StartType.ToString() -eq 'Disabled')) 'telemetry off' 'telemetry still on' }
 'bg' = { Chk ((RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' 'GlobalUserDisabled') -eq 1) 'background apps off' 'apps can run in the background' }
 'widgets' = { Chk ((RegVal 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' 'AllowNewsAndInterests') -eq 0) 'Widgets off' 'Widgets + news feed on' }
 'copilot' = { Chk ((RegVal 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot') -eq 1) 'Copilot + Recall off' 'Copilot / Recall on' }
 'bingsearch' = { Chk ((RegVal 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions') -eq 1) 'local search only' 'Start search sends to Bing' }
 'privacy' = { Chk ((RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled') -eq 0) 'ads + tracking off' 'advertising ID on' }
 'onedrive' = {
    if (-not (Test-Path (Join-Path $env:LOCALAPPDATA 'Microsoft\OneDrive\OneDrive.exe'))) { return (St 'na' 'OneDrive not installed') }
    Chk (-not (RegVal 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' 'OneDrive')) 'not starting with Windows' 'starts with Windows' }
 'pauseupdate' = {
    $e = RegVal 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' 'PauseUpdatesExpiryTime'
    if (-not $e) { return (St 'todo' 'updates not paused') }
    try { if ([datetime]::Parse($e) -gt (Get-Date)) { St 'done' ("paused until " + ([datetime]::Parse($e).ToString('yyyy-MM-dd'))) } else { St 'todo' 'pause expired' } } catch { St 'todo' 'updates not paused' } }
 'noreboot' = { Chk ((RegVal 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' 'NoAutoRebootWithLoggedOnUsers') -eq 1) 'no auto-restart' 'Windows may auto-restart' }
 'blockupdate' = { SvcStatus (SvcCheck @('wuauserv', 'WaaSMedicSvc', 'UsoSvc') 'Disabled') 'Windows Update fully off' }
 'appx' = {
    $n = @($BloatApps | ForEach-Object { Get-AppxPackage -Name $_ -ErrorAction SilentlyContinue }).Count
    Chk ($n -eq 0) 'no bloat apps installed' "$n preinstalled bloat app(s) installed" }
}

function Start-WefixScan([switch]$Quiet) {
    if (-not $Quiet) { Set-Busy $true; Log ''; Log '=== PC SCAN (read-only, nothing is changed) ===' }
    $c = @{ done = 0; todo = 0; na = 0 }
    Set-Progress 0 $Items.Count; $k = 0
    foreach ($it in $Items) {
        $r = $null
        $f = $Checks[$it.Id]
        if ($f) { try { $r = & $f } catch { $r = St 'na' 'could not check'; Write-Crash ("scan check '" + $it.Id + "'") $_ } }
        if (-not $r) { $r = St 'na' 'not checked' }
        $r = @($r)[-1]
        $c[$r.S]++
        $it.Status = $r.S
        Set-Badge $it.St $r.S
        $ScanTip.SetToolTip($it.St, $r.M)
        if ($r.S -ne 'todo') { $it.Cb.Checked = $false }
        if (-not $Quiet) {
            if ($r.S -eq 'todo') { Log ("   TO DO  {0}  -  {1}" -f $it.T, $r.M) }
        }
        $k++; Set-Progress $k $Items.Count
        [System.Windows.Forms.Application]::DoEvents()
    }
    $total = $c.done + $c.todo
    $score = 0; if ($total -gt 0) { $score = [math]::Round(100 * $c.done / $total) }
    Log ("PC score: {0}%   |   {1} done   |   {2} to do   |   {3} not applicable" -f $score, $c.done, $c.todo, $c.na)
    Update-Score $score $c.done $c.todo
    $script:LastScore = $score; $script:LastDone = $c.done; $script:LastTodo = $c.todo
    Update-Nav
    if (-not $Quiet) {
        Log 'Items already done were unticked. Press Apply Selected to fix only what is missing, or ONE CLICK for everything.'
        Log 'Hover a DONE / TO DO badge for details.'
        Set-Busy $false
    }
}

# ==========================================================================
#  actions
# ==========================================================================
function Set-Busy($b) {
    foreach ($x in $Btns) { $x.Enabled = (-not $b) }
    $form.Cursor = $(if ($b) { [System.Windows.Forms.Cursors]::WaitCursor } else { [System.Windows.Forms.Cursors]::Default })
}

function Run-Items($list, [switch]$NoBackup) {
    $rep = @($list | Where-Object { $_.Repair })
    $list = @($list | Where-Object { -not $_.Repair })
    if ($rep.Count -gt 0) { Log ("   ({0} repair task(s) skipped here - use the Fix Windows button)" -f $rep.Count) }
    if ($list.Count -eq 0) { [void][System.Windows.Forms.MessageBox]::Show('Tick at least one tweak first.', 'WEFIX OPTIMIZER'); return }
    Set-Busy $true
    $script:Freed = [int64]0
    if (-not $NoBackup) { Start-WefixBackup }
    Set-Progress 0 $list.Count
    $i = 0; $errs = 0
    foreach ($it in $list) {
        $i++
        Log ("[{0}/{1}] {2}" -f $i, $list.Count, $it.T)
        try { & $it.Run | Out-Null } catch { $errs++; Log ("   ! error: " + $_.Exception.Message); Write-Crash ("applying tweak '" + $it.Id + "'") $_ }
        Set-Progress $i $list.Count
        [System.Windows.Forms.Application]::DoEvents()
    }
    $script:LastApplied = $list.Count - $errs; $script:LastTotal = $list.Count; $script:LastErrs = $errs; $script:LastWasClean = [bool]$NoBackup
    Log ''
    if ($script:Freed -gt 0) { Log ("Space freed: {0}" -f (Fmt-Size $script:Freed)) }
    if ($StFreedV) { $StFreedV.Text = Fmt-Size $script:Freed; if ($StCards) { Set-Ring $StCards[3] ([math]::Min(1.0, $script:Freed / 2GB)) } }
    if ($NoBackup) { Log 'CLEAN DONE.' } else { Log 'DONE. Restart your PC to apply everything.' }
    Log 'Re-checking the PC...'
    Start-WefixScan -Quiet
    Set-Busy $false
}

# a clear 'all done' popup: what ran, space freed, score, and whether the PC is fully optimized
function Show-WefixSummary {
    $applied = $script:LastApplied; $total = $script:LastTotal; $errs = $script:LastErrs
    $freed = ''; if ($script:Freed -gt 0) { $freed = "`nSpace freed: " + (Fmt-Size $script:Freed) }
    $err = ''; if ($errs -gt 0) { $err = "`n$errs item(s) hit an error - see the ACTIVITY log." }
    $restart = ''; if (-not $script:LastWasClean) { $restart = "`n`nRestart your PC to apply everything." }
    if ($script:LastTodo -le 0) { $verdict = 'Your PC is fully optimized - nothing left to do.' }
    else { $verdict = ("{0} item(s) still to do (mostly optional / advanced)." -f $script:LastTodo) + "`nTick them and press Apply Selected to finish." }
    $msg = ("WEFIX is finished.`n`n{0} of {1} tweak(s) applied.{2}{3}`n`nPC score: {4}%   ({5} done, {6} to do){7}`n`n{8}" -f $applied, $total, $freed, $err, $script:LastScore, $script:LastDone, $script:LastTodo, $restart, $verdict)
    $icon = 'Information'; if ($errs -gt 0) { $icon = 'Warning' }
    [void][System.Windows.Forms.MessageBox]::Show($msg, 'WEFIX OPTIMIZER - Complete', 'OK', $icon)
}
# runs the cleaner items of one set: the safe ones always, ADVANCED ones only when ticked
function Start-WefixClean([string]$set) {
    if ($set -eq 'fivem') {
        if (-not (Test-Path (Join-Path $FiveMDir 'FiveM.app'))) { [void][System.Windows.Forms.MessageBox]::Show('FiveM is not installed on this PC.', 'WEFIX OPTIMIZER'); return }
        if (Test-FiveMRunning) {
            $r = [System.Windows.Forms.MessageBox]::Show('FiveM is running. Close it now so its cache can be cleaned?', 'WEFIX OPTIMIZER', 'YesNo', 'Question')
            if ($r -ne 'Yes') { return }
            Get-Process -Name 'FiveM*' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
        }
    }
    $list = @($Items | Where-Object { $_.Clean -eq $set -and ($_.On -or $_.Cb.Checked -or $_.T -notmatch '^ADVANCED') })
    $name = $(if ($set -eq 'fivem') { 'FIVEM CACHE' } else { 'WINDOWS CACHE' })
    Log ''
    Log "=== $name CLEAN ==="
    Run-Items $list -NoBackup
}

# SFC / DISM / CHKDSK run in their own elevated window so progress is visible
function Start-WefixRepair {
    $list = @($Items | Where-Object { $_.Repair -and $_.Cb.Checked })
    if ($list.Count -eq 0) { $list = @($Items | Where-Object { $_.Id -eq 'dismrestore' -or $_.Id -eq 'sfc' }) }
    $lines = @('@echo off', 'title WEFIX OPTIMIZER - Windows Repair (by WOLFIE)', 'color 0B',
        'echo ==============================================================',
        'echo   WEFIX OPTIMIZER BY WOLFIE  -  Windows Repair', 'echo ==============================================================',
        'echo Keep this window open. This can take 10-30 minutes.', 'echo.')
    foreach ($it in $list) {
        $lines += "echo ===== $($it.T) ====="
        foreach ($cl in ($it.Cmd -split "`n")) { if ($cl.Trim()) { $lines += $cl.TrimEnd("`r") } }
        $lines += 'echo.'
    }
    $lines += 'echo =============================================================='
    $lines += 'echo  All selected repairs finished.'
    $lines += 'echo  If SFC or DISM repaired anything, RESTART your PC.'
    $lines += 'echo =============================================================='
    $lines += 'pause'
    $bat = Join-Path $env:TEMP 'wefix_repair.bat'
    Set-Content -Path $bat -Value $lines -Encoding ASCII
    try {
        Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', ('"' + $bat + '"')
        Log ('[*] Windows repair started in a separate window: ' + (($list | ForEach-Object { $_.T.Split(' -')[0] }) -join ', '))
        Log '    Watch that window; it can take 10-30 minutes. Restart after it finishes.'
    } catch { Log '   ! could not start the repair window' }
}

function Set-Defaults {
    foreach ($it in $Items) { $it.Cb.Checked = [bool]$it.On }
    Update-Thermal
}

function Update-Thermal {
    $t = Get-Tier
    foreach ($it in $Items) {
        if ($it.Id -eq 'thermal')  { $it.Cb.Checked = ($t -eq 'Laptop') }
        if ($it.Id -eq 'ultimate') { $it.Cb.Checked = (($t -eq 'High-End') -and (-not $Hw.Laptop)) }
    }
}

function Start-WefixRestore {
    if (-not (Test-Path $BK)) { [void][System.Windows.Forms.MessageBox]::Show('No backup folder found on your Desktop.', 'WEFIX OPTIMIZER'); return }
    $r = [System.Windows.Forms.MessageBox]::Show('Restore your original settings from the backup?', 'WEFIX OPTIMIZER', 'YesNo', 'Question')
    if ($r -ne 'Yes') { return }
    Set-Busy $true
    Log ''
    Log '[*] Restoring original settings...'
    Get-ChildItem $BK -Filter '*.reg' -ErrorAction SilentlyContinue | ForEach-Object { & reg.exe import $_.FullName 2>$null | Out-Null }
    if (Test-Path "$BK\gta5_settings.fivem.bak") { Copy-Item "$BK\gta5_settings.fivem.bak" $GfxFiveM -Force }
    if (Test-Path "$BK\settings.gtav.bak")       { Copy-Item "$BK\settings.gtav.bak" $GfxGta -Force }
    if (Test-Path "$BK\pubg_GameUserSettings.ini.bak") { Copy-Item "$BK\pubg_GameUserSettings.ini.bak" $PubgIni -Force }
    & powercfg -setactive SCHEME_BALANCED 2>$null
    & bcdedit /set vsmlaunchtype Auto 2>$null | Out-Null
    & bcdedit /deletevalue vm 2>$null | Out-Null
    & bcdedit /set isolatedcontext Yes 2>$null | Out-Null
    & bcdedit /deletevalue allowedinmemorysettings 2>$null | Out-Null
    $hp = "$env:WINDIR\System32\drivers\etc\hosts"
    if (Test-Path $hp) { try { (Get-Content $hp) | Where-Object { $_ -notmatch '# WEFIX' } | Set-Content $hp -ErrorAction Stop } catch {} }
    & netsh int tcp set global rsc=enabled | Out-Null
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' -Name 'OverlayTestMode' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' -Name 'AllowGameDVR' -ErrorAction SilentlyContinue
    Set-Service DiagTrack -StartupType Automatic -ErrorAction SilentlyContinue
    Set-Service dmwappushservice -StartupType Manual -ErrorAction SilentlyContinue
    Set-Service RetailDemo -StartupType Manual -ErrorAction SilentlyContinue
    & sc.exe config MapsBroker start= delayed-auto | Out-Null
    Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses }
    Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' -ErrorAction SilentlyContinue | ForEach-Object {
        Remove-ItemProperty -Path $_.PSPath -Name 'TcpAckFrequency', 'TCPNoDelay' -ErrorAction SilentlyContinue
    }
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' -Name 'DODownloadMode' -ErrorAction SilentlyContinue
    Set-Service SysMain -StartupType Automatic -ErrorAction SilentlyContinue
    Start-Service SysMain -ErrorAction SilentlyContinue
    & sc.exe config WSearch start= delayed-auto | Out-Null
    Start-Service WSearch -ErrorAction SilentlyContinue
    foreach ($t in $CpuTasks) { try { Enable-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction Stop | Out-Null } catch {} }
    try { Set-MpPreference -ScanAvgCPULoadFactor 50 -ErrorAction Stop } catch {}
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' -Name 'BackgroundModeEnabled', 'StartupBoostEnabled' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Google\Chrome' -Name 'BackgroundModeEnabled' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' -Name 'AllowNewsAndInterests' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' -Name 'TurnOffWindowsCopilot' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI' -Name 'DisableAIDataAnalysis' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' -Name 'DisableSearchBoxSuggestions' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' -Name 'PublishUserActivities' -ErrorAction SilentlyContinue
    RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowCopilotButton' 1
    RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'BingSearchEnabled' 1
    RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 1
    RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds' 'ShellFeedsTaskbarViewMode' 0
    $od = Join-Path $env:LOCALAPPDATA 'Microsoft\OneDrive\OneDrive.exe'
    if ((Test-Path $od) -and (Test-Path "$BK\onedrive_was_on.txt")) { RegSet 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' 'OneDrive' "`"$od`" /background" 'String' }
    foreach ($n in $GamePrioExes) {
        Remove-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$n\PerfOptions" -Recurse -Force -ErrorAction SilentlyContinue
    }
    foreach ($n in 'obs64.exe', 'obs32.exe') {
        Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$n\PerfOptions" -Name 'CpuPriorityClass' -ErrorAction SilentlyContinue
    }
    if (Test-Path "$BK\hwschmode.txt") {
        $v = (Get-Content "$BK\hwschmode.txt" -Raw).Trim()
        $gd = 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers'
        if ($v -eq 'none') { Remove-ItemProperty -Path $gd -Name 'HwSchMode' -ErrorAction SilentlyContinue }
        else { RegSet $gd 'HwSchMode' ([int]$v) }
    }
    Get-NetFirewallRule -DisplayName 'WEFIX *' -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
    try { Remove-MpPreference -ExclusionPath $FiveMDir -ErrorAction SilentlyContinue } catch {}
    $ck = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions'
    if (Test-Path $ck) { RegSet $ck 'CpuPriorityClass' 3; RegSet $ck 'IoPriority' 2 }
    Remove-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS' -Name 'EnableRID61684' -ErrorAction SilentlyContinue
    $amdcls = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
    Get-ChildItem $amdcls -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.PSChildName -notmatch '^\d{4}$') { return }
        $p = Join-Path $amdcls $_.PSChildName
        if ((Get-ItemProperty -LiteralPath $p -Name 'DriverDesc' -ErrorAction SilentlyContinue).DriverDesc -match 'Radeon|AMD') { Set-ItemProperty -LiteralPath $p -Name 'EnableUlps' -Value 1 -ErrorAction SilentlyContinue }
    }
    Remove-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\USB' -Name 'DisableSelectiveSuspend' -ErrorAction SilentlyContinue
    RegSet 'HKLM:\SYSTEM\CurrentControlSet\Services\Ndu' 'Start' 2
    RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' 'DisablePagingExecutive' 0
    $wk = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
    foreach ($v in 'PauseUpdatesStartTime', 'PauseUpdatesExpiryTime', 'PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime', 'PauseQualityUpdatesStartTime', 'PauseQualityUpdatesEndTime') {
        Remove-ItemProperty -Path $wk -Name $v -ErrorAction SilentlyContinue
    }
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -Name 'NoAutoRebootWithLoggedOnUsers' -ErrorAction SilentlyContinue
    $tsp = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider'
    foreach ($v in 'LocalPriority', 'HostsPriority', 'DnsPriority', 'NetbtPriority') { Remove-ItemProperty -Path $tsp -Name $v -ErrorAction SilentlyContinue }
    $tpp = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters'
    foreach ($v in 'MaxUserPort', 'TcpTimedWaitDelay') { Remove-ItemProperty -Path $tpp -Name $v -ErrorAction SilentlyContinue }
    & netsh int tcp set heuristics default 2>$null | Out-Null
    Remove-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling' -Name 'PowerThrottlingOff' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance' -Name 'MaintenanceDisabled' -ErrorAction SilentlyContinue
    RegSet 'HKLM:\SYSTEM\CurrentControlSet\Control' 'WaitToKillServiceTimeout' '5000' 'String'
    & powercfg -h on 2>$null
    & bcdedit /set disabledynamictick no 2>$null | Out-Null
    & bcdedit /set useplatformtick no 2>$null | Out-Null
    Remove-Item -Path 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}' -Recurse -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search' -Name 'AllowCortana' -ErrorAction SilentlyContinue
    & dism /Online /Set-ReservedStorageState /State:Enabled 2>$null | Out-Null
    foreach ($svc in 'wuauserv', 'WaaSMedicSvc', 'UsoSvc', 'DoSvc') { & sc.exe config $svc start= demand | Out-Null; Start-Service $svc -ErrorAction SilentlyContinue }
    foreach ($g in (Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.PNPDeviceID -match '^PCI\\VEN_' })) {
        Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Enum\$($g.PNPDeviceID)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties" -Name 'MSISupported' -ErrorAction SilentlyContinue
    }
    Restore-Services
    Log 'Restored. Restart your PC. (Removed preinstalled apps must be reinstalled from the Store.)'
    Set-Busy $false
}

function Show-Text($title, $text) {
    $f = New-Object System.Windows.Forms.Form
    $f.Text = $title; $f.Size = New-Object System.Drawing.Size(760, 640)
    $f.StartPosition = 'CenterParent'; $f.BackColor = $bg
    $t = New-Object System.Windows.Forms.TextBox
    $t.Multiline = $true; $t.ReadOnly = $true; $t.ScrollBars = 'Vertical'
    $t.Dock = 'Fill'; $t.BackColor = $pnl; $t.ForeColor = $txt
    $t.Font = New-Object System.Drawing.Font('Consolas', 10)
    $t.Text = $text
    $f.Controls.Add($t)
    [void]$f.ShowDialog()
}

$GuideText = @'
================ VALORANT ================
In-game: Settings > Video
  Display Mode ............ Fullscreen
  Multithreaded Rendering . ON
  Material / Texture / Detail / UI Quality ... Low
  Vignette ................ Off
  VSync ................... Off
  Anti-Aliasing ........... None (or MSAA 2x)
  Anisotropic Filtering ... 1x
  Improve Clarity ......... Off
  Bloom / Distortion ...... Off
  Cast Shadows ............ Off
  NVIDIA Reflex ........... On (or On + Boost)
Vanguard needs TPM 2.0 + Secure Boot on Windows 11.
WEFIX never touches Vanguard or Riot files.

================ PUBG ================
  - Start PUBG once and change any graphics setting, then close it
    so WEFIX can write its competitive preset (backed up first).
  - In game: Display Mode Fullscreen, VSync Off, Motion Blur Off,
    FPS Cap Unlimited or 3 above your refresh rate.
  - Render Scale 100 (lower = blurry enemies). Sharpen On.
  - NVIDIA Reflex: On + Boost if your card supports it.
  - WEFIX also sets: true Fullscreen, Render Scale 100, FPS cap at
    your refresh rate + 3, and Inventory Character Render off
    (stops FPS drops while looting). Only values PUBG has already
    saved can be changed: set any missing one once in game.
  - DIRECTX (set in game, Settings > Graphics > Rendering):
      DirectX 11 Enhanced = best choice on most PCs.
      DirectX 12 = try on RTX / RX 6000+ cards; keep it only if
      hot drops stutter LESS than on DX11. WEFIX does not change it.
  - Hot-drop / fight stutters: press Game Prep before playing,
    keep PUBG on an SSD, and clean the shader cache once after
    every GPU driver update.
  - BattlEye is never touched by WEFIX.

================ GAME PREP ================
  - "Game Prep" closes background apps
    that waste RAM: OneDrive, Teams, Spotify, WhatsApp, AMD/Radeon
    software, MSI tools and more. They reopen when you start them.
  - It ASKS before closing Discord, Razer Synapse, G HUB, Antigravity,
    VS Code, browsers, Steam and Riot Client, and shows how much RAM
    each uses. Only apps that are actually running are listed.
  - Before/after RAM and process counts are shown in the log.

================ PC SCAN ================
  - WEFIX scans your PC every time it opens. It only reads settings
    and changes nothing.
  - DONE  = already optimized (unticked, so it is not applied twice)
    TO DO = not optimized yet
    N/A   = does not apply to this PC (game not installed, desktop
            vs laptop, one-time actions)
  - Hover a tag to see what was found. The log lists every TO DO
    item and a PC score (how much is already optimized).
  - After applying, WEFIX scans again so you can see what changed.

================ LATENCY TWEAKS (ADVANCED) ================
  - Extra latency + privacy tweaks from power-user packs:
    MPO off (flicker/stutter fix), CPU C-states off (desktops),
    NetBIOS off, NDIS buffer tracking off, device power saving
    off, and telemetry domains blocked in the hosts file.
  - All are reversible with Restore. MPO and C-states are the
    ones most likely to help gaming; the rest are small.

================ SECURITY TRADE-OFFS (RISKY) ================
  - These turn OFF Windows security features for a small FPS /
    latency gain. They are OFF by default and never run in
    ONE CLICK. Tick them only if you understand the trade-off.
      VBS / Isolated User Mode  -> can raise FPS, lowers security
      DMA memory protection     -> removes a physical-attack defence
      Kernel memory mitigations -> weakens malware defence
      Event / trace logging     -> breaks Event Viewer / support
  - All need a restart and are undone by Restore (logging and the
    bcdedit boot settings are reverted to Windows defaults).
  - If you share this PC, do online banking on it, or it is a work
    machine, leave these OFF.

================ REPAIR / HEALTH ================
  - Use these when Windows itself is broken: crashes, errors,
    features not working, update failures, corrupt files.
  - "Fix Windows" runs the ticked repair tasks in their own window
    so you can watch progress. With nothing ticked it runs the
    standard pair: DISM repair, then SFC.
  - Order that works best: DISM quick check -> DISM repair -> SFC.
    DISM needs internet. Each can take 10-30 minutes.
  - CHKDSK /scan checks the C: drive read-only (safe, no restart).
  - Restart your PC after SFC or DISM repairs anything.
  - DLL errors in GAMES (VCRUNTIME140.dll, MSVCP140.dll, d3dx9...):
    tick "Fix game DLL errors" (Visual C++) and, for older games,
    "Fix DirectX DLL errors". SFC + DISM restore missing WINDOWS DLLs.
  - These are built-in Microsoft tools and official Microsoft
    downloads; nothing third-party is used.

================ SERVICES ================
  - Each service's original startup type and each task's state is
    saved once to WEFIX_Backup\services_backup.json. Restore puts
    every one back exactly as it was.
  - Never touched: networking, audio, GPU drivers, Defender,
    Windows Update, Store, Xbox, BattlEye, Vanguard.
  - AMD services stay on automatically if your main card is a Radeon.
  - The ADVANCED items are off by default: tick them only if you
    don't use RGB software, Phone Link or Bluetooth extras.

================ GTA V / FIVEM ================
  - Run WEFIX once, start FiveM once, close it, then Apply again
    so the graphics preset can be written.
  - Resolution 1280x720 or 1600x900 on weak PCs.
  - Use fullscreen or borderless, VSync Off.
  - Close Chrome, Discord overlay and launchers while playing.
  - Join servers with fewer heavy MLOs / scripts.

================ NVIDIA CONTROL PANEL (full profile) ================
Manage 3D Settings > Global Settings. Recommended values:
  Image Sharpening ............. Off (scaling disabled)
  Ambient Occlusion ............ Off
  Anisotropic filtering ........ Off (set per-game in game)
  Antialiasing (all) ........... Off
  Background App Max Frame Rate  Off
  Low Latency Mode ............. On   (test On vs Ultra)
  Max Frame Rate ............... Off  (or refresh - 3 w/ capped setups)
  MFAA ......................... Off
  OpenGL rendering GPU ......... select YOUR GPU
  Power management mode ........ Prefer maximum performance
                                 (laptops: Optimal power)
  Preferred refresh rate ....... Highest available
  SILK Smoothness .............. Off (WEFIX unhides this option)
  Shader Cache ................. On  (size Unlimited or 10 GB)
  Texture filtering:
     Anisotropic sample optim .. Off
     Negative LOD bias ......... Allow
     Quality ................... High performance
     Trilinear optimization .... On
  Threaded optimization ........ On  (test On vs Off)
  Triple buffering ............. Off
  Vertical sync ................ Off
  VR pre-rendered frames ....... 1
Monitor Technology (if shown) .. Fixed Refresh
G-Sync: optional. It can add a little input delay when your FPS is
  below your refresh rate, so for pure low-latency competitive play
  many leave it OFF. Keep it on only if you prefer no tearing.
GPU priority is set by WEFIX. Double-check per game:
  Settings > System > Display > Graphics > pick the game >
  Options > High performance.

================ AMD RADEON SOFTWARE (full profile) ================
Radeon Software (Adrenalin) > Gaming > Graphics. Set Global, then
per game. Recommended for FPS + low latency:
  Radeon Anti-Lag ............. Enabled   (lower input latency)
  Radeon Chill ................ Disabled  (it caps FPS to save power)
  Radeon Boost ................ Disabled  (can blur in fast motion)
  Radeon Image Sharpening ..... Optional  (80% looks good, tiny cost)
  Radeon Enhanced Sync ........ Disabled  for pure low latency
  Wait for Vertical Refresh ... Off, unless application specifies
  Anti-Aliasing ............... Use application settings
  Anisotropic Filtering ....... Use application settings (or Off)
  Texture Filtering Quality ... Performance
  Surface Format Optimization . Enabled
  Tessellation Mode ........... Override: AMD optimized (or 8x)
  OpenGL Triple Buffering ..... Off
Graphics Profile ............. pick Esports / Standard, NOT
                               "Optimize for power saving".
FreeSync ..................... turn ON in Radeon Software AND on the
                               monitor if both support it (smoother).
Performance tab (Tuning): leave on Default - WEFIX does NOT overclock
  or change power limits (that risks crashes / heat).
WEFIX already does for AMD: disables ULPS (stutter fix), sets GPU MSI
  mode, clears the AMD shader cache, and keeps Radeon services when a
  Radeon is your main card.
Streaming on AMD: in OBS use the AMD HW H.264 (AVC) encoder.
AMD ReLive (built in - no OBS needed):
  - Turn on in Radeon Software > Settings > General > ReLive (or the
    Recording & Streaming tab). It captures/streams on the GPU (AMF),
    so very low CPU use - great for weak CPUs.
  - Instant Replay saves the last 30-60s on a hotkey (default
    Ctrl+Shift+S); start/stop Record is Ctrl+Shift+R.
  - Set Recording Resolution, FPS and Bitrate there. ~30-50 Mbps for
    local 1080p60 clips; lower bitrate for live streaming.
  - Use ReLive OR OBS, not both at once - they fight for the encoder.
  - OBS wins for scenes, overlays and a webcam layout; ReLive is
    lighter and simpler for quick clips and solo streams.

================ MOUSE / 1000 Hz - THE SAFE WAY ================
Windows cannot force polling rate. WEFIX already removed pointer
acceleration and reduced input queue delay. For 1000 Hz:
  1. Use your mouse's own software:
       Logitech  -> G HUB   (Report Rate 1000)
       Razer     -> Synapse (Polling Rate 1000)
       SteelSeries -> GG, Corsair -> iCUE, Glorious -> Core
  2. Many gaming mice save the rate to onboard memory, so you can
     set 1000, then close the software.
  3. Plug the mouse into a REAR motherboard USB port, not a hub or
     front-panel port.
  4. Check it with a free web tool: search "mouse rate checker"
     and move the mouse fast - it should read about 1000 Hz.
  5. A basic / office mouse with no software is locked at 125 Hz.
     A cheap 1000 Hz gaming mouse is the real fix, not a tool.

AVOID driver tools (HIDUSBF / "Mouse Rate Adjuster"): they install
an UNSIGNED kernel driver. Valorant's Vanguard (and BattlEye) can
refuse to start or flag it, they need Secure Boot off, and
antivirus marks them as hacktools. The mouse-software method above
gives the same 1000 Hz with none of that risk.

================ HIGH-END PC ================
  - BIOS: turn on EXPO (AMD) or XMP (Intel) so RAM runs at its
    rated speed. Biggest free FPS gain in FiveM and Valorant.
  - BIOS: Resizable BAR / Smart Access Memory ON.
  - If you only game on the graphics card, disable the CPU's
    integrated GPU in BIOS (frees RAM, stops AMD/Intel software).
  - Monitor cable in the GRAPHICS CARD, not the motherboard.
  - Windows Display settings: set your full refresh rate
    (144 / 165 / 240 Hz). Many PCs are stuck at 60 Hz.
  - NVIDIA: G-SYNC on + VSync On in Control Panel + Reflex On in
    game + cap FPS 3 below refresh. Or uncapped for lowest latency.
  - Valorant: raise Material/Texture/Detail to High if FPS stays
    well above your refresh rate. Keep Vignette, Bloom off.
  - Keep GPU and chipset drivers current from NVIDIA / AMD.

================ FIVEM ERROR FIXES ================
  - Common FiveM error codes and what fixes them:
      "FilePathOpenFailed" / files missing  -> Stop antivirus
         deleting FiveM files (Defender exclusion).
      handshake / failed to connect         -> Allow FiveM + GTA
         through the firewall.
      "couldnt load component" / corrupt    -> Clean FiveM cache,
         then Force re-verify (caches.xml).
      "out of memory" / sysmem              -> let Windows manage
         the pagefile (ADVANCED), then restart.
      entitlement / DLC / Rockstar login    -> open GTA V once in
         Steam/Epic/Rockstar and sign in; not a Windows fix.
      black screen ~5s on alt-tab / minimise -> run "Fix FiveM/GTA
         black screen on alt-tab", and set Screen Type = Borderless
         in game (exclusive Fullscreen causes the black flash).
  - Missing DLL errors in FiveM: also run "Fix game DLL errors"
    (Visual C++) in Repair / Health.
  - Restore removes the firewall rules and the Defender exclusion.

================ WINDOWS UPDATE CONTROL ================
  - "Pause Windows Update" stops updates downloading or rebooting
    for 35 days. Fully reversible - Restore un-pauses it.
  - "Stop auto-restart" blocks the surprise reboot mid-game.
  - These keep you SAFE: you still get security patches when you
    choose to update.
  - "ADVANCED: fully block Windows Update" turns it off completely
    (like Windows Update Blocker). You then get NO security patches
    until Restore turns it back on - only for a dedicated gaming PC.

================ 100% CPU USAGE ================
  - Press "CPU Check" while the problem is happening (or with the
    game open). It names the process eating CPU and what to do.
  - Windows Update / Defender spikes after boot are normal for
    10-20 minutes. Let them finish once, then restart.
  - Task Manager > Startup apps: disable launchers you don't need.
  - Laptops: plug in the charger, clean the fans, use a cooling pad.
    A hot CPU throttles and shows 100% at low clock speed.
  - Still stuck at 100%? Run a full Defender scan for miners/malware.

================ KEYBOARD + MOUSE (KBM) LATENCY ================
  - Tweaks for the lowest mouse/keyboard input lag:
      KBM driver priority (CSRSS) raised,
      Sticky / Filter / Toggle keys off (no pop-ups mid-game),
      USB power saving off so ports never sleep.
  - WEFIX already set low mouse/keyboard input queues and turned
    off pointer acceleration (Performance section).
  - For 1000 Hz polling, see "Mouse / 1000 Hz - the safe way".
  - All reverted by Restore (needs a restart for USB + CSRSS).

================ WINDOWS CACHE ================
  - "Clean Windows" empties %temp%, Windows Temp, crash dumps,
    Prefetch and the Windows Update download cache. No restart.
  - Shader cache and Recycle Bin are only cleaned when you tick them.

================ FIVEM CACHE ================
  - "Clean FiveM" clears the server cache, NUI cache, logs and crash
    files. It offers to close FiveM first if it is running.
  - Use it when a server update causes missing textures, crashes on
    join or heavy stutter.
  - "FiveM full reset" (ticked only) also deletes the game cache:
    fixes stubborn crashes, but FiveM re-downloads those files.

================ ADVANCED NETWORK (TCP OPTIMIZER PACK) ================
  - WEFIX now applies the safe SpeedGuide TCP Optimizer settings:
    scaling heuristics off, CTCP, chimney off, host-resolution
    priority, wider ports, throttling + Nagle already handled.
  - The Fortnite "block high-ping sub-servers" method (tracert to
    Epic servers, then block the worst IPs in the firewall) is a
    MANUAL, game-specific trick. WEFIX does NOT auto-block IPs -
    blocking the wrong server can break matchmaking. The .lnk
    shortcuts you have just open Firewall (wf.msc) and network
    adapters (ncpa.cpl); TCP Optimizer is a separate program.
  - AdwCleaner (Malwarebytes) is a legit one-off adware remover;
    run it only if you think you have adware, not as a routine.

================ PING / PACKET LOSS ================
  - Ethernet beats Wi-Fi every time.
  - Use "Test Ping / Loss" to see if loss is your router or ISP.
  - Pause downloads, streaming and cloud sync while gaming.
  - Task Manager > Startup apps: disable launchers you don't need.

================ STREAMING (OBS) ================
  - Tick "OBS / streaming prep" (Performance / FPS group) then Apply.
    It sets OBS to Above Normal priority and turns on hardware GPU
    scheduling so streaming uses less CPU. Reversible via Restore.
  - BIGGEST CPU FIX - in OBS, Settings > Output (Output Mode Advanced):
      Encoder = NVIDIA NVENC H.264 (NVIDIA) or AMD HW H.264 / AVC (AMD).
      This encodes on the GPU, not the CPU. Use x264 only if your PC
      has no hardware encoder.
  - Settings > Video:
      Output (Scaled) Resolution 1280x720 (use 1920x1080 only if your
      GPU handles it). FPS 30 or 60 - 720p60 / 1080p30 is the sweet spot.
  - Use Game Capture, not Display or Window Capture (far lighter).
  - Right-click the preview > Disable Preview while live (saves GPU).
  - Settings > Advanced > Process Priority = Above Normal.
  - If you must use x264: Preset veryfast, never "slow".
  - Keep GPU drivers updated - NVENC / AMD AVC quality improves with drivers.
  - WEFIX never edits your OBS scenes or config files.

  --- WEBCAM / CAM ON ---
  - A camera adds CPU load. In the camera source > Properties:
      Resolution/FPS Type = Custom.
      Set Resolution + FPS to what you actually show (e.g. 1280x720
      at 30 FPS) - do NOT capture 1080p60 for a small cam box.
  - Video Format: if CPU is high try MJPEG; if the cam lags or drops,
    switch back to YUY2 / NV12. Keep whichever looks smoother.
  - Right-click the camera source > Deactivate when not shown, so it
    only runs while it is actually on screen.
  - Match the cam FPS to your canvas FPS (usually 30).
  - Close the camera's own app (Logi Capture, G HUB, OEM webcam tool)
    while streaming - it fights OBS for the device and wastes CPU.
  - Background removal: use NVIDIA Broadcast (runs on the GPU) instead
    of a CPU-based remover if you have an NVIDIA card.
  - Turn OFF "Use Buffering" on the device for lower cam delay.
'@

# ==========================================================================
#  UI  (modern layout: sidebar categories, tweak cards, status badges)
# ==========================================================================
function RGB($r, $g, $b) { [System.Drawing.Color]::FromArgb($r, $g, $b) }
$bg      = RGB 11 15 20
$side    = RGB 16 21 28
$card    = RGB 22 27 34
$cardOn  = RGB 17 38 46
$line    = RGB 38 44 54
$acc     = RGB 0 229 255
$green   = RGB 86 211 100
$amber   = RGB 255 197 61
$red     = RGB 255 107 107
$txt     = RGB 230 237 243
$dim     = RGB 139 148 158
$pnl     = $card

function F($size, $style = 'Regular', $family = 'Segoe UI') { New-Object System.Drawing.Font($family, [single]$size, [System.Drawing.FontStyle]$style) }

function Set-Round($c, [int]$r) {
    $w = $c.Width; $h = $c.Height; $d = 2 * $r
    if ($w -le $d -or $h -le $d) { return }
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddArc(0, 0, $d, $d, 180, 90)
    $p.AddArc($w - $d - 1, 0, $d, $d, 270, 90)
    $p.AddArc($w - $d - 1, $h - $d - 1, $d, $d, 0, 90)
    $p.AddArc(0, $h - $d - 1, $d, $d, 90, 90)
    $p.CloseFigure()
    $c.Region = New-Object System.Drawing.Region($p)
}

function New-Label($text, $x, $y, $w, $h, $font, $color) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y)
    $l.Size = New-Object System.Drawing.Size($w, $h)
    $l.Font = $font; $l.ForeColor = $color; $l.BackColor = [System.Drawing.Color]::Transparent
    return $l
}

function New-Btn($text, $x, $y, $w, $h, $primary) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x, $y)
    $b.Size = New-Object System.Drawing.Size($w, $h)
    $b.FlatStyle = 'Flat'; $b.FlatAppearance.BorderSize = 0
    $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    if ($primary) {
        $b.BackColor = $acc; $b.ForeColor = RGB 6 20 26
        $b.FlatAppearance.MouseOverBackColor = RGB 102 240 255
        $b.Font = F 10.5 'Bold'
    } else {
        $b.BackColor = RGB 30 37 46; $b.ForeColor = $txt
        $b.FlatAppearance.MouseOverBackColor = RGB 42 51 63
        $b.Font = F 9 'Bold'
    }
    Set-Round $b 8
    return $b
}

function Set-Badge($l, $s) {
    switch ($s) {
        'done'  { $l.Text = 'DONE';  $l.BackColor = RGB 18 58 34; $l.ForeColor = $green }
        'todo'  { $l.Text = 'TO DO'; $l.BackColor = RGB 66 52 14; $l.ForeColor = $amber }
        'na'    { $l.Text = 'N/A';   $l.BackColor = RGB 33 38 46; $l.ForeColor = $dim }
        default { $l.Text = '...';   $l.BackColor = RGB 33 38 46; $l.ForeColor = $dim }
    }
}

# ---------- window ----------
$FW = 1180; $FH = 782
$form = New-Object System.Windows.Forms.Form
$form.Text = 'WEFIX OPTIMIZER BY WOLFIE'
$form.ClientSize = New-Object System.Drawing.Size($FW, $FH)
$form.StartPosition = 'CenterScreen'
$form.BackColor = $bg; $form.ForeColor = $txt
$form.Font = F 9
$form.FormBorderStyle = 'FixedSingle'; $form.MaximizeBox = $false

function New-Card($x, $y, $w, $h, $r = 12, $fill = $card) {
    $c = New-Object System.Windows.Forms.Panel
    $c.Location = New-Object System.Drawing.Point($x, $y); $c.Size = New-Object System.Drawing.Size($w, $h)
    $c.BackColor = $fill
    $form.Controls.Add($c); Set-Round $c $r
    return $c
}

# ---------- sidebar ----------
$sb = New-Object System.Windows.Forms.Panel
$sb.Location = New-Object System.Drawing.Point(0, 0); $sb.Size = New-Object System.Drawing.Size(230, $FH); $sb.BackColor = $side
$form.Controls.Add($sb)
$logoTile = New-Object System.Windows.Forms.Panel
$logoTile.Location = New-Object System.Drawing.Point(18, 20); $logoTile.Size = New-Object System.Drawing.Size(40, 40); $logoTile.BackColor = RGB 17 38 46
$sb.Controls.Add($logoTile); Set-Round $logoTile 11
$logoTile.Controls.Add((New-Label '>_' 7 6 34 28 (F 15 'Bold' 'Consolas') $green))
$sb.Controls.Add((New-Label 'WEFIX' 68 18 150 24 (F 16 'Bold') $txt))
$sb.Controls.Add((New-Label 'OPTIMIZER  -  BY WOLFIE' 70 44 160 14 (F 7.5 'Bold') $acc))

$NavNames = [ordered]@{
    'ALL'                                     = 'All tweaks'
    'PERFORMANCE / FPS'                       = 'Performance'
    'NETWORK: PING / LATENCY / PACKET LOSS'   = 'Network + Ping'
    'GAMES: VALORANT / GTA V / FIVEM / PUBG'  = 'Games'
    'KEYBOARD + MOUSE (KBM) LATENCY'          = 'Keyboard + Mouse'
    'WINDOWS CACHE'                           = 'Windows Cache'
    'FIVEM CACHE'                             = 'FiveM Cache'
    'FIVEM ERROR FIXES'                       = 'FiveM Fixes'
    '100% CPU USAGE FIX'                      = 'CPU Fix'
    'LATENCY TWEAKS (ADVANCED)'               = 'Latency Tweaks'
    'SECURITY TRADE-OFFS (RISKY - OFF BY DEFAULT)' = 'Risky Tweaks'
    'REPAIR / HEALTH'                         = 'Repair Windows'
    'SERVICES (BACKED UP, RESTORABLE)'        = 'Services'
    'DEBLOAT (SAFE)'                          = 'Debloat'
    'WINDOWS UPDATE CONTROL'                  = 'Windows Update'
}
$NavColors = @((RGB 0 229 255), (RGB 86 211 100), (RGB 106 155 204), (RGB 217 119 87), (RGB 230 180 90), (RGB 255 197 61), (RGB 120 140 93), (RGB 196 102 134), (RGB 0 200 160), (RGB 255 160 80), (RGB 255 107 107), (RGB 150 130 220), (RGB 139 148 158), (RGB 110 200 120), (RGB 90 180 220))
$sb.Controls.Add((New-Label 'MENU' 22 96 150 14 (F 7 'Bold') $dim))
$NavItems = @()
$ny = 114
$ci = 0
foreach ($k in $NavNames.Keys) {
    $np = New-Object System.Windows.Forms.Panel
    $np.Location = New-Object System.Drawing.Point(12, $ny); $np.Size = New-Object System.Drawing.Size(206, 26)
    $np.BackColor = $side; $np.Cursor = [System.Windows.Forms.Cursors]::Hand; $np.Tag = $k
    $dot = New-Object System.Windows.Forms.Panel
    $dot.Location = New-Object System.Drawing.Point(12, 10); $dot.Size = New-Object System.Drawing.Size(10, 10); $dot.BackColor = $NavColors[$ci]
    $np.Controls.Add($dot); Set-Round $dot 5
    $nl = New-Label $NavNames[$k] 32 6 108 18 (F 9.5 'Bold') $dim
    $nc = New-Label '' 142 6 54 18 (F 8.5 'Bold' 'Consolas') $dim
    $nc.TextAlign = 'MiddleRight'
    $nl.Tag = $k; $nc.Tag = $k; $dot.Tag = $k
    $nl.Cursor = $np.Cursor; $nc.Cursor = $np.Cursor; $dot.Cursor = $np.Cursor
    $np.Controls.Add($nl); $np.Controls.Add($nc)
    foreach ($c in $np, $nl, $nc, $dot) { $c.Add_Click({ Show-Category $this.Tag }) }
    $sb.Controls.Add($np); Set-Round $np 8
    $NavItems += [pscustomobject]@{ Key = $k; Panel = $np; Name = $nl; Count = $nc; Dot = $dot }
    $ny += 28; $ci++
}

$btnRP   = New-Btn 'Create Restore Point' 16 546 198 32 $false
$btnG    = New-Btn 'Guides' 16 584 198 32 $false
$btnRest = New-Btn 'Restore backup' 16 622 198 32 $false
$sb.Controls.Add($btnRP); $sb.Controls.Add($btnG); $sb.Controls.Add($btnRest)

$prof = New-Object System.Windows.Forms.Panel
$prof.Location = New-Object System.Drawing.Point(16, 664); $prof.Size = New-Object System.Drawing.Size(198, 54); $prof.BackColor = $card
$sb.Controls.Add($prof); Set-Round $prof 12
$pTile = New-Object System.Windows.Forms.Panel
$pTile.Location = New-Object System.Drawing.Point(12, 11); $pTile.Size = New-Object System.Drawing.Size(32, 32); $pTile.BackColor = RGB 17 38 46
$prof.Controls.Add($pTile); Set-Round $pTile 9
$pTile.Controls.Add((New-Label '>_' 6 6 26 22 (F 12 'Bold' 'Consolas') $green))
$prof.Controls.Add((New-Label 'WOLFIE' 56 12 130 18 (F 10 'Bold') $txt))
$prof.Controls.Add((New-Label 'tool author' 56 32 130 16 (F 8) $dim))
$foot = New-Label "(c) 2026 WOLFIE  -  do not copy" 16 726 206 14 (F 7) $dim
$foot.TextAlign = 'MiddleCenter'
$sb.Controls.Add($foot)

# ---------- main header ----------
$X = 254; $W = 902
$SecTitle = New-Label 'All tweaks' $X 18 560 34 (F 20 'Bold') $txt
$form.Controls.Add($SecTitle)
$kind = 'Desktop'; if ($Hw.Laptop) { $kind = 'Laptop' }
$hwLine = ("{0}   |   {1} GB RAM   |   {2}   |   {3}" -f $Hw.Cpu, $Hw.Ram, $Hw.Gpu, $kind)
$form.Controls.Add((New-Label $hwLine $X 52 700 16 (F 8.5) $dim))

$form.Controls.Add((New-Label 'PROFILE' 986 14 170 14 (F 7.5 'Bold') $dim))
$Combo = New-Object System.Windows.Forms.ComboBox
$Combo.DropDownStyle = 'DropDownList'; $Combo.FlatStyle = 'Flat'
$Combo.Location = New-Object System.Drawing.Point(986, 30); $Combo.Size = New-Object System.Drawing.Size(170, 24)
$Combo.BackColor = $card; $Combo.ForeColor = $txt; $Combo.Font = F 9.5
[void]$Combo.Items.Add(("Auto  ({0})" -f (Get-AutoTier $Hw)))
foreach ($p in 'Potato', 'Low-End', 'Mid-Range', 'High-End', 'Laptop') { [void]$Combo.Items.Add($p) }
$Combo.SelectedIndex = 0
$form.Controls.Add($Combo)

# ---------- stat cards (solid colour cards with a circular progress ring) ----------
$statY = 76; $cardW = 216; $cardH = 116; $gap = 13
$specs = @(
    @{ Lbl = 'PC SCORE'; Sub = 'optimized';      Val = '--';   Tint = (RGB 20 160 140) },
    @{ Lbl = 'DONE';     Sub = 'tweaks applied'; Val = '0';    Tint = (RGB 76 170 84) },
    @{ Lbl = 'TO DO';    Sub = 'remaining';      Val = '0';    Tint = (RGB 231 142 54) },
    @{ Lbl = 'FREED';    Sub = 'disk space';     Val = '0 MB'; Tint = (RGB 78 122 200) }
)
$StCards = @(); $statVals = @()
$sx = $X
foreach ($sp in $specs) {
    $cd = New-Card $sx $statY $cardW $cardH 16 $sp.Tint
    $cd.Tag = @{ Frac = 0.0; Ring = [System.Drawing.Color]::White; Track = [System.Drawing.Color]::FromArgb(70, 255, 255, 255) }
    $cd.Add_Paint({
        param($sender, $e)
        $g = $e.Graphics; $g.SmoothingMode = 'AntiAlias'
        $info = $sender.Tag
        $d = 66; $rx = [int](($sender.Width - $d) / 2); $ry = 12
        $p1 = New-Object System.Drawing.Pen ($info.Track), 9
        $g.DrawEllipse($p1, $rx, $ry, $d, $d); $p1.Dispose()
        $frac = [math]::Max(0.0, [math]::Min(1.0, [double]$info.Frac))
        if ($frac -gt 0) {
            $p2 = New-Object System.Drawing.Pen ($info.Ring), 9
            $p2.StartCap = 'Round'; $p2.EndCap = 'Round'
            $g.DrawArc($p2, $rx, $ry, $d, $d, -90, [single]($frac * 360)); $p2.Dispose()
        }
    })
    $v = New-Label $sp.Val 8 30 200 30 (F 16 'Bold') ([System.Drawing.Color]::White)
    $v.TextAlign = 'MiddleCenter'
    $cd.Controls.Add($v)
    $tl = New-Label $sp.Lbl 10 82 196 16 (F 9 'Bold') ([System.Drawing.Color]::White)
    $tl.TextAlign = 'MiddleCenter'; $cd.Controls.Add($tl)
    $sl = New-Label $sp.Sub 10 98 196 14 (F 7.5) ([System.Drawing.Color]::FromArgb(220, 255, 255, 255))
    $sl.TextAlign = 'MiddleCenter'; $cd.Controls.Add($sl)
    $StCards += $cd; $statVals += $v
    $sx += $cardW + $gap
}
$StScoreV = $statVals[0]; $StDoneV = $statVals[1]; $StTodoV = $statVals[2]; $StFreedV = $statVals[3]

function Set-Ring($card, $frac) { $card.Tag.Frac = $frac; $card.Invalidate() }

function Update-Score($score, $done, $todo) {
    $total = $done + $todo; if ($total -le 0) { $total = 1 }
    $StScoreV.Text = "$score%"
    $StDoneV.Text = "$done"
    $StTodoV.Text = "$todo"
    Set-Ring $StCards[0] ($score / 100)
    Set-Ring $StCards[1] ($done / $total)
    Set-Ring $StCards[2] ($todo / $total)
}

# ---------- action bar ----------
$abY = 206
$btnAll  = New-Btn 'AUTO-TUNE THIS PC' $X $abY 160 44 $true
$bx = $X + 166
function Next-Btn($t, $w) { $b = New-Btn $t $script:bx $script:abY $w 44 $false; $script:bx += $w + 6; return $b }
$btnScan   = Next-Btn 'Scan PC' 72
$btnSel    = Next-Btn 'Apply Selected' 96
$btnCW     = Next-Btn 'Clean Win' 82
$btnCF     = Next-Btn 'Clean FiveM' 90
$btnRepair = Next-Btn 'Fix Windows' 90
$btnCP     = Next-Btn 'CPU Check' 80
$btnDiag   = Next-Btn 'Ping Test' 72
$btnGP     = Next-Btn 'Game Prep' 80
foreach ($b in $btnAll, $btnScan, $btnSel, $btnCW, $btnCF, $btnRepair, $btnCP, $btnDiag, $btnGP) { $form.Controls.Add($b) }

function New-Link($text, $x) {
    $l = New-Object System.Windows.Forms.LinkLabel
    $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, 266); $l.AutoSize = $true
    $l.Font = F 8.5 'Bold'; $l.LinkColor = $dim; $l.ActiveLinkColor = $acc; $l.LinkBehavior = 'HoverUnderline'
    $form.Controls.Add($l); return $l
}
$btnSA = New-Link 'Select all' $X
$btnSD = New-Link 'Safe defaults' ($X + 80)
$btnSN = New-Link 'Clear' ($X + 184)
$hint = New-Label 'Hover a badge to see what the scan found' ($X + 540) 266 362 18 (F 8.5) $dim
$hint.TextAlign = 'MiddleRight'
$form.Controls.Add($hint)
$Btns = @($btnAll, $btnScan, $btnSel, $btnCW, $btnCF, $btnRepair, $btnCP, $btnDiag, $btnGP, $btnRP, $btnG, $btnRest)

# ---------- tweak cards ----------
$flow = New-Object System.Windows.Forms.FlowLayoutPanel
$flow.Location = New-Object System.Drawing.Point($X, 294); $flow.Size = New-Object System.Drawing.Size($W, 350)
$flow.FlowDirection = 'TopDown'; $flow.WrapContents = $false; $flow.AutoScroll = $true; $flow.BackColor = $bg
$form.Controls.Add($flow)
$ScanTip = New-Object System.Windows.Forms.ToolTip
$Headers = @()
$lastG = ''
foreach ($it in $Items) {
    if ($it.G -ne $lastG) {
        $lastG = $it.G
        $h = New-Label $it.G 0 0 860 26 (F 8.5 'Bold') $acc
        $h.TextAlign = 'BottomLeft'
        $h.Margin = New-Object System.Windows.Forms.Padding(2, 8, 0, 6)
        $flow.Controls.Add($h); $Headers += $h
    }
    $cd = New-Object System.Windows.Forms.Panel
    $cd.Size = New-Object System.Drawing.Size(876, 60)
    $cd.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 8)
    $cd.Cursor = [System.Windows.Forms.Cursors]::Hand
    $cb = New-Object System.Windows.Forms.CheckBox
    $cb.Text = $it.T; $cb.Location = New-Object System.Drawing.Point(16, 9); $cb.Size = New-Object System.Drawing.Size(740, 22)
    $cb.ForeColor = $txt; $cb.BackColor = [System.Drawing.Color]::Transparent; $cb.Font = F 9.5 'Bold'
    $cb.Checked = [bool]$it.On
    $cd.BackColor = $(if ($cb.Checked) { $cardOn } else { $card })
    $cb.Add_CheckedChanged({ $this.Parent.BackColor = $(if ($this.Checked) { $cardOn } else { $card }) })
    $ds = New-Label $it.D 34 32 720 20 (F 8.5) $dim
    $ds.AutoEllipsis = $true; $ds.Cursor = $cd.Cursor
    $ScanTip.SetToolTip($ds, $it.D)
    $bd = New-Label '...' 776 18 84 24 (F 8 'Bold') $dim
    $bd.TextAlign = 'MiddleCenter'
    Set-Badge $bd ''
    $cd.Tag = $cb; $ds.Tag = $cb
    $cd.Add_Click({ $this.Tag.Checked = -not $this.Tag.Checked })
    $ds.Add_Click({ $this.Tag.Checked = -not $this.Tag.Checked })
    $cd.Controls.Add($cb); $cd.Controls.Add($ds); $cd.Controls.Add($bd)
    $flow.Controls.Add($cd)
    Set-Round $cd 10; Set-Round $bd 11
    $it.Cb = $cb; $it.St = $bd; $it.Card = $cd; $it.Status = ''
}

function Show-Category($k) {
    $flow.SuspendLayout()
    foreach ($h in $Headers) { $h.Visible = ($k -eq 'ALL') }
    foreach ($it in $Items) { $it.Card.Visible = (($k -eq 'ALL') -or ($it.G -eq $k)) }
    $flow.ResumeLayout()
    $flow.AutoScrollPosition = New-Object System.Drawing.Point(0, 0)
    $SecTitle.Text = $NavNames[$k]
    foreach ($n in $NavItems) {
        $on = ($n.Key -eq $k)
        $n.Panel.BackColor = $(if ($on) { RGB 28 36 46 } else { $side })
        $n.Name.ForeColor = $(if ($on) { $txt } else { $dim })
    }
}

function Update-Nav {
    foreach ($n in $NavItems) {
        $set = @($Items | Where-Object { ($n.Key -eq 'ALL' -or $_.G -eq $n.Key) -and ($_.Status -eq 'done' -or $_.Status -eq 'todo') })
        $d = @($set | Where-Object { $_.Status -eq 'done' }).Count
        if ($set.Count -eq 0) { $n.Count.Text = '-' } else { $n.Count.Text = "$d/$($set.Count)" }
        $n.Count.ForeColor = $(if ($set.Count -gt 0 -and $d -eq $set.Count) { $green } else { $dim })
    }
}

# ---------- progress + activity log ----------
$pt = New-Object System.Windows.Forms.Panel
$pt.Location = New-Object System.Drawing.Point($X, 652); $pt.Size = New-Object System.Drawing.Size($W, 4); $pt.BackColor = $card
$form.Controls.Add($pt)
$pf = New-Object System.Windows.Forms.Panel
$pf.Location = New-Object System.Drawing.Point(0, 0); $pf.Size = New-Object System.Drawing.Size(0, 4); $pf.BackColor = $acc
$pt.Controls.Add($pf)
function Set-Progress($v, $max) {
    if (-not $max -or $max -le 0) { $pf.Width = 0; return }
    $pf.Width = [int]([math]::Min(1, $v / $max) * $pt.Width)
}

$form.Controls.Add((New-Label 'ACTIVITY' $X 664 200 16 (F 7.5 'Bold') $dim))
$lw = New-Card $X 682 $W 86 10 (RGB 8 11 15)
$LogBox = New-Object System.Windows.Forms.TextBox
$LogBox.Multiline = $true; $LogBox.ReadOnly = $true; $LogBox.ScrollBars = 'Vertical'; $LogBox.BorderStyle = 'None'
$LogBox.Location = New-Object System.Drawing.Point(12, 8); $LogBox.Size = New-Object System.Drawing.Size(($W - 20), 70)
$LogBox.BackColor = RGB 8 11 15; $LogBox.ForeColor = $green; $LogBox.Font = F 9 'Regular' 'Consolas'
$lw.Controls.Add($LogBox)

# ---------- events ----------
$Combo.Add_SelectedIndexChanged({ Update-Thermal })
$btnSA.Add_LinkClicked({ foreach ($it in $Items) { if ($it.Card.Visible) { $it.Cb.Checked = $true } } })
$btnSD.Add_LinkClicked({ Set-Defaults })
$btnSN.Add_LinkClicked({ foreach ($it in $Items) { if ($it.Card.Visible) { $it.Cb.Checked = $false } } })
$btnSel.Add_Click({ Run-Items @($Items | Where-Object { $_.Cb.Checked }); Show-WefixSummary })
$btnAll.Add_Click({
    $tier = Get-AutoTier $Hw
    $lap = 'desktop'; if ($Hw.Laptop) { $lap = 'laptop' }
    Log ''
    Log '=== AUTO-TUNE (best configuration for this PC) ==='
    Log ("Detected: {0} | {1} GB RAM | {2} | {3}" -f $Hw.Cpu, $Hw.Ram, $Hw.Gpu, $lap)
    Log ("Chosen profile: {0}. Applying the safe recommended tweaks for your spec." -f $tier)
    if ($Hw.Laptop) { Log 'Laptop detected: thermal/battery-safe choices, hibernation kept, C-states left on.' }
    if ($Hw.Gpu -notmatch 'NVIDIA|GeForce|GTX|RTX') { Log 'No NVIDIA GPU: NVIDIA-only tweaks (MSI mode, SILK) are skipped.' }
    Log 'Advanced + security-risk tweaks are left OFF - tick them yourself if you want them.'
    Log 'A System Restore point is made first so you can roll back if anything feels wrong.'
    Set-Defaults
    Run-Items @($Items | Where-Object { $_.Cb.Checked })
    Start-WefixCpuCheck
    Start-WefixDiagnose
    Log ("Full log saved to: {0}" -f $LogFile)
    Show-WefixSummary
})
$btnScan.Add_Click({ Start-WefixScan })
$btnCW.Add_Click({ Start-WefixClean 'win' })
$btnCF.Add_Click({ Start-WefixClean 'fivem' })
$btnCP.Add_Click({ Start-WefixCpuCheck })
$btnDiag.Add_Click({ Start-WefixDiagnose })
$btnGP.Add_Click({ Start-WefixGamePrep })
$btnRepair.Add_Click({ Start-WefixRepair })
$btnRest.Add_Click({ Start-WefixRestore })
$btnRP.Add_Click({ Start-WefixRestorePoint })
$btnG.Add_Click({ Show-Text 'WEFIX OPTIMIZER - Guides' $GuideText })
$form.Add_Shown({ Start-WefixScan })

Show-Category 'ALL'
Update-Thermal
Log 'WEFIX OPTIMIZER BY WOLFIE  -  (c) 2026 WOLFIE. Original work, do not copy or re-upload.'
Log ("Ready. Detected profile: {0}" -f (Get-AutoTier $Hw))
Log 'Scanning your PC first to show what is already done...'
Log ("Backups, activity log and crash log are saved to: {0}" -f $BK)
try {
    [void]$form.ShowDialog()
} catch {
    Write-Crash 'main window' $_
    try { [void][System.Windows.Forms.MessageBox]::Show(("WEFIX hit an error and logged it to:`n" + $CrashLog + "`n`n" + $_.Exception.Message), 'WEFIX OPTIMIZER', 'OK', 'Error') } catch {}
}
