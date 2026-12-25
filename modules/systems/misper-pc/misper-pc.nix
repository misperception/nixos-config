{
  inputs,
  self,
  ...
}: {
  # NixOS configuration
  flake.nixosConfigurations.misper-pc = inputs.nixpkgs.lib.nixosSystem rec {
    system = "x86_64-linux";
    modules = [
      self.nixosModules.customOptions
      self.nixosModules.misper-pc
      self.nixosModules.homeManager
      inputs.catppuccin.nixosModules.catppuccin
      {
        nixpkgs.overlays = [
          (final: prev: {
            floorp = inputs.floorp.packages.${system}.default;
            catppuccin-wallpapers = inputs.catppuccin-wallpapers.packages.${system}.default.override {
              flavors = ["mocha"];
            };
          })
        ];
      }
    ];
  };

  # Configuration module
  flake.nixosModules.misper-pc = {
    config,
    pkgs,
    ...
  }: let
    makeDrive = root: {
      device = "/dev/disk/by-uuid/${root}";
      fsType = "ext4";
    };
  in {
    imports = [
      ./hardware-configuration.nix
    ];

    nixpkgs.config.permittedInsecurePackages = ["clion-2026.2.4.1"];
    home-manager.users.misper = self.homeModules.misper-pc;

    fileSystems = {
      # 1TB HDD @ /run/media/misper/data
      "/run/media/misper/data" = makeDrive "a6ecceb0-3a59-4057-bef3-863453470607";
      # 128 SDD @ /run/media/misper/games
      "/run/media/misper/games" = makeDrive "076e290f-f281-4f77-a44a-a1f9b259d1b4";
    };
    misper = {
      base = {
        appimage = true;
        enableExternalCaches = true;
        firstVersion = "24.05";
        flatpak = true;
        fonts = with pkgs; [
          nerd-fonts.jetbrains-mono
          noto-fonts-cjk-sans
          liberation_ttf
          cantarell-fonts
        ];
        garbageCollection = true;
        hostname = "misper-pc";
        zsh = true;
      };
      boot = {
        ly.enable = true;
        plymouth = {
          enable = true;
          blahaj.enable = true;
        };
      };
      connection = {
        mdns.enable = true;
        printing = {
          enable = true;
          drivers = [pkgs.hplipWithPlugin];
        };
      };
      desktop = {
        enable = true;
        xwayland = true;
        gnome = {
          enable = true;
          extensions = with pkgs.gnomeExtensions; [
            appindicator # System tray icons
            system-monitor # Resource usage
            removable-drive-menu
            user-themes
          ];
          minimal = true;
          enableKittySupport = true;
          nautilus.preview = true;
        };
        sway = {
          enable = true;
          package = pkgs.swayfx;
        };
      };
      gaming.steam.enable = true;
      hardware.graphics.nvidia = {
        enable = true;
        enable32Bit = true;
        driver = config.boot.kernelPackages.nvidiaPackages.legacy_580;
      };
      keyboard = {
        layoutVariant = "altgr-intl";
        ime = true;
        qmk = {
          enable = true;
          via = true;
        };
      };
      lix.enable = true;
      virtualization = {
        podman = {
          enable = true;
          autoPrune = true;
          alias = true;
        };
        virt-manager.enable = true;
      };
      upgrades.enable = true;
    };

    boot.extraModulePackages = [config.boot.kernelPackages.nvidiaPackages.legacy_580];

    catppuccin = {
      enable = true;
      autoEnable = true;
      flavor = "mocha";
      accent = "mauve";
    };

    users.users.misper = {
      isNormalUser = true;
      extraGroups = ["wheel" "input"];
    };
  };
}
