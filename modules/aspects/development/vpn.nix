{
  den.aspects.development.tunnelblick = {
    darwin.homebrew.casks = ["tunnelblick"];
    darwin.system.defaults.dock.persistent-apps = [
      "/Applications/Tunnelblick.app"
    ];

    homeManager = {config, ...}: {
      sops.secrets = {
        mobiTunnelblick = {
          path = "${config.home.homeDirectory}/.config/tunnelblick/mobi.ovpn";
          mode = "0400";
        };
      };
    };
  };

  den.aspects.development.sstp = {
    darwin.homebrew.masApps = {
      "SSTP Connect" = 1543667909;
    };
    darwin.system.defaults.dock.persistent-apps = [
      "/Applications/SSTP Connect.app"
    ];
    homeManager = {config, ...}: {
      sops.secrets = {
        mobiVpn = {
          path = "${config.home.homeDirectory}/.config/sstp/mobi.vpn";
          mode = "0400";
        };
      };
    };
  };

  den.aspects.development.openfortivpn = {user, ...}: {
    darwin = {pkgs, ...}: let
      openfortivpn = "${pkgs.openfortivpn}/bin/openfortivpn";
    in {
      environment.etc."openfortivpn/alif.conf".text = ''
        host = gate.alif.uz
        port = 5443
        saml-login = 8020
      '';

      security.sudo.extraConfig = ''
        ${user.name} ALL=(root) NOPASSWD: ${openfortivpn} -c /etc/openfortivpn/alif.conf
      '';

      environment.systemPackages = [
        (pkgs.writeShellScriptBin "work-vpn" ''
          (sleep 2; /usr/bin/open "https://gate.alif.uz:5443/remote/saml/start?redirect=1") &
          exec /usr/bin/sudo -n ${openfortivpn} -c /etc/openfortivpn/alif.conf
        '')
      ];
    };
  };
}
