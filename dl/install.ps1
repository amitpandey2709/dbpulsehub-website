<#
.SYNOPSIS
  AtyaDB Sight installer for Windows (Docker Desktop).

.DESCRIPTION
  Online install:   .\install.ps1 install
  Offline install:  .\install.ps1 install -Offline dbpulse-bundle-6.7.10.tgz
  Make a bundle:    .\install.ps1 bundle          (run on an internet-connected machine)

  The bundle is the offline equivalent of a package repository: a tarball holding the hub's Docker
  image (docker save) plus the run files, which you copy to an air-gapped server and import with
  'install -Offline'. No internet is needed on the target.
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0)][ValidateSet('install', 'bundle', 'uninstall', 'help')][string]$Command = 'help',
  [Parameter(Position = 1)][string]$BundleOut,
  [string]$Offline,
  [int]$Port = $(if ($env:DBPULSE_PORT) { [int]$env:DBPULSE_PORT } else { 8080 }),
  [string]$Tag = $(if ($env:DBPULSE_TAG) { $env:DBPULSE_TAG } else { '6.7.10' }),
  [string]$Image = $(if ($env:DBPULSE_IMAGE) { $env:DBPULSE_IMAGE } else { 'dbpulse-hub' }),
  [string]$Name = $(if ($env:DBPULSE_NAME) { $env:DBPULSE_NAME } else { 'dbpulse-hub' }),
  [string]$Volume = $(if ($env:DBPULSE_VOLUME) { $env:DBPULSE_VOLUME } else { 'dbpulse-data' }),
  [string]$Registry = $(if ($env:DBPULSE_REGISTRY) { $env:DBPULSE_REGISTRY } else { 'dbpulsehub' })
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
AtyaDB Sight installer (Windows)

Usage:
  .\install.ps1 install [-Offline FILE] [-Port N] [-Tag T] [-Registry R] [-Name N]
  .\install.ps1 bundle  [out.tgz]
  .\install.ps1 uninstall

Environment overrides: DBPULSE_IMAGE, DBPULSE_TAG, DBPULSE_PORT, DBPULSE_NAME, DBPULSE_VOLUME, DBPULSE_REGISTRY
"@ | Write-Host
}

function Invoke-Bundle {
  Need-Docker
  $out = if ($BundleOut) { $BundleOut } else { "dbpulse-bundle-$Tag.tgz" }
  $img = Ref
  docker image inspect $img *> $null
  if ($LASTEXITCODE -ne 0) { Say "Image $img not present locally; pulling it..."; docker pull $img; if ($LASTEXITCODE -ne 0) { Die "pull failed" } }
  $work = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ("dbpbundle-" + [guid]::NewGuid().ToString('N')))
  Say "Saving image $img ..."
  docker save $img -o (Join-Path $work 'image.tar')
  if ($LASTEXITCODE -ne 0) { Die "docker save failed" }
  Set-Content -Path (Join-Path $work 'image.ref') -Value $img -Encoding ascii
  Copy-Item $PSCommandPath (Join-Path $work 'install.ps1') -ErrorAction SilentlyContinue
  if (Test-Path 'docker-compose.prod.yml') { Copy-Item 'docker-compose.prod.yml' $work }
  if (Test-Path 'deploy') { Copy-Item 'deploy' $work -Recurse }
  Say "Writing bundle $out ..."
  tar -C $work -czf $out .
  if ($LASTEXITCODE -ne 0) { Die "tar failed" }
  Remove-Item $work -Recurse -Force
  Say "Done. Copy $out to the air-gapped server and run:  .\install.ps1 install -Offline $out"
}

function Invoke-Install {
  Need-Docker
  $img = Ref
  if ($Offline) {
    if (-not (Test-Path $Offline)) { Die "Bundle not found: $Offline" }
    Say "Importing image from $Offline ..."
    $work = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ("dbpload-" + [guid]::NewGuid().ToString('N')))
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

  Say "Starting the hub ..."
  docker run -d --name $Name -p "$($Port):8080" `
    -e DBPULSE_AUTH=1 -e DBPULSE_COOKIE_SECURE=auto `
    -v "$($Volume):/data" --restart unless-stopped $img *> $null
  if ($LASTEXITCODE -ne 0) { Die "docker run failed" }

  Say "Waiting for the hub to become healthy ..."
  foreach ($i in 1..30) {
    docker exec $Name python -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8080/api/health')" *> $null
    if ($LASTEXITCODE -eq 0) { break }
    Start-Sleep -Seconds 2
  }

  # The setup token is written during startup; read it with a short retry to avoid a race.
  $token = ""
  foreach ($j in 1..8) {
    $token = (docker exec $Name cat /data/first-admin-token.txt 2>$null)
    if ($token) { break }
    Start-Sleep -Seconds 1
  }
  Write-Host ""
  Say "AtyaDB Sight is running."
  Write-Host "   URL:          http://localhost:$Port/   (put it behind a TLS reverse proxy for production - see docs/DEPLOYMENT.md)"
  if ($token) {
    Write-Host "   Setup token:  $token"
    Write-Host "   Open the URL and paste this token to create the first admin."
  }
  else {
    Write-Host "   First admin may already exist. If not, run: docker exec $Name cat /data/first-admin-token.txt"
  }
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
