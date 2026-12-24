title: Install on Windows
desc: Install AtyaDB Sight on Windows with Docker Desktop and the PowerShell installer.

You need [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/), running with Linux containers, which is its default.

## Use the installer script

```powershell
Invoke-WebRequest https://dbpulsehub.com/dl/install.ps1 -OutFile install.ps1
notepad install.ps1        # read it before you run it
powershell -ExecutionPolicy Bypass -File .\install.ps1 install
```

The script pulls the image, starts the hub, waits until it is healthy, then prints the address and the setup token.

| Option | Meaning | Default |
|---|---|---|
| `-Port N` | Port on the host | 8080 |
| `-Tag T` | Image version | 6.7.10 |
| `-Name N` | Container name | `dbpulse-hub` |
| `-Registry R` | Pull from your own registry | `dbpulsehub` on Docker Hub |
| `-Offline FILE` | Load the image from a [bundle](install-offline.html) | |

If port 8080 is taken, choose another: `.\install.ps1 install -Port 9000`.

## Use Docker directly

```powershell
docker run -d --name dbpulse-hub -p 8080:8080 -v dbpulse-data:/data --restart unless-stopped dbpulsehub/dbpulse-hub:6.7.10
docker exec dbpulse-hub cat /data/first-admin-token.txt
```

## Good to know

- To monitor a database on the same Windows machine, enter `host.docker.internal` as its host.
- Docker Desktop normally starts when you sign in to Windows. For a hub that must always run, use a Linux server.

## Remove the hub

```powershell
.\install.ps1 uninstall
```

The data volume is kept. `docker volume rm dbpulse-data` deletes it for good.
