# Script to uninstall and permanently delete specified programs.
# WARNING: This script will attempt to remove files and registry entries.

$ProgressPreference = 'SilentlyContinue'

# 1. Kill related processes
$ProcessNames = @("Opera", "EpicGamesLauncher", "Roblox", "Warsaw", "AfterShot", "Steam")
foreach ($proc in $ProcessNames) {
    Get-Process $proc -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}

Write-Host "--- Iniciando limpeza profunda ---" -ForegroundColor Cyan

# 2. Sequential Uninstall (using discovered strings)
$UninstallJobs = @(
    # Epic Games Launcher
    @{ Name = "Epic Games Launcher"; Cmd = 'MsiExec.exe'; Args = '/X{ABE69317-4998-4FE9-BC3E-36AFCD2CBD49} /qn /norestart' },
    # Upscayl
    @{ Name = "Upscayl"; Cmd = 'C:\Program Files\Upscayl\Uninstall Upscayl.exe'; Args = '/allusers /S' },
    # Corel AfterShot (multiple components)
    @{ Name = "Corel AfterShot Pro 3"; Cmd = 'MsiExec.exe'; Args = '/X{135781FB-026A-4164-838C-0C447783C32B} /qn' },
    @{ Name = "Corel AfterShot Pro 3 IPM"; Cmd = 'MsiExec.exe'; Args = '/X{2B482BD8-191A-4D79-8E8B-10AB97176A34} /qn' },
    # Warsaw (Banking Security - Careful removal)
    @{ Name = "Warsaw"; Cmd = 'C:\Program Files\Topaz OFD\Warsaw\unins000.exe'; Args = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' },
    # Overcooked 2
    @{ Name = "Overcooked! 2"; Cmd = 'C:\GOG Games\Overcooked! 2\unins000.exe'; Args = '/VERYSILENT /SUPPRESSMSGBOXES' },
    # PES 2016
    @{ Name = "PES 2016"; Cmd = 'C:\Program Files (x86)\Pro Evolution Soccer 2016\unins000.exe'; Args = '/VERYSILENT /SUPPRESSMSGBOXES' },
    # Copilot
    @{ Name = "Copilot"; Cmd = 'C:\Program Files (x86)\Microsoft\Copilot\Application\147.0.3912.60\Installer\copilot_setup.exe'; Args = '--uninstall --mscopilot --channel=stable --system-level --verbose-logging' },
    # Opera GX
    @{ Name = "Opera GX"; Cmd = "$env:LOCALAPPDATA\Programs\Opera GX\opera.exe"; Args = '/uninstall /silent' }
)

foreach ($job in $UninstallJobs) {
    if (Test-Path $job.Cmd) {
        Write-Host "Desinstalando $($job.Name)..." -ForegroundColor Yellow
        Start-Process -FilePath $job.Cmd -ArgumentList $job.Args -Wait -ErrorAction SilentlyContinue
    }
}

# 3. Force Delete Folders (for leftover/large files)
$FoldersToDelete = @(
    "C:\Program Files\Epic Games",
    "C:\Program Files (x86)\Epic Games",
    "C:\GOG Games\Overcooked! 2",
    "C:\Program Files (x86)\Pro Evolution Soccer 2016",
    "C:\Program Files (x86)\Steam\steamapps\common\EA SPORTS FC 25", # Optional based on heavy list
    "C:\Program Files (x86)\Steam\steamapps\common\Hollow Knight Silksong",
    "C:\Program Files (x86)\Steam\steamapps\common\Enigma of Fear",
    "C:\Program Files (x86)\Steam\steamapps\common\Golf With Your Friends",
    "$env:LOCALAPPDATA\Programs\Opera GX",
    "$env:LOCALAPPDATA\Roblox",
    "C:\Program Files\Upscayl",
    "C:\Program Files\Topaz OFD", # Warsaw folder
    "C:\Program Files\Corel\Corel AfterShot Pro 3"
)

foreach ($folder in $FoldersToDelete) {
    if (Test-Path $folder) {
        Write-Host "Removendo pasta: $folder" -ForegroundColor Magenta
        Remove-Item -Path $folder -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 4. Steam cleanup (specific .acf files helper to let Steam know they are gone)
# This is advanced but helps prevent Steam from trying to 'repair' them.
$SteamApps = "C:\Program Files (x86)\Steam\steamapps"
if (Test-Path $SteamApps) {
    Get-ChildItem $SteamApps -Filter "*.acf" | ForEach-Object {
        $content = Get-Content $_.FullName
        if ($content -match "Hollow Knight Silksong|Enigma of Fear|Golf With Your Friends|EA SPORTS FC 25") {
            Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
        }
    }
}

Write-Host "`n--- Limpeza concluída! Programas removidos permanentemente. ---" -ForegroundColor Green
