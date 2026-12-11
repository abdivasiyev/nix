{
  den.aspects.overlays.omniwm = {
    os.nixpkgs.overlays = [
      (self: super: {
        # nixpkgs 26.11 ships 0.8.0; 0.9.0 moves the config to Luau.
        omniwm = super.omniwm.overrideAttrs (_: rec {
          version = "0.9.0";
          src = super.fetchurl {
            url = "https://github.com/OmniNull/OmniWM/releases/download/v${version}/OmniWM-v${version}.zip";
            hash = "sha256-yASw8mAXBvRs58Ue3xcy1Kjh4R0INDnNnsOZqyqCkVc=";
          };
        });
      })
    ];
  };
}
