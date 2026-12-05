# Homelab

## Preface

There a lot of different hardwares for homelabs. This section will cover homelabbing with an old computer collecting dust.

OS: Ubuntu Server LTS\
Orchestrator: Kubernetes k3s

Versions: Ubuntu Server 26.04.1 LTS, Docker Engine 29.10.0, Compose v5.8.0. Out of scope: GPU drivers.

## Reading Path

::: {.table-responsive}

| Page                                                  | What it answers                                                                    |
| ----------------------------------------------------- | ---------------------------------------------------------------------------------- |
| [Preface](001-preface.md)                             | why self-host on a spare computer                                                  |
| [Hardware Requirements](002-hardware-requirements.md) | what machine and bench do I need, and which disk gets wiped                        |
| [Software Requirements](003-software-requirements.md) | which OS and tools, at which versions                                              |
| [Setup](004-setup.md)                                 | how do I install Ubuntu Server and run it headless over SSH                        |
| [Docker](005-docker.md)                               | how do I install Docker and Compose, and what do I decide before the first service |

:::

Mid-install, open [Setup](004-setup.md); with SSH working, go to [Docker](005-docker.md).
