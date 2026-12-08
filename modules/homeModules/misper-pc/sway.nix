{inputs, ...}: {
  flake.homeModules.misper-pc = {
    imports = [inputs.catppuccin-swayfx.homeModules.default];
    catppuccin-swayfx = {
      enable = true;
      swayfx.displays = {
        DP-1 = {
          mode = "1920x1080@200.000Hz";
          adaptive_sync = "on";
          render_bit_depth = "10";
        };
      };
    };
  };
}
