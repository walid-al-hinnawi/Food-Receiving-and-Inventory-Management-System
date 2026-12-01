param(
    [Parameter(Mandatory = $true)]
    [string]$DeviceId
)

$ErrorActionPreference = 'Stop'

$upAdapters = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
    Where-Object {
        $_.OperationalStatus -eq [System.Net.NetworkInformation.OperationalStatus]::Up -and
        $_.NetworkInterfaceType -ne [System.Net.NetworkInformation.NetworkInterfaceType]::Loopback
    }

$candidates = foreach ($adapter in $upAdapters) {
    $properties = $adapter.GetIPProperties()
    $hasIpv4Gateway = @($properties.GatewayAddresses | Where-Object {
        $_.Address.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork -and
        $_.Address.ToString() -ne '0.0.0.0'
    }).Count -gt 0

    if ($hasIpv4Gateway) {
        foreach ($address in $properties.UnicastAddresses) {
            $ip = $address.Address
            if ($ip.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork -and
                -not $ip.IsIPv6LinkLocal -and
                -not $ip.ToString().StartsWith('127.') -and
                -not $ip.ToString().StartsWith('169.254.')) {
                [PSCustomObject]@{
                    Address = $ip.ToString()
                    InterfaceType = $adapter.NetworkInterfaceType
                }
            }
        }
    }
}

$computerAddress = $candidates |
    Sort-Object @{ Expression = {
        if ($_.InterfaceType -eq [System.Net.NetworkInformation.NetworkInterfaceType]::Wireless80211) {
            0
        } else {
            1
        }
    } } |
    Select-Object -First 1

if ($null -eq $computerAddress) {
    throw 'No active Wi-Fi/Ethernet IPv4 address with a gateway was found.'
}

$apiBaseUrl = "http://$($computerAddress.Address):8080/api/v1/"
$healthUrl = "http://$($computerAddress.Address):8080/actuator/health"

try {
    $health = Invoke-RestMethod -Uri $healthUrl -TimeoutSec 5
} catch {
    throw "Backend health check failed at $healthUrl. Start Spring Boot and verify port 8080 is reachable. $($_.Exception.Message)"
}

if ($health.status -ne 'UP') {
    throw "Backend health check at $healthUrl returned status '$($health.status)'."
}

$adbCommand = Get-Command adb -ErrorAction SilentlyContinue
$adbPath = if ($null -ne $adbCommand) {
    $adbCommand.Source
} else {
    $sdkRoots = @(
        $env:ANDROID_SDK_ROOT
        $env:ANDROID_HOME
        (Join-Path $env:LOCALAPPDATA 'Android\Sdk')
    ) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }

    $sdkRoots |
        ForEach-Object { Join-Path $_ 'platform-tools\adb.exe' } |
        Where-Object { Test-Path $_ } |
        Select-Object -First 1
}

if ([string]::IsNullOrWhiteSpace($adbPath)) {
    throw 'Android Debug Bridge was not found. Check the Android SDK installation.'
}

$deviceState = & $adbPath -s $DeviceId get-state 2>&1
if ($LASTEXITCODE -ne 0) {
    throw "Android device '$DeviceId' is not available through adb: $($deviceState -join ' ')"
}

$deviceConnection = & $adbPath -s $DeviceId shell toybox nc -z -w 5 $computerAddress.Address 8080 2>&1
if ($LASTEXITCODE -ne 0) {
    throw "Android device '$DeviceId' cannot reach $($computerAddress.Address):8080. Check the Private-profile TCP 8080 firewall rule and any third-party firewall. Device test: $($deviceConnection -join ' ')"
}

Write-Host "Using backend API: $apiBaseUrl"
Write-Host "Android device can reach the backend host on TCP 8080."
Push-Location $PSScriptRoot
try {
    & flutter run -d $DeviceId "--dart-define=API_BASE_URL=$apiBaseUrl"
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
} finally {
    Pop-Location
}
