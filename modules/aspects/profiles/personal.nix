{
  inputs,
  den,
  ...
}: {
  den.aspects.profiles.personal = {
    includes = with den.aspects; [
      # global packages
      packages.homebrew
      packages.system

      # secret management
      secrets.sops
      secrets.bitwarden

      # editors
      editors.emacs
      editors.blender

      # chat
      chat.telegram
      chat.discord
      chat.element

      # development environment
      development.bat
      development.bruno
      development.btop
      development.direnv
      development.eza
      development.git
      development.jetbrains-toolbox
      development.kitty
      development.nix
      development.nur
      development.orbstack
      development.redis
      development.ssh
      development.tmux
      development.utm
      development.wakatime
      development.zsh

      # www
      www.floorp
      # desktop
      desktop.darwin
      desktop.omniwm
      desktop.keyboard
      desktop.fonts
      desktop.better-display
      desktop.macs-fan-control
      desktop.vlc

      # llm
      llm.claude
    ];
  };
}
