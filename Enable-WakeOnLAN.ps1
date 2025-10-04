<#
.SYNOPSIS
    Configures Wake-on-LAN settings for active Ethernet adapters on Windows 11.

.DESCRIPTION
    This script enables Wake-on-LAN (WoL) features for all active Ethernet adapters.
    It sets adapter properties like 'Wake on Magic Packet', enables wake capability via powercfg,
    and enforces 'Only allow magic packet to wake' using WMI.

.NOTES
    Run this script with elevated privileges (PowerShell as Administrator).
    Designed for Windows 11 systems with Ethernet adapters.

.EXAMPLE
    .\Enable-WakeOnLAN.ps1
#>

Write-Host "`n=== Wake-on-LAN Configuration Started: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ===`n"

# Get all active Net adapters
$activeAdapters = Get-NetAdapter | Where-Object {
    $_.Status -eq 'Up' -and $_.Name -match 'Ethernet' # Adjust based on requirement, Wi-Fi or Ethernet
}


# Display active adapters
Write-Host "Active Ethernet Adapters:`n"
$activeAdapters | Format-Table Name, InterfaceDescription, Status

foreach ($adapter in $activeAdapters) {
    Write-Host "`nConfiguring Wake-on-LAN for adapter: $($adapter.Name)"
    Write-Host "---------------------------------------------"

    # Get advanced properties
    $properties = Get-NetAdapterAdvancedProperty -Name $adapter.Name

    # Enable 'Wake on Magic Packet'
    $magicPacket = $properties | Where-Object { $_.DisplayName -eq 'Wake on Magic Packet' }
    if ($magicPacket) {
        Set-NetAdapterAdvancedProperty -Name $adapter.Name -DisplayName 'Wake on Magic Packet' -DisplayValue 'Enabled'
        Write-Host "✓ Wake on Magic Packet enabled"
    } else {
        Write-Host "✗ 'Wake on Magic Packet' setting not found"
    }

    # (Optional) Enable 'Wake on pattern match'
    $patternMatch = $properties | Where-Object { $_.DisplayName -eq 'Wake on pattern match' }
    if ($patternMatch) {
        Set-NetAdapterAdvancedProperty -Name $adapter.Name -DisplayName 'Wake on pattern match' -DisplayValue 'Enabled'
        Write-Host "✓ Wake on pattern match enabled"
    } else {
        Write-Host "✗ 'Wake on pattern match' setting not found"
    }

    # Enable wake via powercfg
    $device = Get-PnpDevice | Where-Object { $_.FriendlyName -like "*$($adapter.InterfaceDescription)*" }
    if ($device) {
        try {
            powercfg -deviceenablewake "$($device.FriendlyName)"
            Write-Host "✓ Device wake enabled via powercfg"
        } catch {
            Write-Host "⚠ Failed to enable device wake — try running PowerShell as Administrator"
        }
    } else {
        Write-Host "✗ Matching PnP device not found for: $($adapter.InterfaceDescription)"
    }

    # Enforce 'Only allow magic packet to wake' via WMI
    if ($device) {
        $escapedID = [regex]::escape($device.InstanceId)

        # Enable MSPower_DeviceWakeEnable
        $wakeEnable = Get-WmiObject -Namespace root\wmi -Class MSPower_DeviceWakeEnable | Where-Object {
            $_.InstanceName -match $escapedID
        }
        if ($wakeEnable) {
            if ($wakeEnable.Enable -ne $true) {
                $wakeEnable.Enable = $true
                $wakeEnable.psbase.Put()
                Write-Host "✓ MSPower_DeviceWakeEnable set to true"
            } else {
                Write-Host "✓ MSPower_DeviceWakeEnable already enabled"
            }
        } else {
            Write-Host "✗ MSPower_DeviceWakeEnable not found for adapter"
        }

        # Enable MSNdis_DeviceWakeOnMagicPacketOnly
        $magicPacketOnly = Get-WmiObject -Namespace root\wmi -Class MSNdis_DeviceWakeOnMagicPacketOnly | Where-Object {
            $_.InstanceName -match $escapedID
        }
        if ($magicPacketOnly) {
            if ($magicPacketOnly.EnableWakeOnMagicPacketOnly -ne $true) {
                $magicPacketOnly.EnableWakeOnMagicPacketOnly = $true
                $magicPacketOnly.psbase.Put()
                Write-Host "✓ 'Only allow magic packet to wake' enabled"
            } else {
                Write-Host "✓ 'Only allow magic packet to wake' already enabled"
            }
        } else {
            Write-Host "✗ MSNdis_DeviceWakeOnMagicPacketOnly not found for adapter"
        }
    }
}

Write-Host "`n=== Wake-on-LAN Configuration Completed ===`n"

