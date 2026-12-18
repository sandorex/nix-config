{ config, lib, pkgs, ... }:

{
  options.my.gaming = {
    enable = lib.mkEnableOption "Enable gaming support (steam and stuff)";
    shader_cache = {
      size = lib.mkOption {
        default = 10;
        type = lib.types.int;
        description = "Explicitly set size of shader cache in gigabytes";
      };

      path = lib.mkOption {
        default = null;
        type = with lib.types; nullOr path;
        description = "Explicitly set location of shader cache (usually defaults to $XDG_CACHE_HOME/mesa_shader_cache)";
      };
    };
  };

  config = lib.mkIf config.my.gaming.enable {
    programs.steam.enable = true;
    environment.systemPackages = with pkgs; [
      mangohud
    ];

    my.dotfiles.enabled = with config.my.dotfiles.configs; [
      # add mangohud config
      mangohud
    ];

    security.rtkit.enable = true;

    # autoload ntsync on boot for proper proton experience
    boot.initrd.kernelModules = [ "ntsync" ];

    # set MESA shader cache env vars
    environment.variables = {
      MESA_SHADER_CACHE_MAX_SIZE = "${toString config.my.gaming.shader_cache.size}G";
    } // lib.optionalAttrs (config.my.gaming.shader_cache.path != null) {
      MESA_SHADER_CACHE_DIR = config.my.gaming.shader_cache.path;
    };

    my.flatpak.install = [
      "com.usebottles.bottles"                        # general purpose proton/wine launcher
      "com.heroicgameslauncher.hgl"                   # GOG/Epic games launcher
      "net.davidotek.pupgui2"                         # proton-qt, manging proton versions

      # TODO idk which version is needed for bottles and hgl
      # NOTE must be full version or the automatic install will fail with multiple choices
      "runtime/org.freedesktop.Platform.VulkanLayer.MangoHud/x86_64/26.08" # mangohud for flatpak
    ];
  };
}
