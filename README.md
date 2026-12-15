# NixOS desktop config

NixOS 26.11 · GRUB dual boot with Windows · NVIDIA RTX 4080 Super · Hyprland · zsh · Neovim · Home Manager

The whole machine is described by this repo. You change a file, run `rebuild`, and the system
matches the files. If something breaks, pick the previous generation in the GRUB menu.

```
flake.nix                      inputs (nixpkgs 26.11, home-manager) + your username
hosts/desktop/
  configuration.nix            imports the modules below; stateVersion
  hardware-configuration.nix   PLACEHOLDER: replace with yours from /etc/nixos
modules/
  boot.nix                     GRUB (EFI), Windows via os-prober, clock fix for dual boot
  base.nix                     user, locale, network, sound, nix settings, garbage collection
  nvidia.nix                   NVIDIA open driver for Wayland
  desktop.nix                  Hyprland, greetd + tuigreet login, fonts, portals
  dev-base.nix                 Docker + GPU, nix-ld, direnv, CUDA binary cache
home/                          Home Manager (your user)
  default.nix                  everyday tools, git, theme
  shell.nix                    zsh, starship, tmux, fzf, eza, bat, zoxide
  neovim.nix                   neovim, plugins, language servers
  nvim/                        your Neovim Lua config (edited live)
  hyprland.nix                 links hypr/hyprland.lua
  hypr/hyprland.lua            Hyprland config + keybinds (edited live)
  wayland-apps.nix             foot, fuzzel, waybar, mako, hyprlock, hypridle
templates/research/            per-project dev shell: Python (uv), R, Snakemake
```

> **Why 26.11 and not 25.11?** 25.11 stopped receiving security updates at the end of June 2026.
> 26.11 is the current stable release. Upgrading later means changing the two `26.11` in
> `flake.nix` (but never `stateVersion`).

---

## 0. Before installing (in Windows)

1. **Turn off Fast Startup:** Control Panel → Power Options → "Choose what the power buttons do" →
   uncheck "Turn on fast startup". Otherwise Windows leaves the disk in a half-hibernated state.
2. **BitLocker:** if it's on, write down the recovery key first. Changing the boot order can make
   Windows ask for it once.
3. Shrink the Windows partition in Disk Management to free space for NixOS.

## 1. Install with the graphical ISO (Calamares)

