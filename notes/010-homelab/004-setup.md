# Setup

## Intro

This note walks through turning a spare machine into a headless Ubuntu Server LTS box you administer over SSH. The hardware does not matter much --- an x86 mini PC, an old laptop, a tower with a dead GPU, or an ARM board like a Raspberry Pi all end up in the same place. Only the flashing step and the image file differ.

Target state at the end of this note:

* Ubuntu Server 26.04 LTS ("Resolute Raccoon") installed on internal storage.
* Reachable over SSH with key-only login, on a fixed IP.
* Firewalled, patching itself, with a clock that is correct.
* Clean base ready for Docker or Kubernetes(k3s).

::: {.callout-note}

## NoteNote

26.04 LTS was released 23 April 2026 and gets free security updates until April 2031, extended to April 2036 with a free Ubuntu Pro subscription. Pick the LTS, never the interim release (25.10, 26.10 ...) --- interim releases are supported for 9 months only, which means a forced reinstall every year.

:::

## Hardware Checklist

The bench checklist, the target-disk check and the reference machine are in [Hardware Requirements](002-hardware-requirements.md). Versions are in [Software Requirements](003-software-requirements.md).

## What is Flashing and Why

An `.iso` is not a normal file you copy --- it is a **byte-for-byte image of a whole disk**, including its partition table and bootloader. Flashing means writing those bytes to the USB stick starting at sector 0, so the stick becomes a clone of that disk.

Why a plain copy fails:

* **Firmware does not read your filesystem.** At power-on, the UEFI firmware looks for an EFI System Partition and a boot file at a fixed location (`/EFI/BOOT/BOOTX64.EFI`). Drag-and-dropping `ubuntu.iso` onto the stick puts one large file inside the stick's existing filesystem. The boot structures stay buried inside it, so firmware finds nothing bootable.
* **The image brings its own partition table.** Ubuntu ships a *hybrid* ISO that boots on both legacy BIOS and UEFI. That dual layout lives in the first sectors of the image --- outside any file --- so it can only arrive by raw write.
* **Raw writes are destructive and privileged.** Flashing overwrites the partition table, so the stick's old contents are gone, and the OS requires admin rights to write a block device directly. That is why every tool below asks for a password and shows a scary confirmation.

The same logic applies to `.img.xz` images for ARM boards; those are pre-installed system images rather than installers, so the flashed card *is* the finished system.

::: {.callout-warning}

## WarningWarning

Flashing writes to whatever device you select. Selecting your own laptop's disk destroys it, and there is no undo. Confirm the device by size and name before every write.

:::

## Pick a Flashing Tool

::: {.table-responsive}

