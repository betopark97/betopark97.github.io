# Hardware Requirements

What the server machine and the setup bench need. Installing the OS on it is in [Setup](004-setup.md); the software stack is in [Software Requirements](003-software-requirements.md).

## Check the bench before installing

::: {.table-responsive}

| Item                     | Minimum                                  |
| ------------------------ | ---------------------------------------- |
| Server machine           | 64-bit x86 (amd64) or ARM (arm64)        |
| Memory                   | 2 GB official, 8 GB for containers       |
| Disk                     | 5 GB official, 128 GB SSD for containers |
| USB stick                | 4 GB, erased by flashing                 |
| Second computer          | flashes the image, then runs SSH         |
| Monitor, keyboard, mouse | firmware and installer only              |
| Network                  | wired Ethernet                           |
| Router                   | admin login                              |

:::

* **Use wired Ethernet.** Wi-Fi on a server means a flaky, disappearing SSH target.
* **Get the router admin login before starting.** Reserving the server's IP needs it.
* **Plug the monitor into the graphics card, not the motherboard.** With a discrete GPU installed, firmware can send video to the card alone.
* **Keep the console attached until the [headless test](004-setup.md#prove-the-server-runs-headless) passes.** It is the only way back in if the network or SSH config is wrong.

Old laptops make good first servers: built-in UPS (the battery), quiet, low power. Their catch is the lid switch, handled in [Laptop and Power Behaviour](004-setup.md#laptop-and-power-behaviour).

## Identify the target disk before wiping it

Installing replaces everything on the chosen disk. Before booting the installer, list every physical disk with its model and capacity from the current OS.

::: {.term}

```{#cb1 .text .number-lines}
Disk: <model> <capacity>
Partition style: GPT | MBR
Holds the running OS: yes | no
Other physical disks: <none | list>
```

:::

* **Identify the disk by model and capacity in the installer.** Disk numbers and Linux device names (`sda`, `nvme0n1`) are not stable between operating systems.
* **Tell the installer stick apart from the target.** Both show up in the installer's disk list; the stick is the small removable one.

## Size against the reference machine

A repurposed desktop running the versions in [Software Requirements](003-software-requirements.md).

::: {.table-responsive}

| Part            | Spec                                                                                 |
| --------------- | ------------------------------------------------------------------------------------ |
| CPU             | Intel Core i5-9600K, 6 cores / 6 threads                                             |
| GPU             | NVIDIA GeForce RTX 2060, 6 GiB VRAM                                                  |
| Memory          | 16 GiB (2 × 8 GiB at 2667 MHz)                                                       |
| Storage         | Samsung SSD 860 EVO 500GB, GPT, the only physical disk (465.76 GiB in the installer) |
| Network         | Onboard wired Ethernet, interface `eno1`                                             |
| Installer stick | SanDisk Cruzer Blade, 57.73 GiB in the installer                                     |
| Admin machine   | Apple Silicon Mac                                                                    |

:::

* **Install the GPU driver only after the base server is stable over SSH.** A driver problem then cannot block the first remote login.

---

[Last modified: 2026-12-04]{.note-modified}
