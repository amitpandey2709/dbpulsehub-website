title: Install on Linux
desc: Install DB Pulse Hub on a Linux server with the installer script or plain Docker commands.

You need [Docker Engine](https://docs.docker.com/engine/install/) and an account that can run `docker`.

## Use the installer script

```bash
curl -fsSLO https://dbpulsehub.com/dl/install.sh
less install.sh        # read it before you run it
chmod +x install.sh
./install.sh install
```

The script pulls the image, starts the hub, waits until it is healthy, then prints the address and the setup token.

| Option | Meaning | Default |
|---|---|---|
| `--port N` | Port on the host | 8080 |
| `--tag T` | Image version | 6.7.10 |
| `--name N` | Container name | `dbpulse-hub` |
| `--registry R` | Pull from your own registry | `dbpulsehub` on Docker Hub |
| `--offline FILE` | Load the image from a [bundle](install-offline.html) | |

You can also set `DBPULSE_PORT`, `DBPULSE_TAG`, `DBPULSE_NAME`, `DBPULSE_REGISTRY`, `DBPULSE_IMAGE` and `DBPULSE_VOLUME` in the environment.

## Use Docker directly

```bash
docker run -d --name dbpulse-hub \
  -p 8080:8080 \
  -v dbpulse-data:/data \
  --restart unless-stopped \
  dbpulsehub/dbpulse-hub:6.7.10

docker exec dbpulse-hub cat /data/first-admin-token.txt
```

Add settings with `-e`, for example `-e DBPULSE_DEFAULT_SCHEDULE=15`. They are listed in [Configuration](configuration.html).

## Remove the hub

```bash
./install.sh uninstall
```

This removes the container and keeps the data volume. To delete all history and stored settings as well, run `docker volume rm dbpulse-data`. That cannot be undone.
