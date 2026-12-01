<div align="center">

# ❄️ Isaribi

**My daily drive NixOS configuration, powered by flakes.**

![NixOS](https://img.shields.io/badge/NixOS-Flakes-5277C3?style=for-the-badge&logo=nixos&logoColor=white)
![Wayland](https://img.shields.io/badge/Wayland-niri-FFBC00?style=for-the-badge&logo=wayland&logoColor=black)
![Nix](https://img.shields.io/badge/Nix-100%25-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white)

</div>

---

## ✨ What's inside

- **Channel:** `nixos-unstable`
- **Compositor:** [niri](https://github.com/niri-wm/niri), a scrollable-tiling Wayland compositor, wrapped and configured declaratively with [nix-wrapper-modules](https://github.com/nix-community/nix-wrapper-modules)
- **Shell:** [Noctalia](https://github.com/noctalia-dev/noctalia) (its settings live in `modules/features/noctalia.json`)
- **File manager:** Nautilus
- **Extra desktop:** Budgie, enabled through `modules/features/budgie.nix`
- **Graphics:** NVIDIA + Intel hybrid laptop (PRIME sync, open kernel module)
- **Gaming:** Steam, GameMode, gamescope and MangoHud
- **Experimental variant:** `myMachineIridium`, the same system plus Hyprland and the Iridium dotfiles
- **Everything declarative:** one flake, split into small modules you can read in a couple of minutes

## 📁 Structure

```
.
├── flake.nix                  # Entry point
├── flake.lock                 # Pinned inputs
└── modules/
    ├── parts.nix              # Flake wiring
    ├── features/              # One file per feature
    │   ├── budgie.nix
    │   ├── cetch.nix
    │   ├── niri.nix
    │   ├── noctalia.nix
    │   └── noctalia.json
    └── hosts/
        └── my-machine/        # Machine-specific config
            ├── default.nix        # Defines the `myMachine` host
            ├── configuration.nix  # System configuration
            ├── hardware.nix       # Disks, kernel modules, NVIDIA
            └── iridium.nix        # Defines the `myMachineIridium` test variant
```

## 🚀 Usage

Clone the repo:

```bash
git clone git@github.com:AndromedaVH/Isaribi.git ~/myNixOS
cd ~/myNixOS
```

Rebuild the system. The flake output is called `myMachine` (defined in `modules/hosts/my-machine/default.nix`); it is not the same as the machine's hostname:

```bash
sudo nixos-rebuild switch --flake .#myMachine
```

Try the Hyprland variant without making it the default:

```bash
sudo nixos-rebuild test --flake .#myMachineIridium
```

Update all inputs, or only nixpkgs:

```bash
nix flake update
nix flake update nixpkgs
```

> [!NOTE]
> Flakes only see files that git knows about. If you create a new `.nix` file, run `git add` on it before rebuilding.

> [!WARNING]
> Keep `system.stateVersion` at the release you originally installed with. It is not the NixOS version: the version you run is decided by `flake.lock`.

## 🖥️ Using it on another machine

`modules/hosts/my-machine/hardware.nix` is specific to my hardware, and it is a flake-parts module (it defines `flake.nixosModules.myMachineHardware`), so the output of `nixos-generate-config` can't simply replace it. Instead:

1. Generate your hardware config into a temporary file:

   ```bash
   nixos-generate-config --show-hardware-config > /tmp/hardware-configuration.nix
   ```

2. Copy the relevant parts (`boot.*`, `fileSystems`, `swapDevices`, ...) into `hardware.nix`, keeping the module wrapper.
3. Adjust or remove the `hardware.nvidia` block. The PRIME bus IDs are specific to my laptop; you can find yours with `lspci`.
4. In `configuration.nix`, change the user (`flauros`), hostname, time zone and locale, and review the machine-specific bits such as the RAPL power-limit service and the `smartd` device.

## 📸 Screenshots

<!-- Add your screenshots here, for example:
![Desktop](./screenshots/desktop.png)
-->

*Coming soon.*

## 🙏 Credits

- [niri](https://github.com/niri-wm/niri) by YaLTeR
- [Noctalia](https://github.com/noctalia-dev/noctalia)
- [nix-wrapper-modules](https://github.com/nix-community/nix-wrapper-modules) by BirdeeHub
- [flake-parts](https://github.com/hercules-ci/flake-parts) and [import-tree](https://github.com/denful/import-tree)
- [cetch](https://github.com/willcannotcode/cetch) by willcannotcode
- [Iridium dotfiles](https://github.com/sarodscommits/IridumShell-IridiumDots-BETA) by sarodscommits, used in the Hyprland variant
- The NixOS community ❤️

---

<div align="center">

*Declarative, reproducible, and probably over-engineered.*

</div>
