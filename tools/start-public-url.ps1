param(
  [int]$Port = 8080,
  [string]$TunnelToken = "",
  [switch]$NamedTunnel
)

$ErrorActionPreference = "Stop"

$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$PublicRoot = Join-Path $Root "public_site"
$App = Join-Path $Root "auto_ergonomics_assessment.html"
$PublicApp = Join-Path $PublicRoot "auto_ergonomics_assessment.html"
$PublicIndex = Join-Path $PublicRoot "index.html"
$Node = "C:\Program Files\nodejs\node.exe"
$ServerScript = Join-Path $PSScriptRoot "static-server.js"
$Cloudflared = Join-Path $PSScriptRoot "cloudflared.exe"
$ServerOut = Join-Path $Root "server.active.out.log"
$ServerErr = Join-Path $Root "server.active.err.log"
$TunnelLog = Join-Path $Root "cloudflared.active.err.log"

function Start-HiddenProcess {
  param(
    [Parameter(Mandatory = $true)][string]$FilePath,
    [Parameter(Mandatory = $true)][string]$Arguments,
    [Parameter(Mandatory = $true)][string]$WorkingDirectory
  )

  $psi = [System.Diagnostics.ProcessStartInfo]::new()
  $psi.FileName = $FilePath
  $psi.Arguments = $Arguments
  $psi.WorkingDirectory = $WorkingDirectory
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  return [System.Diagnostics.Process]::Start($psi)
}

if (-not (Test-Path -LiteralPath $Node -PathType Leaf)) {
  throw "Node executable not found: $Node"
}
if (-not (Test-Path -LiteralPath $Cloudflared -PathType Leaf)) {
  throw "cloudflared executable not found: $Cloudflared"
}
if (-not (Test-Path -LiteralPath $PublicRoot -PathType Container)) {
  New-Item -ItemType Directory -Path $PublicRoot | Out-Null
}

Copy-Item -LiteralPath $App -Destination $PublicApp -Force
Copy-Item -LiteralPath $App -Destination $PublicIndex -Force

foreach ($file in @($ServerOut, $ServerErr, $TunnelLog)) {
  if (Test-Path -LiteralPath $file) { Clear-Content -LiteralPath $file }
}

$existing = Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue
if (-not $existing) {
  $serverArgs = "`"$ServerScript`" `"$PublicRoot`" $Port"
  Start-HiddenProcess -FilePath $Node -Arguments $serverArgs -WorkingDirectory $Root | Out-Null
  Start-Sleep -Seconds 1
}

$localUrl = "http://127.0.0.1:$Port/"
$response = Invoke-WebRequest -Uri $localUrl -UseBasicParsing -TimeoutSec 10
if ($response.StatusCode -ne 200) {
  throw "Local server did not return HTTP 200 at $localUrl"
}

if ($NamedTunnel) {
  if (-not $TunnelToken) {
    $TunnelToken = $env:CLOUDFLARED_TOKEN
  }
  if (-not $TunnelToken) {
    throw "Named tunnel mode requires -TunnelToken or CLOUDFLARED_TOKEN."
  }
  $namedArgs = "tunnel --no-autoupdate --logfile `"$TunnelLog`" --loglevel info run --token $TunnelToken"
  Start-HiddenProcess -FilePath $Cloudflared -Arguments $namedArgs -WorkingDirectory $Root | Out-Null
  Write-Host "Named tunnel started. Use the hostname configured in Cloudflare Zero Trust." -ForegroundColor Green
  Write-Host "Local origin: $localUrl"
  exit 0
}

$quickArgs = "tunnel --url $localUrl --no-autoupdate --logfile `"$TunnelLog`" --loglevel info"
Start-HiddenProcess -FilePath $Cloudflared -Arguments $quickArgs -WorkingDirectory $Root | Out-Null

$deadline = (Get-Date).AddSeconds(25)
$publicUrl = $null
while ((Get-Date) -lt $deadline -and -not $publicUrl) {
  Start-Sleep -Milliseconds 500
  if (Test-Path -LiteralPath $TunnelLog) {
    $match = Select-String -Path $TunnelLog -Pattern "https://[-a-z0-9]+\.trycloudflare\.com" | Select-Object -First 1
    if ($match) {
      $publicUrl = [regex]::Match($match.Line, "https://[-a-z0-9]+\.trycloudflare\.com").Value
    }
  }
}

if (-not $publicUrl) {
  throw "Cloudflare quick tunnel started, but no public URL was found in $TunnelLog"
}

Write-Host "Public URL: $publicUrl" -ForegroundColor Green
Write-Host "Local origin: $localUrl"
