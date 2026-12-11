{den, ...}: {
  den.aspects.desktop.omniwm = {
    includes = [
      den.aspects.overlays.omniwm
    ];

    # Hand window management to OmniWM: macOS tiling, Stage Manager and the
    # trackpad swipes it would fight over are turned off.
    darwin.system.defaults = {
      # "Displays have separate Spaces"; OmniWM pauses without it.
      spaces.spans-displays = false;

      WindowManager = {
        GloballyEnabled = false;
        EnableTilingByEdgeDrag = false;
        EnableTopTilingByEdgeDrag = false;
        EnableTilingOptionAccelerator = false;
        EnableTiledWindowMargins = false;
        EnableStandardClickToShowDesktop = false;
      };

      dock = {
        showMissionControlGestureEnabled = false;
        showAppExposeGestureEnabled = false;
      };

      trackpad = {
        TrackpadThreeFingerHorizSwipeGesture = 0;
        TrackpadThreeFingerVertSwipeGesture = 0;
        TrackpadFourFingerHorizSwipeGesture = 0;
        TrackpadFourFingerVertSwipeGesture = 0;
      };
    };

    homeManager = {
      # programs.omniwm.settings writes the settings.toml that 0.9.0 no longer reads.
      programs.omniwm.enable = true;

      # Read-only store copies: OmniWM's Settings window cannot save over them,
      # so settings change here and apply on switch.
      xdg.configFile = {
        "omniwm/settings.luau".source = ./settings.luau;
        "omniwm/init.luau".source = ./init.luau;
        "omniwm/shell/shell.luau".source = ./shell.luau;
      };
    };
  };
}
