# Software Requirements

What runs on the server, and what the admin machine needs to build and reach it. The install itself is in [Setup](004-setup.md).

## Install the verified versions

::: {.table-responsive}

| Layer             | Pick                                               | Version                  |
| ----------------- | -------------------------------------------------- | ------------------------ |
| OS                | Ubuntu Server LTS, standard (not minimized), amd64 | 26.04.1 LTS (`resolute`) |
| Remote access     | OpenSSH server, chosen in the installer            | 10.2, shipped with 26.04 |
| Firewall          | UFW                                                | Ubuntu default           |
| Patching          | `unattended-upgrades`                              | preinstalled and enabled |
| Container runtime | Docker Engine from Docker's APT repository         | 29.10.0                  |
| Compose           | `docker-compose-plugin`                            | v5.8.0                   |
| Orchestrator      | k3s                                                | \—                       |
| Flashing tool     | balenaEtcher, arm64 build on Apple Silicon         | \—                       |

:::

* **Pick the LTS, never the interim release.** Interim releases (25.10, 26.10) get 9 months of support, which forces a reinstall every year.
* **Install Docker from Docker's repository, not the installer's snap.** Docker's own Ubuntu instructions, which [Docker](005-docker.md) follows, cover the APT packages only.
* **Skip every featured snap in the installer.** Install services later, from the source you actually want them from.

## Prepare the admin machine

::: {.table-responsive}

| Need                               | Use                                                                                    |
| ---------------------------------- | -------------------------------------------------------------------------------------- |
| SSH client and an ED25519 key pair | [Git & GitHub Setup](../002-devops/001-git-github/001-setup.md#ssh-key-authentication) |
| A flashing tool                    | [Pick a Flashing Tool](004-setup.md#pick-a-flashing-tool)                              |
| A password manager                 | holds the server account and router admin passwords                                    |

:::

---

[Last modified: 2026-12-04]{.note-modified}
