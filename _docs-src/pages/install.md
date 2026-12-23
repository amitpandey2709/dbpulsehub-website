title: Installation overview
desc: Choose how to install DB Pulse Hub: Linux, Windows, Kubernetes, offline or the production stack. Includes sizing and requirements.

Every method runs the same container image, `dbpulsehub/dbpulse-hub`, and keeps its data in one volume.

## Choose a method

| You want to | Use |
|---|---|
| Try it quickly | [Quickstart](getting-started.html) |
| Install on a Linux server | [Linux](install-linux.html) |
| Install on Windows | [Windows](install-windows.html) |
| Run it for a company, behind HTTPS | [Production deployment](deployment.html) |
| Run it in a cluster | [Kubernetes](install-kubernetes.html) |
| Install without internet access | [Offline install](install-offline.html) |

## Requirements

| | |
|---|---|
| Server | 2 vCPU and 4 GB of RAM handle dozens of instances. |
| Disk | A few GB. History grows with the number of instances and your [retention settings](configuration.html#performance-monitoring). |
| Processor | x86-64. The published image is built for `linux/amd64`. |
| Software | Docker Engine on Linux, Docker Desktop on Windows, or a Kubernetes cluster. |
| Network | The hub must reach each database's port. Databases do not need to reach the hub. |

One hub is enough for most companies. Run a single copy: the hub keeps its data in SQLite, so two copies cannot share a volume.

## After installing

1. [Create the first admin](admin.html#create-the-first-admin) with the setup token.
2. [Create a read-only login](databases.html) on each database and add it to the hub.
3. [Register your licence key](licensing.html) if you need more than two instances.
4. [Set up notifications](alerts.html).
