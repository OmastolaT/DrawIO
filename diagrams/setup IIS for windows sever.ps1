<powershell>
# === Configuration ===
$repoUrl = "https://github.com/CeeyIT-Solutions/food3.git"
$webRoot = "C:\inetpub\wwwroot"
$logFile = "C:\setup_log.txt"
$siteName = "MySite"
$customHostname = "foodapp.com.ng"   # Change this to your desired hostname
$customPort = 8080                # Change this to your preferred port

# === Start Logging ===
Start-Transcript -Path $logFile -Append
Write-Host "=== Starting IIS + Git + Auto Detection Setup ==="

# === Install IIS ===
Write-Host "Installing IIS..."
Install-WindowsFeature -Name Web-Server -IncludeManagementTools

# === Install Git ===
Write-Host "Installing Git..."
$gitInstaller = "C:\git-installer.exe"
Invoke-WebRequest -Uri "https://github.com/git-for-windows/git/releases/latest/download/Git-2.47.0-64-bit.exe" -OutFile $gitInstaller
Start-Process -FilePath $gitInstaller -ArgumentList '/VERYSILENT' -Wait
Remove-Item $gitInstaller

# === Start IIS ===
Write-Host "Starting IIS service..."
Start-Service W3SVC
Set-Service W3SVC -StartupType Automatic

# === Clear old web files ===
Write-Host "Cleaning web root..."
Remove-Item -Path "$webRoot\*" -Recurse -Force -ErrorAction SilentlyContinue

# === Clone Repo ===
Write-Host "Cloning repository..."
git clone $repoUrl $webRoot

# === Detect App Type ===
Write-Host "Detecting application type..."
$containsAspNet = Test-Path "$webRoot\*.aspx" -or (Test-Path "$webRoot\web.config")

if ($containsAspNet) {
    Write-Host "ASP.NET application detected."
    # Enable ASP.NET features
    Install-WindowsFeature Web-Asp-Net45, Web-Net-Ext45, Web-ISAPI-Ext, Web-ISAPI-Filter
} else {
    Write-Host "Static HTML or JS application detected."
    # No extra IIS modules needed
}

# === Configure IIS Site ===
Import-Module WebAdministration

# Remove Default Web Site if exists
if (Test-Path "IIS:\Sites\Default Web Site") {
    Write-Host "Removing default IIS site..."
    Remove-Website -Name "Default Web Site"
}

# Create new site
Write-Host "Creating new IIS site '$siteName'..."
New-Website -Name $siteName -Port $customPort -PhysicalPath $webRoot -HostHeader $customHostname

# === Firewall Port Rule ===
Write-Host "Allowing port $customPort through firewall..."
New-NetFirewallRule -DisplayName "Allow Custom IIS Port $customPort" -Direction Inbound -Protocol TCP -LocalPort $customPort -Action Allow

# === Final Verification ===
Write-Host "Setup complete!"
Write-Host "Website available on: http://$customHostname`:$customPort"
Stop-Transcript
</powershell>
