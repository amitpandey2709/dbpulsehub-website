title: Install and upgrade
desc: Install AtyaDB Control with Docker on Linux or Windows, sign in with a setup code, put it behind HTTPS, and upgrade between versions.

AtyaDB Control runs as a single Docker container on **port 8090**, holding its own data in a volume. Nothing is installed on your database servers. The current version is **0.16.4**.

## Linux

```bash
docker run -d --name atyadb-control \
  -p 8090:8090 \
  -v atyadb-control-data:/data \
  --restart unless-stopped \
  atyadb/atyadb-control:0.16.4
```

Or use the installer script, which pulls the image, starts the container, waits until it is healthy and prints the setup code:

```bash
curl -fsSL https://atyadb.com/dl/install-control.sh -o install-control.sh
less install-control.sh        # read it before you run it
sh install-control.sh install
```

## Windows

Install [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/) with the WSL 2 backend, then run the PowerShell installer:

```powershell
Invoke-WebRequest https://atyadb.com/dl/install-control.ps1 -OutFile install-control.ps1
notepad install-control.ps1        # read it before you run it
powershell -ExecutionPolicy Bypass -File .\install-control.ps1 install
```

It pulls `atyadb/atyadb-control:0.16.4`, starts the container and prints the address and the one-time setup code. Options mirror the Sight installer (`-Port`, `-Tag`, `-Name`, `-Registry`, `-Offline`); the defaults are port 8090, name `atyadb-control`, volume `atyadb-control-data`. The [downloads page](/downloads-control.html) has the installers and release files.

## First sign-in

The app needs a one-time **setup code** before anyone can claim it:

```bash
docker exec atyadb-control python -m app.auth setup-code
```

Open `http://localhost:8090`, paste the code, and create your administrator. See [Users, roles and approvals](control-admin.html).

## Put it behind HTTPS

If people reach AtyaDB Control over a network, run it behind a reverse proxy with HTTPS and a real certificate. The [production deployment guide](/docs/deployment.html) covers the proxy, certificates and hardening; the same pattern applies here, on port 8090.

## Upgrade

Pin a version number in production — the `latest` tag moves with each release. To upgrade, back up the data volume, pull the new image and recreate the container:

```bash
docker pull atyadb/atyadb-control:0.16.4
docker rm -f atyadb-control
docker run -d --name atyadb-control -p 8090:8090 -v atyadb-control-data:/data --restart unless-stopped atyadb/atyadb-control:0.16.4
```

Your data is in the `atyadb-control-data` volume, so it survives recreating the container. See the [release notes](control-releases.html) for what changes between versions.
