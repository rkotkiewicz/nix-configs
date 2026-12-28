# This is your home-manager configuration file
# Use this to configure your home environment (it replaces ~/.config/nixpkgs/home.nix)

{
  inputs,
  pkgs,
  ...
}:
{
  # You can import other home-manager modules here
  imports = [
    # If you want to use home-manager modules from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModule

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix
    ./firefox.nix
    ./texlive.nix
    ./opencode.nix

    inputs.plasma-manager.homeModules.plasma-manager
    ./plasma.nix
  ];

  home = {
    username = "radek";
    homeDirectory = "/home/radek";
  };

  # Add stuff for your user as you see fit:
  # programs.neovim.enable = true;
  home.packages = with pkgs; [
    gradle
    vial
    chromium
    neovim
    smplayer
    mpv
    zoom-us
    libreoffice-qt
    lutris
    faugus-launcher
    fastfetch
    ncdu
    intellij-idea
    krusader
    wget
    libva-utils
    upscayl
    heroic
    phoronix-test-suite
    protonup-qt
    bottles
    python3
    calibre
    discord
    burpsuite
    kdePackages.ark
    kdePackages.yakuake
    kdePackages.kate
    kdePackages.powerdevil
    tlrc
    p7zip
    # Temporarily disabled: deluge has pname "deluge-gtk" but metadata name
    # "deluge", failing pythonMetadataCheckPhase; re-enable after nixpkgs update.
    # deluge
    comma
    easyeffects
    solo2-cli
    # Temporarily disabled: platformio-core pins marshmallow 3.26.1, which
    # needs flit_core<4 while nixpkgs has 4.2.0; re-enable after nixpkgs update.
    # esphome
    go-hass-agent
    claude-code
    lmstudio
    rustdesk
    ddrescue
    testdisk
    ntfs3g
    deadnix
    fd
    nixd
    nixfmt
  ];
  #
  #  systemd.user.services.go-hass-agent = {
  #    enabled = false;
  #    Unit = {
  #      Description = "Go Home Assistant Agent";
  #      After = [ "network-online.target" "graphical-session.target" ];
  #    };
  #    Service = {
  #      ExecStart = "${pkgs.go-hass-agent}/bin/go-hass-agent-amd64 run";
  #      Restart = "on-failure";
  #    };
  #    Install = {
  #      WantedBy = [ "graphical-session.target" ];
  #    };
  #
  #    serviceConfig = {
  #      Restart = "on-failure";
  #      RestartSec = "5s";
  #      TimeoutStopSec = "5s";
  #    };
  #  };

  programs.git = {
    enable = true;
    signing.format = null;
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "22.11";
}
