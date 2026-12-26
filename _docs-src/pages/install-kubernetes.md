title: Install on Kubernetes
desc: Install AtyaDB Sight on Kubernetes with its Helm chart, including ingress, TLS and secrets.

The Helm chart ships inside the image. Copy it out first:

```bash
docker create --name atyadb-sight-chart atyadb/atyadb-sight:6.8.0
docker cp atyadb-sight-chart:/opt/atyadb-sight/deploy/helm/atyadb-sight ./atyadb-sight
docker rm atyadb-sight-chart
```

## Install

```bash
helm install atyadb-sight ./atyadb-sight \
  --namespace atyadb-sight --create-namespace \
  --set image.repository=atyadb/atyadb-sight \
  --set image.tag=6.8.0
```

Set both image values, because the chart's defaults expect an image in your own registry. When the install finishes, Helm prints the commands for reading the setup token and opening the hub.

## Publish it with an ingress

```bash
helm upgrade --install atyadb-sight ./atyadb-sight \
  --namespace atyadb-sight \
  --set image.repository=atyadb/atyadb-sight \
  --set image.tag=6.8.0 \
  --set ingress.enabled=true \
  --set ingress.className=nginx \
  --set ingress.host=sight.company.com \
  --set ingress.tls.enabled=true \
  --set ingress.tls.secretName=atyadb-sight-tls
```

`atyadb-sight-tls` is a `kubernetes.io/tls` secret that you create, or that cert-manager creates for you.

## Chart values

| Value | Default | Notes |
|---|---|---|
| `image.repository`, `image.tag` | `atyadb/atyadb-sight`, `6.8.0` | The published image. Change the repository for a private registry. |
| `imagePullSecret` | empty | Name of a pull secret for a private registry. |
| `replicaCount` | `1` | Keep it at 1. The hub uses a single SQLite store. |
| `env` | sign-in on | Any setting from [Configuration](configuration.html). |
| `envFromSecret` | empty | Existing secret holding `ATYADB_SECRET_KEY` and `ATYADB_API_TOKEN`. |
| `persistence.size` | `5Gi` | Volume for `/data`. |
| `persistence.storageClass` | cluster default | |
| `service.type`, `service.port` | `ClusterIP`, `80` | |
| `ingress.*` | disabled | Class, host, annotations and TLS. |
| `resources` | 250m CPU and 512Mi requested; 1 CPU and 1Gi limit | Raise these for larger estates. |

## Keep secrets out of values files

```bash
kubectl -n atyadb-sight create secret generic atyadb-sight-env \
  --from-literal=ATYADB_SECRET_KEY='<your key>'
```

Then add `--set envFromSecret=atyadb-sight-env`. [Generate a key](configuration.html#generate-an-encryption-key) first.

## Clusters without internet access

Push the image to your internal registry, then point `image.repository` at it.

!!! warning "Back up the volume"
    The persistent volume claim holds the store and, unless you set `ATYADB_SECRET_KEY`, the only copy of the encryption key.
