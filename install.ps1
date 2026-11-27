$ErrorActionPreference = "Stop"

$Repo = if ($env:TRACE_GITHUB_REPO) { $env:TRACE_GITHUB_REPO } else { "createdbydaviesjoseph-Workspace/tracehub-cli" }
$Artifact = "tracehub-windows-x86_64.exe"
$BaseUrl = "https://github.com/$Repo/releases/latest/download"
$InstallDir = if ($env:TRACE_INSTALL_DIR) { $env:TRACE_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "Programs\TraceHub" }

Write-Host "Installing TraceHub CLI and MCP server for Windows..."
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$BinaryPath = Join-Path $InstallDir "tracehub.exe"
$HashPath = Join-Path $env:TEMP "$Artifact.sha256"

Invoke-WebRequest -Uri "$BaseUrl/$Artifact" -OutFile $BinaryPath
Invoke-WebRequest -Uri "$BaseUrl/$Artifact.sha256" -OutFile $HashPath

$ExpectedHash = (Get-Content $HashPath).Split(" ")[0].Trim().ToLower()
$ActualHash = (Get-FileHash -Path $BinaryPath -Algorithm SHA256).Hash.ToLower()
if ($ExpectedHash -ne $ActualHash) {
  Remove-Item $BinaryPath -Force
  throw "SHA-256 checksum mismatch."
}

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$InstallDir*") {
  [Environment]::SetEnvironmentVariable("Path", "$UserPath;$InstallDir", "User")
  Write-Host "Added $InstallDir to your user PATH. Open a new terminal to use tracehub."
}

Write-Host "TraceHub installed at $BinaryPath"
& $BinaryPath --version
