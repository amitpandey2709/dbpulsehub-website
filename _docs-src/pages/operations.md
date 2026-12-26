title: Operate and upgrade
desc: Start, stop, upgrade, back up, restore and self-monitor AtyaDB Sight.

The commands below assume a container called `atyadb-sight`, as created by the Quickstart and the installer. For the [production stack](deployment.html), use the Compose versions.

## Start, stop and view logs

| Task | Docker | Compose |
|---|---|---|
| Stop | `docker stop atyadb-sight` | `docker compose -f docker-compose.prod.yml stop` |
| Start | `docker start atyadb-sight` | `docker compose -f docker-compose.prod.yml start` |
| Restart | `docker restart atyadb-sight` | `docker compose -f docker-compose.prod.yml restart` |
| Logs | `docker logs -f atyadb-sight` | `docker compose -f docker-compose.prod.yml logs -f atyadb-sight` |

To check health from a script, call `GET /api/health`. It returns the version and the time each background loop last ran.

## Upgrade

[Back up the data volume](#back-up-the-hub) first. The store is migrated when the new version starts, so going back to the old version means restoring that backup.

**Compose:** change the version in the `image:` line, then run:

```bash
docker compose -f docker-compose.prod.yml pull
docker compose -f docker-compose.prod.yml up -d
```

**Installer script:** download the latest script and run `install` again, or pass the version with `--tag`. The container is replaced and the volume is kept.

**Kubernetes:** run `helm upgrade` with the new `image.tag`.

Afterwards, reload open browser tabs and check the version under **Help → Self monitoring**.

## Back up the hub

The data volume holds the store and, unless you set `ATYADB_SECRET_KEY`, the only copy of the encryption key. Stop the hub so the files are consistent:

```bash
docker stop atyadb-sight
docker run --rm -v atyadb-sight-data:/data:ro -v "$PWD":/backup alpine \
  tar czf /backup/atyadb-sight-data.tgz -C /data .
docker start atyadb-sight
```

Protect the archive as you would the hub itself. It can contain everything needed to decrypt the stored database passwords.

!!! note "Volume names under Compose"
    Compose puts the project name in front of the volume, for example `atyadb-sight_atyadb-sight-data`. Run `docker volume ls` to see yours.

## Restore the hub

Restore into an empty volume, then start a hub that uses it:

```bash
docker volume create atyadb-sight-restored
docker run --rm -v atyadb-sight-restored:/data -v "$PWD":/backup alpine \
  tar xzf /backup/atyadb-sight-data.tgz -C /data
```

If you set `ATYADB_SECRET_KEY`, the restored hub must use the same value.

## Renew the HTTPS certificate

Replace the two files in `deploy/nginx/certs/`, then run `docker compose -f docker-compose.prod.yml restart nginx`.

## Watch the hub itself

**Help → Self monitoring** shows the hub's memory, CPU, store size and largest tables, and whether each background loop is running. *Late* means a loop has not run for longer than expected.

![Self monitoring: background work and store size](img/self.webp)
