title: Production deployment
desc: Deploy AtyaDB Sight for a company with Docker Compose, an Nginx HTTPS proxy and a hardening checklist.

This guide runs the hub behind an Nginx reverse proxy that handles HTTPS. Only Nginx is reachable from the network.

## Before you start

- A Linux server with Docker and Docker Compose. See [Requirements](install.html#requirements).
- A DNS name such as `sight.company.com` that points to the server.
- A TLS certificate and private key for that name.

## 1. Create the files

```bash
sudo mkdir -p /opt/atyadb-sight/deploy/nginx/certs
cd /opt/atyadb-sight
```

Save this as `/opt/atyadb-sight/docker-compose.prod.yml`:

{{script:docker-compose.prod.yml:yaml}}

Save this as `/opt/atyadb-sight/deploy/nginx/atyadb-sight.conf`, and replace `server_name _;` with your host name:

{{script:atyadb-sight.conf:nginx}}

## 2. Add the certificate

Put the certificate chain and key here:

```text
/opt/atyadb-sight/deploy/nginx/certs/fullchain.pem
/opt/atyadb-sight/deploy/nginx/certs/privkey.pem
```

These are the file names that Let's Encrypt uses. For a short test you can create a self-signed certificate, which browsers will warn about:

```bash
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout deploy/nginx/certs/privkey.pem \
  -out deploy/nginx/certs/fullchain.pem \
  -subj "/CN=sight.company.com"
```

## 3. Set the encryption key

[Generate a key](configuration.html#generate-an-encryption-key) and save it in `/opt/atyadb-sight/.env`:

```text
ATYADB_SECRET_KEY=<your key>
```

Keep a copy somewhere safe, such as your password manager. Without it, stored database passwords cannot be read.

## 4. Start the stack

```bash
docker compose -f docker-compose.prod.yml up -d
docker compose -f docker-compose.prod.yml ps
```

## 5. Create the first admin

```bash
docker compose -f docker-compose.prod.yml exec atyadb-sight cat /data/first-admin-token.txt
```

Open `https://sight.company.com`, paste the token and create the admin. Then [add your colleagues](admin.html#add-people).

## 6. Connect the databases

1. [Register your licence key](licensing.html).
2. [Create the read-only login](databases.html) on each database and add the instances.
3. [Set up alert rules and notifications](alerts.html).

## Hardening checklist

- Keep sign-in on, and give each person their own account. Use the Viewer role unless they need to change something.
- Set `ATYADB_SECRET_KEY` and store a copy outside the server.
- Allow access only from your office network or VPN.
- Set `ATYADB_API_TOKEN` only if a script needs it. It has admin rights.
- Connect to databases with TLS mode `verify-full` where you can.
- [Back up the data volume](operations.html#back-up-the-hub) and test a restore.
- Run discovery scans only on networks you are authorised to scan.
- Treat evidence reports as confidential. They contain account names and security settings.
