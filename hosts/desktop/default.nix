{ pkgs, ... }:
{
  imports = [
    ./hardware.nix
    # This machine is the Delta production host. Box shares the desktop profile and must not run these.
    ../../modules/nixos/orthyra-delta.nix
    ../../modules/nixos/orthyra-ci.nix
    ../../modules/nixos/agents.nix
  ];

  systemd.slices.user.sliceConfig.ManagedOOMSwap = "kill";

  home-manager.users.jaren.systemd.user.services.tern-remote = {
    Unit = {
      Description = "Tern remote sessions (jaren)";
      StartLimitIntervalSec = 60;
      StartLimitBurst = 10;
    };
    Service = {
      Type = "exec";
      ExecStart = "${pkgs.tern}/bin/tern remote serve --user --state-dir %h/.config/tern";
      Restart = "on-failure";
      RestartSec = 2;
      RestartPreventExitStatus = 2;
      # Keep the session daemon and its shells alive across service upgrades.
      KillMode = "process";
      TimeoutStopSec = 10;
    };
    Install.WantedBy = [ "default.target" ];
  };

  home-manager.users.jaren.jaren.home.extraPackages = with pkgs; [
    ardour
    blockbench
    surge-XT
    carla
    qpwgraph
    marimo
    dbeaver-bin
    cursor-cli
    zellij
    visualvm
  ];
}
