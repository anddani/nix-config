<h1 align="center">
   <br>
      Nix Flake
   <br>
</h1>

NixOS, nix-darwin and Home-Manager configuration for my machines.

| Flake output | Host | System |
| --- | --- | --- |
| `nixosConfigurations.desktop` | [hosts/desktop](hosts/desktop/) | NixOS desktop (niri) |
| `nixosConfigurations.t480` | [hosts/t480](hosts/t480/) | NixOS headless media server (ThinkPad T480) |
| `darwinConfigurations.mac` | [hosts/macbook](hosts/macbook/) | macOS (nix-darwin, Apple Silicon) |

# 🗃️ Overview

## 📚 Layout

-   [flake.nix](flake.nix) base of the configuration
-   [hosts](hosts) 🌳 per-host configurations that contain machine specific configurations
    - [desktop](hosts/desktop/) 🖥️ Desktop specific configuration (NixOS)
    - [t480](hosts/t480/) 📺 ThinkPad T480 media server (NixOS, Jellyfin + *arr apps via [nixarr](https://github.com/nix-media-server/nixarr))
    - [macbook](hosts/macbook/) 💻 MacBook specific configuration (nix-darwin)
-   [modules](modules) 🍱 modularized configurations
    -   [common](modules/common/) nixpkgs overlays shared by NixOS and nix-darwin
    -   [nixos](modules/nixos/) ⚙️ NixOS system configuration
    -   [darwin](modules/darwin/) 🍎 nix-darwin system configuration
    -   [home](modules/home/) 🏠 my [Home-Manager](https://github.com/nix-community/home-manager) config
        -   [common](modules/home/common/) shared across all machines (shell, git, editors, terminal tools)
        -   [linux](modules/home/linux/) desktop-only (niri, noctalia, Wayland tooling, GUI apps)
        -   [darwin](modules/home/darwin/) macOS-only extras
-   [dotfiles](dotfiles/) 📝 plain config files (helix, zed, zellij, ghostty, wezterm) linked into `~/.config` by Home-Manager
-   [pkgs](pkgs/) 📦 custom package definitions
-   [wallpapers](wallpapers/) 🌄 wallpapers collection

## NixOS

```sh
# 1. Copy the hardware configuration from the NixOS installation and track it
#    (flakes only see files known to git).
cp /etc/nixos/hardware-configuration.nix hosts/${HOST}/hardware-configuration.nix
git add hosts/${HOST}/hardware-configuration.nix

# 2. Build and switch. HOST is `desktop` or `t480`.
sudo nixos-rebuild switch --flake .#${HOST}
```

### desktop

mpd reads music from `~/Music`, so create it if it doesn't exist:

```sh
mkdir -p ~/Music
```

## macOS (nix-darwin + home-manager)

The Mac is managed declaratively with [nix-darwin](https://github.com/nix-darwin/nix-darwin)
and [home-manager](https://github.com/nix-community/home-manager). GUI apps are installed as
Homebrew casks driven by [nix-homebrew](https://github.com/zhaofengli/nix-homebrew).

```sh
# 1. Install Nix (Determinate installer — flakes enabled by default).
#    Open a NEW terminal afterwards so the daemon is on PATH.
curl -fsSL https://install.determinate.systems/nix | sh -s -- install

# 2. Bootstrap nix-darwin (darwin-rebuild doesn't exist yet, so run it via nix).
sudo nix run github:nix-darwin/nix-darwin/master#darwin-rebuild -- \
    switch --flake ~/git/nix-config#mac
#    If it complains that /etc/zshrc (or /etc/bashrc) already exists:
#      sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin
#    then re-run the command. The first run also installs Homebrew + casks.

# 3. Apply changes on every subsequent edit.
sudo darwin-rebuild switch --flake ~/git/nix-config#mac

# 4. Set fish as the login shell (one-time). The rebuild registers fish in
#    /etc/shells via `environment.shells`, so chsh will accept it.
chsh -s /run/current-system/sw/bin/fish
#    Open a new terminal afterwards. fish is configured in modules/home/common/shell.nix.
```

