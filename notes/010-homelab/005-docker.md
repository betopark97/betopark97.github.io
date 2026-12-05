# Docker

Docker Engine and Compose on the server prepared in [Setup](004-setup.md). Verified on Ubuntu Server 26.04.1 LTS (`resolute`, amd64) with Docker Engine 29.10.0 and Compose v5.8.0.

## Check the release before adding the repository

::: {.term}

```{#cb1 .shell .number-lines}
cat /etc/os-release
dpkg --print-architecture
command -v docker || true
```

:::

* **Confirm Docker lists your codename.** [Docker's Ubuntu install page](https://docs.docker.com/engine/install/ubuntu/) names the supported releases; 26.04 `resolute` is on it. Never substitute another release's codename.
* **Remove any existing Docker first.** A `docker` from the installer's snap or Ubuntu's `docker.io` package conflicts with Docker's own packages.

## Add Docker's APT repository

::: {.term}

```{#cb2 .shell .number-lines}
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
apt-cache policy docker-ce
```

:::

The source is a deb822 `.sources` file; APT 3 on 26.04 has no `apt-key`, so the key lives in `/etc/apt/keyrings/`. Expect `apt update` to fetch `download.docker.com/linux/ubuntu resolute InRelease`, and `apt-cache policy` to show a candidate from that repository:

::: {.term}

```{#cb3 .text .number-lines}
docker-ce:
  Installed: (none)
  Candidate: 5:29.10.0-1~ubuntu.26.04~resolute
```

:::

## Install Engine and the Compose plugin

::: {.term}

```{#cb4 .shell .number-lines}
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl status docker --no-pager
docker --version
docker compose version
sudo docker run --rm hello-world
```

:::

Expect `docker.service` `enabled` and `active (running)`, both version commands to answer, and `Hello from Docker!`. `--rm` deletes the test container; the `hello-world` image stays cached.

## Keep using `sudo docker`

* **Do not add your user to the `docker` group by default.** The daemon runs as root and the socket is its API, so group membership is root without a password. Add it only for a specific need, on a host only you use.

## Decide exposure before publishing a port

* **Treat every `ports:` entry as public until checked.** Docker writes its own iptables rules, so a published port bypasses UFW.
* **Bind to the narrowest address that works.** A bare `8080:80` listens on every interface.

::: {.table-responsive}

| Binding             | Reachable from  |
| ------------------- | --------------- |
| `127.0.0.1:8080:80` | the server only |
| `<lan-ip>:8080:80`  | the LAN         |
| `8080:80`           | every interface |

:::

## Plan a service before deploying it

Write these down per service, before the first `docker compose up`:

::: {.term}

```{#cb5 .text .number-lines}
Compose file: /srv/<service>/compose.yaml
Persistent data: /srv/<service>/<volume>
Published ports: <address>:<port>, reachable from localhost | LAN | beyond
Restart policy: <policy>
Backup: <what, where, how often>
```

:::

`/srv/` is the FHS home for data a server serves. Pick the layout once, before creating directories, so every service follows it.

---

[Last modified: 2026-12-04]{.note-modified}
