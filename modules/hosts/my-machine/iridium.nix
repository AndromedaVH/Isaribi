{ self, inputs, ... }: {

  # ─────────────────────────────────────────────────────────────
  # Variante de prueba: tu sistema actual + Hyprland/Quickshell
  # (IridiumShell-IridiumDots-BETA).
  #
  #   Compilar sin activar:  sudo nixos-rebuild build --flake ~/myNixOS#myMachineIridium
  #   Activar sin dejarla
  #   por defecto:           sudo nixos-rebuild test  --flake ~/myNixOS#myMachineIridium
  #
  # Tu sistema normal (myMachine) no se toca.
  # ─────────────────────────────────────────────────────────────

  flake.nixosModules.iridium = { config, lib, pkgs, ... }:
  let
    # Convierte nombres de paquete (strings, admite "a.b") en paquetes.
    # Si alguno no existe en tu nixpkgs, avisa al compilar y lo omite
    # en vez de romper todo el build.
    pick = names: lib.concatMap (n:
      let path = lib.splitString "." n; in
      if lib.hasAttrByPath path pkgs
      then [ (lib.getAttrFromPath path pkgs) ]
      else lib.warn "iridium: '${n}' no existe en nixpkgs, se omite" [ ]
    ) names;

    # Python que usan los scripts del shell (hypr/scripts y quickshell/scripts).
    pythonEnv = pkgs.python3.withPackages (ps:
      [ ps.evdev ps.pygobject3 ps.mutagen ps.pillow ps.py7zr ]
      ++ (if ps ? spotdl
          then [ ps.spotdl ]
          else lib.warn "iridium: ps.spotdl no existe, la descarga en línea del reproductor no va a funcionar" [ ])
    );
  in {

    # ── Sesión Hyprland ──────────────────────────────────────
    programs.hyprland.enable = true;
    services.gnome.gnome-keyring.enable = true;

    # ── Servicios y grupos que pedía el instalador de Arch ───
    hardware.i2c.enable = true;        # ddcutil (brillo de monitores externos)
    programs.ydotool.enable = true;
    users.users.flauros.extraGroups = [ "input" "i2c" "ydotool" ];

    # LACT (panel de gaming). Desactivado a propósito: no sé qué tan útil
    # es con tu GPU NVIDIA. Si quieres probarlo, descomenta y verifica que
    # la opción exista en tu nixpkgs.
    # services.lact.enable = true;

    # ── Variables que usan las dotfiles ──────────────────────
    # (se aplican al iniciar sesión por TTY)
    environment.sessionVariables = {
      # hyprland.lua línea 80: agente de polkit
      POLKIT_GNOME_AGENT =
        "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      # KeyboardLayoutServices.qml: reglas de teclado
      XKB_RULES_DIR = "${pkgs.xkeyboard_config}/share/X11/xkb/rules";
    };

    # ── Paquetes ─────────────────────────────────────────────
    environment.systemPackages =
      pick [
        "quickshell" "matugen" "awww" "yazi" "hyprsunset" "mpvpaper"
        "pamtester" "pywal16" "spotdl"
        "ddcutil" "i2c-tools" "lm_sensors" "pciutils"
        "wtype" "wf-recorder" "gpu-screen-recorder"
        "playerctl" "mpv" "ffmpeg" "imagemagick"
        "jq" "socat" "netcat-openbsd" "inotify-tools" "curl"
        "poppler-utils" "libarchive" "_7zz" "exiftool" "trash-cli"
        "zenity" "libnotify" "file" "xdg-utils" "xdg-user-dirs"
        "polkit_gnome" "bluez"
      ]
      # hiPrio: tu configuration.nix ya trae un python3 suelto; este gana
      # para que los scripts vean las librerías de arriba.
      ++ [ (lib.hiPrio pythonEnv) ];

    # ── Fuentes (las del AUR que existan en nixpkgs) ─────────
    fonts.packages = pick [
      "nerd-fonts.symbols-only"
      "material-symbols"
      "plus-jakarta-sans"
    ];
  };

  # ── La variante: tu sistema actual + este módulo ───────────
  flake.nixosConfigurations.myMachineIridium = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.myMachineConfiguration
      self.nixosModules.iridium
    ];
  };
}
