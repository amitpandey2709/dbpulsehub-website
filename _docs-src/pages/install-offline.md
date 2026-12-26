title: Offline install
desc: Install AtyaDB Sight on an air-gapped server with a bundle built on a connected machine.

To install on a server without internet access, build a bundle on a connected machine and carry it across. The bundle holds the container image and the installer. Both machines need Docker.

## 1. Build the bundle

On the connected machine, [download the installer](install-linux.html#use-the-installer-script), then run:

```bash
./install.sh bundle
# Windows: .\install.ps1 bundle
```

This writes `atyadb-sight-bundle-6.8.0.tgz`.

## 2. Copy it across

Copy the bundle and the installer script to the offline server.

## 3. Install from the bundle

```bash
./install.sh install --offline atyadb-sight-bundle-6.8.0.tgz
# Windows: .\install.ps1 install -Offline atyadb-sight-bundle-6.8.0.tgz
```

The script loads the image from the file and starts the hub. From there, everything works as it does online, including licence keys, which are checked on the hub itself.

## Upgrade an offline hub

Build a new bundle from the newer version and run the same install command. The container is replaced and the data volume is kept.
