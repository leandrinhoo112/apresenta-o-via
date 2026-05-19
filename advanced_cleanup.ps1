
Write-Host "Iniciando Limpeza Avanada e Otimizao..." -ForegroundColor Cyan

# 1. Desativar Aplicativos de Inicializao Pesados e Suspeitos
Write-Host "Limpando inicializao..." -ForegroundColor Yellow

$startupKeys = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
)

$targetApps = @(
    "OneDrive", "Steam", "Discord", "utweb", "EADM", "EpicGamesLauncher", 
    "RiotClient", "Opera GX Stable", "Powder", "Adobe Acrobat Synchronizer", 
    "Snap Camera", "Mission Below Custom 20672", "NoPing", "WSUpdateHelper"
)

foreach ($keyPath in $startupKeys) {
    if (Test-Path $keyPath) {
        foreach ($app in $targetApps) {
            if ((Get-ItemProperty $keyPath -ErrorAction SilentlyContinue).$app) {
                Remove-ItemProperty -Path $keyPath -Name $app -Force -ErrorAction SilentlyContinue
                Write-Host "[-] Desativado: $app"
            }
        }
    }
}

# 2. Desativar Telemetria (Privacidade e Performance)
Write-Host "Desativando Telemetria e Coleta de Dados..." -ForegroundColor Yellow
# Desativar experincias conectadas e telemetria
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Value 0 -ErrorAction SilentlyContinue
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "AllowTelemetry" -Value 0 -ErrorAction SilentlyContinue

# Desativar Cortana (se existir)
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortana" -Value 0 -ErrorAction SilentlyContinue

# 3. Gerenciamento de Servios (Otimizao)
Write-Host "Otimizando servios do sistema..." -ForegroundColor Yellow

$servicesToDisable = @(
    "DiagTrack",       # Experincias do Usurio Conectado e Telemetria
    "dmwappushservice", # Servio de Roteamento de Mensagens de Push do WAP (Telemetria)
    "SysMain",          # Antigo Superfetch (pode causar picos de disco)
    "WSearch",          # Windows Search (Opcional, mas libera muitos recursos)
    "MapsBroker",       # Gerenciador de Mapas Baixados
    "XblAuthManager",   # Xbox Live Auth (se no usar Xbox)
    "XblGameSave",      # Xbox Live Game Save
    "XboxNetApiSvc"     # Xbox Live Networking Service
)

foreach ($serviceName in $servicesToDisable) {
    if (Get-Service -Name $serviceName -ErrorAction SilentlyContinue) {
        Stop-Service -Name $serviceName -Force -ErrorAction SilentlyContinue
        Set-Service -Name $serviceName -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "[-] Servio desativado: $serviceName"
    }
}

# 4. Remover "Notcias e Interesses" da Barra de Tarefas (Libera Memria)
Write-Host "Desativando News and Interests..." -ForegroundColor Yellow
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds" -Name "ShellFeedsTaskbarViewMode" -Value 2 -ErrorAction SilentlyContinue

Write-Host "`nLimpeza e Otimizao concludas!" -ForegroundColor Green
Write-Host "Recomendamos reiniciar o sistema para efeitos completos." -ForegroundColor Green
