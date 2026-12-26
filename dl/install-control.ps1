<#
.SYNOPSIS
  AtyaDB Control installer for Windows (Docker Desktop).

.DESCRIPTION
  Online install:   .\install-control.ps1 install
  Offline install:  .\install-control.ps1 install -Offline atyadb-control-bundle-0.16.4.tgz
  Make a bundle:    .\install-control.ps1 bundle          (run on an internet-connected machine)

  AtyaDB Control is the automation product (scan -> analyse -> fix with approvals, provisioning,
  backups and failover). It runs as a single Docker container and reaches your databases over the
  network with an executor login. The bundle is the offline equivalent of a package repository.
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0)][ValidateSet('install', 'bundle', 'uninstall', 'help')][string]$Command = 'help',
  [Parameter(Position = 1)][string]$BundleOut,
  [string]$Offline,
  [int]$Port = $(if ($env:VDBA_PORT) { [int]$env:VDBA_PORT } else { 8090 }),
  [string]$Tag = $(if ($env:VDBA_TAG) { $env:VDBA_TAG } else { '0.16.4' }),
  [string]$Image = $(if ($env:VDBA_IMAGE) { $env:VDBA_IMAGE } else { 'atyadb-control' }),
  [string]$Name = $(if ($env:VDBA_NAME) { $env:VDBA_NAME } else { 'atyadb-control' }),
  [string]$Volume = $(if ($env:VDBA_VOLUME) { $env:VDBA_VOLUME } else { 'atyadb-control-data' }),
  [string]$Registry = $(if ($env:VDBA_REGISTRY) { $env:VDBA_REGISTRY } else { 'atyadb' })
)

$ErrorActionPreference = 'Stop'
function Say($m) { Write-Host "==> $m" -ForegroundColor Cyan }
function Die($m) { Write-Host "error: $m" -ForegroundColor Red; exit 1 }
function Ref { if ($Registry) { "$Registry/$Image`:$Tag" } else { "$Image`:$Tag" } }

function Need-Docker {
  if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Die "Docker is not installed. Install Docker Desktop first: https://docs.docker.com/desktop/install/windows-install/"
  }
  docker info *> $null
  if ($LASTEXITCODE -ne 0) { Die "Cannot talk to the Docker daemon. Start Docker Desktop and try again." }
}

function Show-Usage {
  @"
AtyaDB Control installer (Windows)

Usage:
  .\install-control.ps1 install [-Offline FILE] [-Port N] [-Tag T] [-Registry R] [-Name N]
  .\install-control.ps1 bundle  [out.tgz]
  .\install-control.ps1 uninstall

Environment overrides: VDBA_IMAGE, VDBA_TAG, VDBA_PORT, VDBA_NAME, VDBA_VOLUME, VDBA_REGISTRY
"@ | Write-Host
}

function Invoke-Bundle {
  Need-Docker
  $out = if ($BundleOut) { $BundleOut } else { "atyadb-control-bundle-$Tag.tgz" }
  $img = Ref
  docker image inspect $img *> $null
  if ($LASTEXITCODE -ne 0) { Say "Image $img not present locally; pulling it..."; docker pull $img; if ($LASTEXITCODE -ne 0) { Die "pull failed" } }
  $work = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ("vdbabundle-" + [guid]::NewGuid().ToString('N')))
  Say "Saving image $img ..."
  docker save $img -o (Join-Path $work 'image.tar')
  if ($LASTEXITCODE -ne 0) { Die "docker save failed" }
  Set-Content -Path (Join-Path $work 'image.ref') -Value $img -Encoding ascii
  Copy-Item $PSCommandPath (Join-Path $work 'install-control.ps1') -ErrorAction SilentlyContinue
  Say "Writing bundle $out ..."
  tar -C $work -czf $out .
  if ($LASTEXITCODE -ne 0) { Die "tar failed" }
  Remove-Item $work -Recurse -Force
  Say "Done. Copy $out to the air-gapped server and run:  .\install-control.ps1 install -Offline $out"
}

function Invoke-Install {
  Need-Docker
  $img = Ref
  if ($Offline) {
    if (-not (Test-Path $Offline)) { Die "Bundle not found: $Offline" }
    Say "Importing image from $Offline ..."
    $work = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ("vdbaload-" + [guid]::NewGuid().ToString('N')))
    tar -C $work -xzf $Offline
    docker load -i (Join-Path $work 'image.tar')
    if ($LASTEXITCODE -ne 0) { Die "docker load failed" }
    $refFile = Join-Path $work 'image.ref'
    if (Test-Path $refFile) { $img = (Get-Content $refFile -Raw).Trim() }
    Remove-Item $work -Recurse -Force
  }
  else {
    Say "Pulling $img ..."
    docker pull $img
    if ($LASTEXITCODE -ne 0) { Die "pull failed" }
  }

  if ((docker ps -a --format '{{.Names}}') -contains $Name) {
    Say "Removing existing container $Name (the data volume $Volume is kept) ..."
    docker rm -f $Name *> $null
  }

  Say "Starting AtyaDB Control ..."
  docker run -d --name $Name -p "$($Port):8090" `
    -v "$($Volume):/data" --restart unless-stopped $img *> $null
  if ($LASTEXITCODE -ne 0) { Die "docker run failed" }

  Say "Waiting for AtyaDB Control to become healthy ..."
  foreach ($i in 1..30) {
    $h = (docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' $Name 2>$null)
    if ($h -eq 'healthy') { break }
    if ($h -eq 'none') {
      # image has no healthcheck; fall back to a quiet HTTP probe
      docker exec $Name python -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8090/api/health')" 2>$null | Out-Null
      if ($LASTEXITCODE -eq 0) { break }
    }
    Start-Sleep -Seconds 2
  }

  # AtyaDB Control's first administrator is created with a one-time setup code (not a token file).
  $code = ""
  foreach ($j in 1..8) {
    $code = (docker exec $Name python -m app.auth setup-code 2>$null) -replace '^.*:\s*', ''
    if ($code) { break }
    Start-Sleep -Seconds 1
  }
  Write-Host ""
  Say "AtyaDB Control is running."
  Write-Host "   URL:          http://localhost:$Port/   (put it behind a TLS reverse proxy for production)"
  if ($code) {
    Write-Host "   Setup code:   $code"
    Write-Host "   Open the URL and enter this code to create the first administrator."
  }
  else {
    Write-Host "   An administrator may already exist. For a new setup code, run: docker exec $Name python -m app.auth setup-code"
  }
  Write-Host "   Licence:      AtyaDB Control is licensed per server. Add your key under Settings after signing in."
  Write-Host "   Data volume:  $Volume  (back this up - it holds the store and the encryption key)"
}

function Invoke-Uninstall {
  Need-Docker
  docker rm -f $Name *> $null
  if ($LASTEXITCODE -eq 0) { Say "Removed container $Name. The data volume $Volume is kept (remove with: docker volume rm $Volume)." }
  else { Say "No container named $Name." }
}

switch ($Command) {
  'install' { Invoke-Install }
  'bundle' { Invoke-Bundle }
  'uninstall' { Invoke-Uninstall }
  default { Show-Usage }
}
