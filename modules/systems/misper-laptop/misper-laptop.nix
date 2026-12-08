{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.misper-laptop = inputs.nixpkgs.lib.nixosSystem rec {
    system = "x86_64-linux";
    modules = [
      self.nixosModules.customOptions
      self.nixosModules.misper-laptop
      self.nixosModules.homeManager
      inputs.catppuccin.nixosModules.catppuccin
      {
        nixpkgs.overlays = [
          (final: prev: {
            catppuccin-wallpapers = inputs.catppuccin-wallpapers.packages.${system}.default.override {
              flavors = ["mocha"];
            };
          })
        ];
      }
    ];
  };

  flake.nixosModules.misper-laptop = {pkgs, ...}: {
    imports = [
      ./hardware-configuration.nix
    ];

    home-manager.users.misper = self.homeModules.misper-laptop;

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
        hostname = "misper-laptop";
        zsh = true;
      };
      boot = {
        gdm.enable = true;
        plymouth = {
          enable = true;
        };
      };
      connection = {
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
            blur-my-shell
            dash2dock-lite
            lockscreen-extension
            removable-drive-menu
            system-monitor # Resource usage
            user-themes
          ];
          minimal = true;
          enableKittySupport = true;
          nautilus.preview = true;
        };
      };
      hardware = {
        battery.enable = true;
        graphics.intel.enable = true;
      };
      keyboard = {
        layoutVariant = "altgr-intl";
        ime = true;
      };
      virtualization = {
        podman = {
          enable = true;
          alias = true;
          autoPrune = true;
        };
        virt-manager.enable = true;
      };
      upgrades.enable = true;
    };

    catppuccin = {
      enable = true;
      autoEnable = true;
      flavor = "mocha";
      accent = "mauve";
    };

    # Add man-pages for UNIX/POSIX programming reference
    environment.systemPackages = with pkgs; [man-pages man-pages-posix];

    users.users.misper = {
      isNormalUser = true;
      extraGroups = ["wheel" "input"];
    };

    services.fwupd.enable = true;
  };
}