| Tool                                                         | Version  | Platform                | Use it when                                                                                                                                      |
| ------------------------------------------------------------ | -------- | ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| [Rufus](https://rufus.ie/)                                   | 4.15     | Windows                 | Default on Windows. Fastest, handles ISO quirks, portable single `.exe`.                                                                         |
| [balenaEtcher](https://etcher.balena.io/)                    | 2.1.6    | Windows / macOS / Linux | You want one simple GUI everywhere: pick image, pick drive, flash.                                                                               |
| [Raspberry Pi Imager](https://www.raspberrypi.com/software/) | 2.0.10   | Windows / macOS / Linux | Flashing SD cards or ARM `.img.xz` images. 2.0 adds a setup wizard that pre-seeds cloud-init (hostname, user, SSH key, Wi-Fi) before first boot. |
| [Ventoy](https://www.ventoy.net/)                            | 1.1.17   | Windows / Linux         | You install OSes often. Installed once to the stick, then you just copy `.iso` files onto it and choose at boot --- no reflashing per image.     |
| `dd`                                                         | built in | macOS / Linux           | You are already in a terminal and want no extra software.                                                                                        |

:::

Any of them produce the same bootable stick. Rufus for Windows, `dd` or Etcher for macOS, Pi Imager for cards.

## Download and Verify the Image

Grab the server image for your architecture:

* x86: [`ubuntu-26.04-live-server-amd64.iso`](https://releases.ubuntu.com/26.04/) (\~2.7 GiB) --- the installer image.
* ARM boards / SBC: `ubuntu-26.04-preinstalled-server-arm64+raspi.img.xz` from [cdimage](https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/) --- no installer, boots straight into a running system.

::: {.term}

```{#cb1 .shell .number-lines}
cd ~/Downloads
curl -O https://releases.ubuntu.com/26.04/ubuntu-26.04-live-server-amd64.iso
curl -O https://releases.ubuntu.com/26.04/SHA256SUMS
curl -O https://releases.ubuntu.com/26.04/SHA256SUMS.gpg
```

:::

### Step 1: Check the Checksum

A truncated or corrupted download produces an installer that fails halfway, usually with a confusing error. Comparing hashes takes ten seconds.

::: {.term}

```{#cb2 .shell .number-lines}
# macOS
shasum -a 256 --ignore-missing -c SHA256SUMS

# Linux
sha256sum --ignore-missing -c SHA256SUMS
```

:::

Expected output:

::: {.term}

```{#cb3 .text .number-lines}
ubuntu-26.04-live-server-amd64.iso: OK
```

:::

### Step 2: Check the Signature (Optional but Cheap)

The checksum only proves the file matches `SHA256SUMS`. Verifying the GPG signature proves `SHA256SUMS` itself came from Canonical, which matters when you download from a random mirror.

::: {.term}

```{#cb4 .shell .number-lines}
gpg --keyid-format long --keyserver hkp://keyserver.ubuntu.com \
  --recv-keys 0x46181433FBB75451 0xD94AA3F0EFE21092
gpg --keyid-format long --verify SHA256SUMS.gpg SHA256SUMS
```

:::

Look for `Good signature from "Ubuntu CD Image Automatic Signing Key"` with fingerprint `8439 38DF 228D 22F7 B374 2BC0 D94A A3F0 EFE2 1092`.

::: {.callout-note}

## NoteNote

`gpg: WARNING: This key is not certified with a trusted signature!` is expected --- you never signed Canonical's key personally. The fingerprint matching is the check that counts.

:::

## Flash the Stick

### Rufus (Windows)

1.  Insert the USB stick and run `rufus-4.15.exe`.
2.  **Device**: select the stick --- verify by capacity, not by drive letter.
3.  **Boot selection**: `SELECT` and choose the ISO.
4.  **Partition scheme**: `GPT`, **Target system**: `UEFI (non CSM)`. Use `MBR` + `BIOS or UEFI` only for pre-2012 hardware.
5.  `START`. If asked about downloading Syslinux/GRUB files, allow it.
6.  Wait for `READY`, then `CLOSE` and eject.

### balenaEtcher (any OS)

1.  Download the build for your CPU: **Etcher for macOS (arm64)** on Apple Silicon, x64 only on an Intel Mac. On macOS, drag it from the `.dmg` into **Applications** and approve the security prompt on first launch.
2.  `Flash from file` → the ISO.
3.  `Select target` → the stick, identified by capacity. Etcher hides system disks by default, which is the main reason to prefer it if `dd` makes you nervous.
4.  `Flash!`, enter your password, wait for validation to finish.

::: {.callout-warning}

## WarningWarning

After flashing, macOS may say the disk is not readable. Click **Eject**, never **Initialize**: the stick now holds Linux partitions macOS cannot read, and initializing erases the installer.

:::

### Raspberry Pi Imager (SD cards, ARM images)

1.  `CHOOSE DEVICE` → your board, or `No filtering` for the generic `.img.xz`.
2.  `CHOOSE OS` → `Other general-purpose OS` → `Ubuntu` → `Ubuntu Server 26.04 LTS (64-bit)`, or `Use custom` for a downloaded file.
3.  `CHOOSE STORAGE` → the card.
4.  In `OS customisation`, set hostname, username, password, and paste your SSH public key, then enable SSH. This writes cloud-init user-data to the boot partition so the board comes up headless --- no monitor needed at all.
5.  `WRITE`.

### dd (macOS)

::: {.term}

```{#cb5 .shell .number-lines}
# 1. Identify the stick — note the disk number, e.g. disk4
diskutil list

# 2. Unmount it (but do not eject it)
diskutil unmountDisk /dev/disk4

# 3. Write the image to the RAW device (/dev/rdiskN is much faster than /dev/diskN)
sudo dd if=ubuntu-26.04-live-server-amd64.iso of=/dev/rdisk4 bs=4m

# 4. Eject
diskutil eject /dev/disk4
```

:::

::: {.callout-note}

## NoteNote

macOS `dd` prints nothing while working. Press `Ctrl+T` to print progress. A 2.7 GiB write takes roughly 2--5 minutes on USB 3.

:::

### dd (Linux)

::: {.term}

```{#cb6 .shell .number-lines}
# 1. Identify the stick by size and model
lsblk -o NAME,SIZE,MODEL,MOUNTPOINTS

# 2. Write, then flush kernel buffers before unplugging
sudo dd if=ubuntu-26.04-live-server-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
sync
```

:::

Replace `sdX` with the whole device (`sdb`), never a partition (`sdb1`).

## Prepare BIOS/UEFI on the Server

Reboot the target machine and hold the setup key during power-on --- `F2`, `F10`, `F12`, `Del`, or `Esc` depending on vendor. Then:

* **Boot order**: put the USB stick first, or use the one-time boot menu.
* **Secure Boot**: leave it **on**. Ubuntu's bootloader and kernel are signed by Canonical, so it boots fine. Only third-party out-of-tree drivers require turning it off.
* **Fast Boot / Ultra Fast Boot**: turn **off**, otherwise USB devices are not enumerated early enough to boot from.
* **Restore on AC Power Loss**: set to `Power On` (sometimes `Last State`). Without this, the server stays dark after a power cut until you walk over and press the button.
* **Virtualisation** (`VT-x`, `AMD-V`, `SVM`, plus `VT-d`/`IOMMU`): enable if you plan on VMs.
* **Wake-on-LAN**: enable if you want to power the box up remotely later.

Save, exit, and boot the stick. After a few seconds you land on the installer's language screen.

To boot the stick once without changing the boot order, power on with the stick already inserted and tap the boot-menu key (`F11`, `F12`, `F8` or `Esc`, depending on the motherboard). Pick the entry named after the stick, such as `UEFI: SanDisk`. If it is missing, check the firmware settings above rather than picking an unfamiliar disk.

## Run the Installer

The installer is `subiquity`, a text UI driven with arrow keys, `Tab`, `Space`, and `Enter`. Screens in order:

1.  **Language** --- English keeps log messages searchable.
2.  **Installer update** --- accept if offered; it pulls bug fixes for the installer itself.
3.  **Keyboard layout** --- set it correctly now or the password you type at first login will not be the one you set. Pick the layout printed on the physical keys, not the one for your country: a US QWERTY keyboard in Korea is `English (US)`. Test symbol keys if the screen offers a test field.
4.  **Type of install** --- `Ubuntu Server` (full). The `minimized` variant strips tooling meant for interactive administration, which is the opposite of what a homelab wants. Leave **Search for third-party drivers** unchecked; install GPU drivers deliberately once SSH works.
5.  **Network** --- the installer tries DHCP on wired interfaces. Let it, and pin a static address after first boot (below); doing it here works too but is fiddlier in a text UI. Note the assigned IP shown on this screen.
6.  **Proxy** --- leave empty unless your network requires one.
7.  **Mirror** --- geolocated automatically. Leave as-is; a wrong mirror only slows downloads.
8.  **Storage** --- `Use an entire disk`. Two decisions:
    * **Set up this disk as an LVM group**: yes. LVM lets you grow, shrink, and snapshot volumes later without reinstalling.
    * **Encrypt the LVM group with LUKS**: only if the machine could be stolen. An encrypted server cannot boot unattended --- it waits at a passphrase prompt after every power cut, which defeats a headless box.
    * **Grow the root volume to `max`.** The installer creates a 2G `/boot` partition and a volume group `ubuntu-vg`, but sizes the root volume `ubuntu-lv` at only `100G`. Under **USED DEVICES**, select `ubuntu-lv` → **Edit**, keep `ext4` and mount point `/`, set **Size** to `max`, then **Save**. Otherwise the rest of the disk sits unallocated inside the volume group.
9.  **Confirm destructive action** --- the last exit before the disk is wiped. Re-read the device name, and check the summary lists the target disk by model and capacity, not the installer stick.
10. **Profile** --- your name, a **server hostname** (used everywhere afterwards: `nas`, `lab01`), username, password. This user is an administrator with `sudo`. Keep the password in a password manager; after SSH hardening it is still needed for `sudo` and the local console.
11. **Ubuntu Pro** --- skip here, attach later in one command.
12. **SSH** --- check `Install OpenSSH server`. Then set `Import SSH identity` to `from GitHub` and enter your GitHub username to pull your public keys. Importing a key disables password authentication automatically.
13. **Featured snaps** --- select nothing. Install what you need later, from the repo you actually want it from.
14. **Install log** --- wait for `Reboot Now`, then pull the USB stick when prompted.

::: {.callout-note}

## NoteNote

No SSH keys on GitHub yet? Generate a pair on your laptop first --- see [Git & GitHub Setup](../002-devops/001-git-github/001-setup.md#ssh-key-authentication) --- and push the public key there before you reach this screen. Otherwise you fall back to password login and have to run `ssh-copy-id` afterwards.

:::

## First Login

On the server console, log in and find its address:

::: {.term}

```{#cb7 .shell .number-lines}
ip -brief address
hostnamectl
```

:::

### Verify the host key

From your laptop:

::: {.term}

```{#cb8 .shell .number-lines}
ssh <username>@<ip-address>
```

:::

The first connection prints `The authenticity of host ... can't be established` with an ED25519 `SHA256:` fingerprint. Compare it with the server's own, read on the local console:

::: {.term}

```{#cb9 .shell .number-lines}
sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

:::

* **Type `yes` only if the fingerprints match.** The laptop then records the key in `~/.ssh/known_hosts` and warns if it ever changes.

### Install your public key

If you skipped the key import, copy your existing public key over now. Reuse a key you already have; never copy a private key to the server.

::: {.term}

```{#cb10 .shell .number-lines}
ssh-copy-id -i ~/.ssh/id_ed25519.pub <username>@<ip-address>
```

:::

Prove the key works on its own, with password fallback switched off:

::: {.term}

```{#cb11 .shell .number-lines}
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no \
  -i ~/.ssh/id_ed25519 <username>@<ip-address>
```

:::

A passphrase prompt here is the key's own passphrase, which is fine.

### Add an SSH alias

Append to `~/.ssh/config` on the laptop, keeping existing entries:

::: {.term}

```{#cb12 .text .number-lines}
# ~/.ssh/config
Host <hostname>
    HostName <ip-address>
    User <username>
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
```

:::

Now `ssh <hostname>` connects. The alias is client-side only, not DNS: if the server's IP changes, update `HostName`. `IdentitiesOnly yes` stops SSH offering every key in the agent, which matters when you hold several (personal and work).

### Reboot once before going headless

::: {.term}

```{#cb13 .shell .number-lines}
sudo apt update && sudo apt upgrade
whoami; hostname; hostname -I; df -h /
sudo reboot
```

:::

`df -h /` shows slightly less than the volume size because of filesystem overhead. Reconnect with `ssh <hostname>` after the reboot. Keep the monitor and keyboard attached until this reconnect works; everything below is over SSH.

## Baseline Hardening and Housekeeping

Run these once, in order. Each is small and independently useful.

### Patch Everything

::: {.term}

```{#cb14 .shell .number-lines}
sudo apt update && sudo apt full-upgrade -y
sudo reboot        # only if /var/run/reboot-required exists
```

:::

Check whether a reboot is actually needed:

::: {.term}

```{#cb15 .shell .number-lines}
ls /var/run/reboot-required 2>/dev/null && cat /var/run/reboot-required.pkgs
```

:::

### Hostname and Timezone

::: {.term}

```{#cb16 .shell .number-lines}
sudo hostnamectl set-hostname lab01
sudo timedatectl set-timezone Asia/Seoul
timedatectl status
```

:::

26.04 uses **chrony** as the time daemon (it replaced `systemd-timesyncd` for new installs) with authenticated NTP against Canonical's servers. Confirm sync:

::: {.term}

```{#cb17 .shell .number-lines}
chronyc tracking
```

:::

### Static IP with Netplan

A server whose address moves is a server you cannot find. Either reserve a DHCP lease on your router (simplest, keeps config in one place) or pin it on the host. Do one, never both: a host static IP inside the router's DHCP pool can collide with another device.

#### Check the server is on the private LAN first

::: {.term}

```{#cb18 .shell .number-lines}
ip -br link
ip -4 -br addr show <interface>
ip -4 route show default
```

:::

* **Compare the server's gateway with the laptop's.** Both should be on the same private range (`192.168.x.x`, `172.16–31.x.x`, `10.x.x.x`).
* **A public IP means the cable is in the wrong box.** Some ISP setups pair a modem or wall switch with a separate Wi-Fi router. A port on the modem hands out a public address with no router firewall in front.
* **Move the server's cable to a LAN port on the router, not WAN.** Then reconnect at the new IP and update `HostName` in `~/.ssh/config`.

#### Reserve the address on the router

1.  Note the wired interface's MAC address from `ip -br link`.
2.  Open the router's admin page at its gateway address (`http://<gateway-ip>`). If it does not load, test `nc -vz -G 3 <gateway-ip> 80` and `443`; a ping reply alone does not prove the web UI is there.
3.  Log in with the router admin account, not the server's. If prompted to change a default login, set a unique one and store it in a password manager.
4.  Find the DHCP reservation screen. Labels vary by firmware: `DHCP reservation`, `Static lease`, `Address reservation`; on Korean ISP routers `수동 IP 할당 설정`, `DHCP 고정 할당` or `IP 주소 고정 할당`. For example, `장치설정` → `네트워크 관리` → `LAN 연결 설정`.
5.  Add the server's MAC, its current private IP and a description, then save or apply. Leave any "this PC" shortcut unchecked; it fills in the laptop's MAC, not the server's.
6.  Confirm the entry is listed, `sudo reboot`, and check `ip -4 -br addr show <interface>` returns the same address.

Leave the server on DHCP; the router now always hands it the same address.

#### Or pin it on the host with Netplan

Find the interface name and write a new Netplan file --- do not edit the cloud-init one:

::: {.term}

```{#cb19 .shell .number-lines}
ip -brief link
```

:::

::: {.term}

```{#cb20 .shell .number-lines}
sudo tee /etc/netplan/99-homelab.yaml > /dev/null <<'EOF'
network:
  version: 2
  renderer: networkd
  ethernets:
    enp1s0:
      dhcp4: false
      addresses:
        - 192.168.0.50/24
      routes:
        - to: default
          via: 192.168.0.1
      nameservers:
        addresses: [192.168.0.1, 1.1.1.1]
EOF
sudo chmod 600 /etc/netplan/99-homelab.yaml
```

:::

Apply with the safety net --- `netplan try` reverts automatically after 120 seconds if you do not confirm, so a typo cannot lock you out:

::: {.term}

```{#cb21 .shell .number-lines}
sudo netplan try
```

:::

::: {.callout-note}

## NoteNote

Netplan warns about world-readable config because these files can hold Wi-Fi secrets. The `chmod 600` above is what silences it.

:::

### Lock Down SSH

Never edit `/etc/ssh/sshd_config` directly; drop a file into the include directory so package upgrades stay conflict-free. Name it with a **low** number:

::: {.term}

```{#cb22 .shell .number-lines}
sudo tee /etc/ssh/sshd_config.d/01-homelab.conf > /dev/null <<'EOF'
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
KbdInteractiveAuthentication no
EOF
sudo sshd -t
sudo sshd -T | grep -E '^(pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|permitrootlogin) '
sudo systemctl reload ssh
```

:::

* **Prefix the file `01-`, not `99-`.** For these directives sshd keeps the **first** value it reads, and include files load in lexical order. The installer's `50-cloud-init.conf` sets `PasswordAuthentication yes`, so a `99-` file loses to it silently.
* **Check effective values with `sshd -T`, not the file.** `sshd -t` only validates syntax --- reloading a broken config is how people lose access to headless machines. `sshd -T` shows what sshd will actually enforce; expect `passwordauthentication no`.
* **Leave `50-cloud-init.conf` alone.** It is generated provisioning config; override it from your own file instead.

To see which file sets what:

::: {.term}

```{#cb23 .shell .number-lines}
sudo grep -RnE '^[[:space:]]*(Include|PasswordAuthentication|PubkeyAuthentication|KbdInteractiveAuthentication)' \
  /etc/ssh/sshd_config /etc/ssh/sshd_config.d/
```

:::

`Match` blocks apply per connection; check those with `sshd -T -C user=<username>,host=<host>,addr=<ip>`.

From a second terminal, prove a password-only login is now refused:

::: {.term}

```{#cb24 .shell .number-lines}
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password \
  -o KbdInteractiveAuthentication=no <hostname>
```

:::

Expect `Permission denied (publickey)`, then confirm a normal `ssh <hostname>` still works.

::: {.callout-warning}

## WarningWarning

Confirm key-based login works in a **second** terminal before closing your current session. With `PasswordAuthentication no` and no working key, your only way back in is a physical keyboard.

:::

26.04 ships OpenSSH 10.2, which drops DSA keys entirely and negotiates post-quantum key exchange (`mlkem768x25519-sha256`) by default. `PerSourcePenalties` is also on by default, temporarily blocking addresses that keep failing authentication --- useful, and one reason `fail2ban` is now optional rather than essential.

### Firewall

::: {.term}

```{#cb25 .shell .number-lines}
sudo ufw allow OpenSSH
sudo ufw enable
sudo ufw status verbose
```

:::

Order matters: allow SSH *before* enabling, or you cut your own connection. Keep the current session open and open a fresh `ssh <hostname>` in a second terminal before trusting it. Expected status:

::: {.term}

```{#cb26 .text .number-lines}
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), disabled (routed)
22/tcp (OpenSSH)           ALLOW IN    Anywhere
22/tcp (OpenSSH (v6))      ALLOW IN    Anywhere (v6)
```

:::

* **Open application ports only when a service needs them.** Docker-published ports bypass UFW; see [Docker](005-docker.md#decide-exposure-before-publishing-a-port).
* **Keep SSH off the public internet.** Port-forwarding 22 on the router is not a remote-access plan; pick one deliberately (VPN, Tailscale) when you need it.

### Automatic Security Updates

26.04 Server ships `unattended-upgrades` installed and enabled. Check before changing anything:

::: {.term}

```{#cb27 .shell .number-lines}
dpkg-query -W -f='${Status}\n' unattended-upgrades
cat /etc/apt/apt.conf.d/20auto-upgrades
systemctl status apt-daily-upgrade.timer --no-pager
sudo sed -n '1,100p' /etc/apt/apt.conf.d/50unattended-upgrades
apt-config shell AutoReboot Unattended-Upgrade::Automatic-Reboot
```

:::

Defaults on a fresh 26.04.1 install:

::: {.table-responsive}

| Check                                 | Default                                              |
| ------------------------------------- | ---------------------------------------------------- |
| package                               | `install ok installed`                               |
| `20auto-upgrades`                     | `Update-Package-Lists "1"`, `Unattended-Upgrade "1"` |
| `apt-daily-upgrade.timer`             | `enabled`, `active (waiting)`                        |
| allowed origins                       | release, `-security`, ESM apps/infra security        |
| `-updates`, `-proposed`, `-backports` | commented out                                        |
| automatic reboot                      | off (`apt-config` prints nothing)                    |

:::

* **Expect security fixes only.** Ordinary bug-fix updates still need a manual `apt upgrade`. The ESM origins do nothing until Ubuntu Pro is attached.

If the package is missing:

::: {.term}

```{#cb28 .shell .number-lines}
sudo apt install -y unattended-upgrades
sudo dpkg-reconfigure --priority=low unattended-upgrades
```

:::

Optionally let it reboot itself in the small hours when a kernel update requires it:

::: {.term}

```{#cb29 .shell .number-lines}
sudo tee /etc/apt/apt.conf.d/52homelab-reboot > /dev/null <<'EOF'
Unattended-Upgrade::Automatic-Reboot "true";
Unattended-Upgrade::Automatic-Reboot-Time "04:30";
EOF
```

:::

Dry-run to see what it would do:

::: {.term}

```{#cb30 .shell .number-lines}
sudo unattended-upgrade --dry-run --debug
```

:::

### Attach Ubuntu Pro (Free)

Free for personal use on up to 5 machines. It extends security coverage from 5 to 10 years, adds ESM for the much larger `universe` repository, and enables Livepatch (kernel patches without reboots --- now on ARM64 too). Get a token from [ubuntu.com/pro/dashboard](https://ubuntu.com/pro/dashboard):

::: {.term}

```{#cb31 .shell .number-lines}
sudo pro attach <your-token>
sudo pro status
```

:::

## Laptop and Power Behaviour

If the server is a laptop, it will suspend when you close the lid and vanish from the network. Tell `logind` to ignore the lid:

::: {.term}

```{#cb32 .shell .number-lines}
sudo mkdir -p /etc/systemd/logind.conf.d
sudo tee /etc/systemd/logind.conf.d/99-homelab.conf > /dev/null <<'EOF'
[Login]
HandleLidSwitch=ignore
HandleLidSwitchDocked=ignore
HandleLidSwitchExternalPower=ignore
EOF
sudo systemctl restart systemd-logind
```

:::

For any headless machine, mask sleep outright:

::: {.term}

```{#cb33 .shell .number-lines}
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
```

:::

## 26.04 LTS Specifics Worth Knowing

Coming from 24.04 or from older tutorials, these changes bite:

* **`sudo` is now `sudo-rs`**, a Rust reimplementation. It reads the same `/etc/sudoers` and `/etc/sudoers.d/`, so ordinary use is identical. Exotic options may be unsupported; the original is still installed as `sudo.ws`.

* **Core utilities come from `rust-coreutils`** (uutils). GNU versions remain available with a `gnu` prefix, e.g. `gnuls`, `gnusort`. Scripts relying on GNU-only flags may need it. To switch the whole system:

  ::: {.term}

  ```{#cb34 .shell .number-lines}
  # GNU
  sudo apt install coreutils-from-gnu --allow-remove-essential
  # back to Rust
  sudo apt install coreutils-from-uutils --allow-remove-essential
  ```

  :::

  `cp`, `mv`, and `rm` are still GNU implementations regardless.

* **cgroup v1 is gone** (systemd 259). Any container runtime or tooling still expecting the legacy hierarchy will not start. Current Docker and k3s are fine.

* **`/tmp` is a tmpfs**, so it lives in RAM and is wiped on reboot. Do not stage a 40 GB restore there.

* **APT 3** removed `apt-key`. Third-party repos must place their key in `/etc/apt/keyrings/` and reference it with `signed-by=`.

* **System V init script support is deprecated** --- this is the last LTS that honours it. Write systemd units.

* **`amd64v3` packages are opt-in** and build for the `x86-64-v3` microarchitecture (roughly any AMD64 CPU from the last decade). Free performance if your hardware qualifies:

  ::: {.term}

  ```{#cb35 .shell .number-lines}
  echo 'APT::Architecture-Variants "amd64v3";' | sudo tee /etc/apt/apt.conf.d/99enable-amd64v3
  sudo apt update && sudo apt upgrade
  ```

  :::

* **The real-time kernel is free** in 26.04, outside Ubuntu Pro. Irrelevant for most homelabs, handy for audio or industrial I/O.

## Prove the Server Runs Headless

Once key login, the IP reservation, UFW and (if installed) Docker all work, unplug the monitor, keyboard and mouse. Keep power and Ethernet connected.

::: {.term}

```{#cb36 .shell .number-lines}
ssh <hostname>
sudo reboot
# wait for boot, then from the laptop
ssh <hostname>
hostname
systemctl is-active ssh docker
ip -4 -br addr show <interface>
```

:::

Expect the hostname, `active` for each service and the reserved IP. Only now is the console safe to put away.

## Where to Go Next

Container runtime: [Docker](005-docker.md).

Or skip straight to the orchestrator this section uses:

::: {.term}

```{#cb37 .shell .number-lines}
curl -sfL https://get.k3s.io | sh -
sudo k3s kubectl get nodes
```

:::

## Repeatable Installs (Optional)

Building more than one node? Do not click through the installer repeatedly. Subiquity reads a cloud-init **autoinstall** file, so an identical node can be provisioned unattended: put `user-data` and an empty `meta-data` in the root of a second USB stick labelled `CIDATA`, boot the normal installer stick alongside it, and the install runs with no keyboard input.

The lazy way to author that file is to install one machine by hand, then copy the config it wrote:

::: {.term}

```{#cb38 .shell .number-lines}
sudo cat /var/log/installer/autoinstall-user-data
```

:::

Edit the hostname, user, and SSH keys, and reuse it for the rest of the fleet.

## References

* Ubuntu Server installation tutorial: [https://documentation.ubuntu.com/server/tutorial/basic-installation/](https://documentation.ubuntu.com/server/tutorial/basic-installation/){.uri}
* Installer screen-by-screen guide: [https://canonical-subiquity.readthedocs-hosted.com/en/latest/tutorial/screen-by-screen.html](https://canonical-subiquity.readthedocs-hosted.com/en/latest/tutorial/screen-by-screen.html){.uri}
* Ubuntu 26.04 LTS release notes: [https://documentation.ubuntu.com/release-notes/26.04/](https://documentation.ubuntu.com/release-notes/26.04/){.uri}
* Summary for LTS users (24.04 → 26.04 changes): [https://documentation.ubuntu.com/release-notes/26.04/summary-for-lts-users/](https://documentation.ubuntu.com/release-notes/26.04/summary-for-lts-users/){.uri}
* How to verify your Ubuntu download: [https://ubuntu.com/tutorials/how-to-verify-ubuntu](https://ubuntu.com/tutorials/how-to-verify-ubuntu){.uri}
* Netplan reference: [https://netplan.readthedocs.io/](https://netplan.readthedocs.io/){.uri}
* Autoinstall reference: [https://canonical-subiquity.readthedocs-hosted.com/en/latest/reference/autoinstall-reference.html](https://canonical-subiquity.readthedocs-hosted.com/en/latest/reference/autoinstall-reference.html){.uri}
* Ubuntu Pro (free for personal use): [https://ubuntu.com/pro](https://ubuntu.com/pro){.uri}

---

[Last modified: 2026-12-04]{.note-modified}
