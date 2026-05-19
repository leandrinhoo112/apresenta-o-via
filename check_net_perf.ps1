# 1. Wi-Fi Signal and Channel
$wifiInfo = netsh wlan show interfaces

# 2. DNS Settings
$dnsInfo = Get-DnsClientServerAddress -InterfaceAlias 'Wi-Fi'

# 3. TCP Global Parameters (Auto-Tuning)
$tcpInfo = netsh int tcp show global

# 4. Power Management (this is tricky to get via script but we can check if it's allowed to sleep)
# Many adapters have a setting in the registry or driver level.

# 5. Delivery Optimization
$devOpt = Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config" -ErrorAction SilentlyContinue

# 6. Proxy Settings
$proxy = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"

[PSCustomObject]@{
    WiFiInterface = $wifiInfo
    DNS = $dnsInfo
    TCPGlobal = $tcpInfo
    DeliveryOptimization = $devOpt
    Proxy = $proxy.ProxyEnable
    ProxyServer = $proxy.ProxyServer
} | ConvertTo-Json
