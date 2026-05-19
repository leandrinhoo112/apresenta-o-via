Write-Host "Iniciando otimizao do sistema e rede..." -ForegroundColor Cyan

# 1. Otimizao de Rede (TCP/IP)
Write-Host "Limpando caches de rede..."
ipconfig /flushdns
netsh winsock reset
netsh int ip reset

Write-Host "Otimizando parmetros TCP..."
# Desativar limite de largura de banda para rede bsica
netsh int tcp set global autotuninglevel=normal
netsh int tcp set global rss=enabled
netsh int tcp set global rsc=enabled
netsh int tcp set global fastopen=enabled

# 2. Limpeza de Arquivos Temporrios (Melhora performance do disco)
Write-Host "Limpando arquivos temporrios do sistema..."
$tempPaths = @("C:\Windows\Temp\*", "$env:TEMP\*", "C:\Windows\Prefetch\*")
foreach ($path in $tempPaths) {
    Remove-Item $path -Recurse -Force -ErrorAction SilentlyContinue
}

# 3. Desativar hibernao (libera espao e pode melhorar o boot em alguns casos)
# powercfg -h off  # Comentado pois pode ser agressivo, mas  uma opo.

# 4. Ajustar plano de energia (Garantir Alto Desempenho)
$highPerf = powercfg /list | Select-String "Alto desempenho"
if ($highPerf) {
    $guid = $highPerf.ToString().Split()[3]
    powercfg /setactive $guid
}

Write-Host "Otimizao concluda com sucesso!" -ForegroundColor Green
Write-Host "IMPORTANTE: Voc precisa reiniciar o computador para que todas as mudanas entrem em vigor." -ForegroundColor Yellow
