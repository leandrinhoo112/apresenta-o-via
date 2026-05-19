
function Get-SystemPerformanceSummary {
    $results = @{}

    # 1. Plano de Energia
    $powerPlan = powercfg /getactivescheme
    $results["Plano de Energia"] = $powerPlan

    # 2. Prioridade do Processador (Prioridade para Programas vs Servios de Segundo Plano)
    # 2 (hex 0x2) = Programas, 24 (hex 0x18) = Servios
    $priority = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name Win32PrioritySeparation -ErrorAction SilentlyContinue
    if ($priority.Win32PrioritySeparation -eq 2) {
        $results["Prioridade do Processador"] = "Ajustado para melhor desempenho de Programas (Ideal)"
    } elseif ($priority.Win32PrioritySeparation -eq 24) {
        $results["Prioridade do Processador"] = "Ajustado para Servios de Segundo Plano"
    } else {
        $results["Prioridade do Processador"] = "Valor customizado ($($priority.Win32PrioritySeparation))"
    }

    # 3. Memria Virtual (Arquivo de Paginao)
    $pageFile = Get-CimInstance Win32_PageFileUsage -ErrorAction SilentlyContinue
    if ($pageFile) {
        $results["Memria Virtual (Uso Atual)"] = "$($pageFile.CurrentUsage) MB de $($pageFile.AllocatedBaseSize) MB alocados"
    } else {
        $results["Memria Virtual"] = "Gerenciado pelo sistema ou no encontrado"
    }

    # 4. Modo de Jogo (Game Mode)
    $gameMode = Get-ItemProperty "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -ErrorAction SilentlyContinue
    $results["Modo de Jogo"] = if ($gameMode.AutoGameModeEnabled -eq 1) { "Ativado" } else { "Desativado" }

    # 5. Efeitos Visuais (Transparncia)
    $transparency = Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -ErrorAction SilentlyContinue
    $results["Efeitos de Transparncia"] = if ($transparency.EnableTransparency -eq 1) { "Ativado (Consome mais recursos)" } else { "Desativado (Mais rpido)" }

    # 6. Inicializao de Aplicativos (Contagem)
    $startupApps = Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -ErrorAction SilentlyContinue
    $results["Apps na Inicializao"] = "$($startupApps.PSObject.Properties.Name.Count) aplicativos encontrados"

    return $results
}

$summary = Get-SystemPerformanceSummary
Write-Host "`n--- RESUMO DE DESEMPENHO DO SISTEMA ---" -ForegroundColor Cyan
foreach ($key in $summary.Keys) {
    Write-Host "${key}: " -NoNewline -ForegroundColor White
    Write-Host $summary[$key] -ForegroundColor Yellow
}
Write-Host "---------------------------------------`n"
