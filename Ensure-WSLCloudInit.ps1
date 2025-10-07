# WSL2 Ubuntu Cloud-Init Generator
# This script generates a cloud-init configuration file for WSL2 Ubuntu provisioning

# Get Windows user details
$windowsUsername = $env:USERNAME
$windowsFullName = (Get-WmiObject -Class Win32_UserAccount -Filter "Name='$windowsUsername'").FullName
if ([string]::IsNullOrWhiteSpace($windowsFullName)) {
    $windowsFullName = $windowsUsername
}

# Path to Windows .gitconfig
$gitConfigPath = "$env:USERPROFILE\.gitconfig"

# Path to setup scripts
$setupWslPath = "C:\chdev\wslsetup\setup-wsl.sh"
$setupMdatpPath = "C:\chdev\wslsetup\setup-mdatp.sh"

# Output path for cloud-init file
$cloudInitPath = "$env:USERPROFILE\.cloud-init\Ubuntu-24.04.user-data"

# Generate cloud-init YAML
$cloudInitYaml = @"
#cloud-config

# User configuration
users:
  - name: $windowsUsername
    gecos: $windowsFullName
    sudo: ['ALL=(ALL) NOPASSWD:ALL']
    groups: sudo
    shell: /bin/bash

# Run commands after setup
runcmd:
  - chown -R ${windowsUsername}:${windowsUsername} /home/$windowsUsername
  - cp /mnt/c/Users/$windowsUsername/.gitconfig /home/$windowsUsername
  - chmod 0644 /home/$windowsUsername/.gitconfig
  - cp /mnt/c/CHDEV/wslsetup/setup-wsl.sh /tmp
  - cp /mnt/c/CHDEV/wslsetup/setup-mdatp.sh /tmp
  - chmod +x /tmp/setup-wsl.sh
  - chmod +x /tmp/setup-mdatp.sh
  - sudo /tmp/setup-wsl.sh
  - sudo /tmp/setup-mdatp.sh
  - rm /tmp/setup-wsl.sh /tmp/setup-mdatp.sh

# Set timezone (adjust as needed)
timezone: UTC

# Package updates
package_update: true
package_upgrade: true
"@

# Ensure output directory exists
$outputDir = Split-Path $cloudInitPath -Parent
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

# Write cloud-init file
$Utf8NoBomEncoding = New-Object System.Text.UTF8Encoding $False
[System.IO.File]::WriteAllLines($cloudInitPath, $cloudInitYaml, $Utf8NoBomEncoding)


Write-Host "Cloud-init file generated successfully at: $cloudInitPath" -ForegroundColor Green
Write-Host ""
Write-Host "Configuration details:" -ForegroundColor Cyan
Write-Host "  Username: $windowsUsername"
Write-Host "  Full Name: $windowsFullName"
Write-Host "  GitConfig: $(if (Test-Path $gitConfigPath) { 'Found' } else { 'Not Found' })"
Write-Host "  setup-wsl.sh: $(if (Test-Path $setupWslPath) { 'Found' } else { 'Not Found' })"
Write-Host "  setup-mdatp.sh: $(if (Test-Path $setupMdatpPath) { 'Found' } else { 'Not Found' })"
Write-Host ""
Write-Host "To use this with WSL2, you can import Ubuntu with:"
Write-Host "  wsl --install Ubuntu-24.04" -ForegroundColor Yellow
Write-Host ""
Write-Host "Note: Cloud-init support in WSL2 may require Ubuntu 22.04+ with cloud-init installed." -ForegroundColor Gray
