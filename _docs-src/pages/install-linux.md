title: Install on Linux
desc: Install AtyaDB Sight on a Linux server with the installer script or plain Docker commands.

You need [Docker Engine](https://docs.docker.com/engine/install/) and an account that can run `docker`.

## Use the installer script

```bash
curl -fsSLO https://atyadb.com/dl/install.sh
less install.sh        # read it before you run it
chmod +x install.sh
./install.sh install
```

The script pulls the image, starts the hub, waits until it is healthy, then prints the address and the setup token.

| Option | Meaning | Default |
|---|---|---|
| `--port N` | Port on the host | 8080 |
| `--tag T` | Image version | 6.8.0 |
| `--name N` | Container name | `atyadb-sight` |
| `--registry R` | Pull from your own registry | `atyadb` on Docker Hub |
| `--offline FILE` | Load the image from a [bundle](install-offline.html) | |

You can also set `ATYADB_PORT`, `ATYADB_TAG`, `ATYADB_NAME`, `ATYADB_REGISTRY`, `ATYADB_IMAGE` and `ATYADB_VOLUME` in the environment.

## Use Docker directly

```bash
docker run -d --name atyadb-sight \
  -p 8080:8080 \
  -v atyadb-sight-data:/data \
  --restart unless-stopped \
  atyadb/atyadb-sight:6.8.0

docker exec atyadb-sight cat /data/first-admin-token.txt
```

Add settings with `-e`, for example `-e ATYADB_DEFAULT_SCHEDULE=15`. They are listed in [Configuration](configuration.html).

## Remove the hub

```bash
./install.sh uninstall
```

This removes the container and keeps the data volume. To delete all history and stored settings as well, run `docker volume rm atyadb-sight-data`. That cannot be undone.