1. Boot the NixOS 26.11 graphical ISO, connect to the internet.
2. **Partitions:** choose *Manual partitioning*. In the free space create:
   - **1 GB, FAT32**, mount point `/boot`, flag `boot` (NixOS's own EFI partition)
   - **the rest, ext4**, mount point `/`
   - Do **not** touch or mount the Windows partitions or Windows' 200 MB EFI partition.
3. **Desktop:** choose **No desktop**.
4. **User:** remember the username. It must match `username` in `flake.nix` (default `jill`).
5. Install, reboot. You get a text login. That's expected.

## 2. Get this repo onto the machine

Log in, then connect to the network (Wi-Fi: `nmtui`).

```sh
# from GitHub (if you pushed it there):
nix-shell -p git --run "git clone https://github.com/<you>/nixos ~/nixos"

# or from the zip on a USB stick:
sudo mkdir -p /mnt/usb && sudo mount /dev/sdX1 /mnt/usb    # `lsblk` shows the right sdX1
nix-shell -p unzip --run "unzip /mnt/usb/nixos-config.zip -d ~" && mv ~/nixos-config ~/nixos
```

**The repo must live at `~/nixos`.** The live-edited Neovim and Hyprland configs point there.

## 3. Make it yours (5 small edits)

```sh
cd ~/nixos
cp /etc/nixos/hardware-configuration.nix hosts/desktop/     # your disks, replaces the placeholder
grep stateVersion /etc/nixos/configuration.nix              # note this value
nano /etc/nixos/configuration.nix                           # see your timezone/keyboard choices
```

| File | What to change |
|---|---|
| `flake.nix` | `username` if yours isn't `jill` |
| `hosts/desktop/configuration.nix` | `system.stateVersion` = the value from `/etc/nixos/configuration.nix` |
| `modules/base.nix` | `time.timeZone`, `i18n.defaultLocale`, `console.keyMap` |
| `home/default.nix` | git `user.name` / `user.email` |
| `home/hypr/hyprland.lua` | `kb_layout` (e.g. `"de"`) |

## 4. First build

Flakes only see files that git tracks, so add everything first:

```sh
cd ~/nixos
nix-shell -p git --run "git init -q 2>/dev/null; git add -A"
sudo NIX_CONFIG="experimental-features = nix-command flakes" \
  nixos-rebuild boot --flake ~/nixos#desktop
reboot
```

The first build downloads a lot (NVIDIA driver, Hyprland, fonts); give it some minutes.
`boot` (instead of `switch`) makes the new system active on the next reboot, which is the safe
way to switch bootloader and display stack in one go.

**After the reboot:**
- The **GRUB menu** shows NixOS and *Windows Boot Manager*. If your firmware still boots straight
  into Windows, put "NixOS-boot" first in the UEFI boot order (BIOS setup).
- If Windows is missing from GRUB, run `rebuild` once more; os-prober sometimes needs a second run.
- **tuigreet** asks for your password and starts Hyprland. Press `SUPER + Return` for a terminal.

## 5. Daily use

```sh
rebuild          # apply changes:  sudo nixos-rebuild switch --flake ~/nixos#desktop
rebuild-test     # try changes without making them the boot default
nix-update       # update package versions (flake.lock), then `rebuild`
nix-clean        # delete old generations (also runs weekly by itself)
```

- **Commit after every working change** (`git add -A && git commit -m ...`). Your history is your
  safety net; `flake.lock` pins exact versions, commit it too.
- **Something broke?** Reboot and choose an older generation in GRUB, or `sudo nixos-rebuild switch --rollback`.
- **Find packages/options:** <https://search.nixos.org/packages> and <https://search.nixos.org/options>
  (pick channel 26.11). Home Manager options: <https://home-manager-options.extranix.com> (release-26.11).
- **Try a program without installing:** `nix shell nixpkgs#htop`.
- **Add a program:** put it in `home.packages` in `home/default.nix`, then `rebuild`.

### Edited live (no rebuild needed)
- `home/nvim/lua/**` – restart nvim to apply
- `home/hypr/hyprland.lua` – Hyprland reloads on save. Check for errors with `hyprctl configerrors`.

Everything else needs `rebuild`.

## 6. Keybinds

Hyprland (`SUPER` = Windows key), full list at the top of `home/hypr/hyprland.lua`:

| Keys | Action |
|---|---|
| `SUPER + Return` | terminal (foot) |
| `SUPER + d` | launcher (fuzzel) |
| `SUPER + q` | close window |
| `SUPER + h/j/k/l` | focus left/down/up/right |
| `SUPER + SHIFT + h/j/k/l` | move window |
| `SUPER + CTRL + h/j/k/l` | resize |
| `SUPER + 1..9` / `+ SHIFT` | go to / send to workspace |
| `SUPER + f` / `m` | fullscreen / maximize |
| `SUPER + space` | float toggle |
| `SUPER + s` | scratchpad |
| `SUPER + v` | clipboard history |
| `SUPER + Escape` | lock |
| `Print` | screenshot region to clipboard |
| `SUPER + SHIFT + e` | log out |

Caps Lock is remapped to Escape. tmux prefix is `Ctrl-a` (`|` and `-` split, `hjkl` move).
zsh uses vi keys; `Ctrl-r` fuzzy history, `Ctrl-t` fuzzy file, `z <dir>` jumps.

Neovim (leader = space): `<leader>ff` files, `<leader>fg` grep, `-` file browser (oil), `gd`
definition, `K` hover, `<leader>ca` code action, `<leader>rn` rename. Press space and wait to see
all bindings (which-key).

## 7. Neovim notes

- Plugins come from Nix (`home/neovim.nix` → `plugins`). To add one, find its name under
  `vimPlugins` on search.nixos.org, add it, `rebuild`, then configure it in `home/nvim/lua/config/plugins.lua`.
- Language servers come from Nix (`extraPackages`), **not Mason** (Mason's downloaded binaries
  don't run on NixOS). Project-specific ones (like R's `languageserver`) come from the project's dev shell.
- Want to use your existing config? Put its Lua modules into `home/nvim/lua/` and require them
  from `home/nvim/init.lua`. A lazy.nvim-based config also works if you prefer it.

## 8. Development projects

The base system only provides the plumbing: Docker, direnv, nix-ld. Each project brings its own
toolchain, pinned in its own `flake.nix`, so projects never conflict.

```sh
mkdir -p ~/code/myproject && cd ~/code/myproject
nix flake init -t ~/nixos#research     # Python (uv) + R + Snakemake
git init && git add -A
direnv allow                            # from now on `cd` here loads the tools
uv init && uv add pandas               # Python packages via uv
```

R packages go into the `rPackages` list in the project's `flake.nix`.

**Docker with the GPU:**
```sh
docker run --rm --device nvidia.com/gpu=all nvidia/cuda:12.6.0-base-ubuntu24.04 nvidia-smi
```
(log out and back in once after the first build so the `docker` group applies)

**Prebuilt binaries** (pip wheels, conda, downloaded tools) work thanks to `nix-ld`. If one
complains about a missing `.so`, add the library to `programs.nix-ld.libraries` in `modules/dev-base.nix`.

## Troubleshooting

| Problem | Fix |
|---|---|
| `error: ... does not exist` / file ignored | `git add` the new file; flakes only see tracked files |
| Black screen after login | switch to a TTY with `CTRL+ALT+F2`, log in, check `journalctl --user -b -u wayland-wm@*` |
| Hyprland config error banner | `hyprctl configerrors` |
| Clock wrong in Windows/Linux | `time.hardwareClockInLocalTime` is already set; reboot both once |
| `/boot` full | lower `configurationLimit` in `modules/boot.nix`, `nix-clean`, `rebuild` |
| Old "Linux Boot Manager" entry still in the firmware menu | left over from the installer's systemd-boot; harmless, just keep NixOS-boot first |
