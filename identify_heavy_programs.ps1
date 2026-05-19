# Identify the 30 heaviest programs on the computer based on disk space usage.
# This script combines registry entries with directory size analysis for accuracy.

$Results = New-Object System.Collections.Generic.List[PSObject]

# 1. Get programs from Registry (64-bit and 32-bit)
$Paths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

foreach ($Path in $Paths) {
    Get-ItemProperty $Path -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.DisplayName -and ($_.InstallLocation -or $_.EstimatedSize)) {
            $SizeMB = 0
            if ($_.EstimatedSize) {
                $SizeMB = [Math]::Round($_.EstimatedSize / 1024, 2)
            }
            
            # If InstallLocation exists, try to get actual folder size (more accurate)
            if ($_.InstallLocation -and (Test-Path $_.InstallLocation)) {
                try {
                    $FolderSize = (Get-ChildItem $_.InstallLocation -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
                    if ($FolderSize -gt 0) {
                        $SizeMB = [Math]::Round($FolderSize / 1MB, 2)
                    }
                } catch {}
            }

            $Results.Add([PSCustomObject]@{
                Name = $_.DisplayName
                SizeMB = $SizeMB
                Location = $_.InstallLocation
            })
        }
    }
}

# 2. Also check common program folders directly for large directories that might not be in registry
$ProgramDirs = @("C:\Program Files", "C:\Program Files (x86)")
foreach ($Dir in $ProgramDirs) {
    if (Test-Path $Dir) {
        Get-ChildItem $Dir -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $FolderName = $_.Name
            # Check if we already have this in results (approximate match)
            if (!($Results.Name -contains $FolderName)) {
                $FolderSize = (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
                if ($FolderSize -gt 100MB) { # Only add if > 100MB
                    $Results.Add([PSCustomObject]@{
                        Name = $FolderName + " (Folder)"
                        SizeMB = [Math]::Round($FolderSize / 1MB, 2)
                        Location = $_.FullName
                    })
                }
            }
        }
    }
}

# 3. Sort and pick top 30
$Top30 = $Results | Sort-Object SizeMB -Descending | Select-Object -Unique Name, SizeMB, Location | Select-Object -First 30

# Output results
Write-Host "`n--- Top 30 Heaviest Programs (by Disk Size) ---`n" -ForegroundColor Cyan
$Top30 | Format-Table -Property Name, @{Label="Size (MB)"; Expression={$_.SizeMB}}, Location -AutoSize
