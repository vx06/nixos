# NixOS config

**some of the todos**:

- [ ] reduce system size (treesitter specific languages only)
- [ ] noctalia plugins: homeassistant, opnsense, beszel, modern clock, razer control
- [ ] facter, disko
- [ ] add legion laptop to config

- for drax host reinstall: facter hardware configuration, disko fs management
- check bios if csm is enabled

**Notes for new hosts:**

- create GPT partition during install, 1GB FAT32 with esp flag, mounted at /boot
- secrets: .ssh private key -> .config/sops/age/keys.txt generated age key.
  generate public age key -> paste as &admin_user_host in .sops.yaml.
  openssh /etc/ssh pubkey to age key becomes host agekey in .sops.yaml
- create host file and import hardware conf

running nixos unstable

rabbit holes i have to jump in:

- improve nix language knowledge
- flake parts, clan, colmena, deploy-rs, nixos-anywhere
- systemd deep dive (concepts, sandboxing/security (Protect*, Private*, ... directives))
- initrd
- security hardening (sysctl, ssh, nixos security.\*)
- boot settings (lanzaboote, disk encryption, measured boot)
- users.mutableUsers
- networking, dns, homelab prep
- immutable infrastructure
- networking (namespaces, veth, vlans, firewall rules, policies, networkd, ... )
- filesystems (maybe nixos NAS? :O)
- automations, tests
- moore

## Installing legion

The disk layout is in `hosts/legion/disko.nix`. drax builds the system and installs it over SSH with nixos-anywhere, while the laptop runs a NixOS ISO. All commands run on drax, in `bash`, inside this repo.

**1. Create the laptop's keys**

Without its host key the laptop can't decrypt the login password, so this has to happen before the install.

```bash
export k=~/legion-keys
mkdir -p $k/etc/ssh $k/home/vx/.ssh $k/home/vx/.config/sops/age
chmod 700 $k $k/home/vx $k/home/vx/.ssh
nix shell nixpkgs#sops nixpkgs#ssh-to-age

ssh-keygen -t ed25519 -N "" -C root@legion -f $k/etc/ssh/ssh_host_ed25519_key
ssh-keygen -t ed25519 -N "" -C vx@legion -f $k/home/vx/.ssh/id_ed25519
(umask 077; ssh-to-age -private-key -i $k/home/vx/.ssh/id_ed25519 > $k/home/vx/.config/sops/age/keys.txt)

echo "host_legion:     $(ssh-to-age -i $k/etc/ssh/ssh_host_ed25519_key.pub)"
echo "admin_vx_legion: $(ssh-to-age -i $k/home/vx/.ssh/id_ed25519.pub)"
```

**2. Add them to the config**

In `.sops.yaml`, add both public keys as `&host_legion` and `&admin_vx_legion`. Then add `*admin_vx_legion` to both creation rules and `*host_legion` to the one for `hosts/common`. Re-encrypt the secrets:

```bash
sops updatekeys secrets/anki.yaml
# So far only the hosts can read this one, so it needs drax's host key
SOPS_AGE_KEY_CMD="sudo $(command -v ssh-to-age) -private-key -i /etc/ssh/ssh_host_ed25519_key" sops updatekeys hosts/common/common.yaml
```

To allow SSH logins from the laptop to the other hosts, copy `$k/home/vx/.ssh/id_ed25519.pub` to `hosts/common/pubkeys/vx@legion.pub`.

**3. Boot the ISO on the laptop**

- in the BIOS: Secure Boot off, graphics on hybrid/switchable
- after booting: connect to the network, set a password with `passwd`, get the address with `ip a`

**4. Check the hardware and create the facter report**

```bash
export ip=192.168.178.X
ssh nixos@$ip "lsblk -o NAME,SIZE,MODEL; lspci | grep -E 'VGA|3D'; cat /sys/class/dmi/id/bios_version"
ssh nixos@$ip "sudo nix --extra-experimental-features 'nix-command flakes' run nixpkgs#nixos-facter" > hosts/legion/facter.json
```

- the SSD has to be `nvme0n1`, otherwise change `device` in `disko.nix`
- the GPUs have to be `00:02.0` (Intel) and `01:00.0` (NVIDIA), otherwise change the bus IDs in `default.nix`
- the BIOS version should start with `M2CN`, which is what the Legion driver looks for
- `facter.json` contains MAC addresses and serial numbers, keep that in mind before pushing it to a public repo

**5. Install. This wipes the laptop's SSD.**

The disk passphrase is whatever you type here, so use the login password. They are not linked: changing one later doesn't change the other.

```bash
nix build --no-link "path:$PWD#nixosConfigurations.legion.config.system.build.toplevel" # warns about drives missing in disko.nix

read -rsp "Disk passphrase: " pw; echo
nix run nixpkgs#nixos-anywhere -- \
  --flake "path:$PWD#legion" \
  --target-host nixos@$ip \
  --disk-encryption-keys /tmp/secret.key <(printf %s "$pw") \
  --extra-files $k \
  --chown /home/vx 1000:100
```

`path:` also picks up files that git doesn't track yet.

**6. After the first login**

- delete the keys on drax: `rm -r ~/legion-keys`
- commit `facter.json`, `.sops.yaml` and the re-encrypted secrets
- Steam games on the RTX 4070: set the launch options to `nvidia-offload %command%`

**Later: unlock the disk with the YubiKeys**

Run this once per key, then enable `crypttabExtraOpts` in `disko.nix` and rebuild. The passphrase stays as a fallback.

```bash
sudo systemd-cryptenroll --fido2-device=auto /dev/disk/by-partlabel/disk-main-luks
```
