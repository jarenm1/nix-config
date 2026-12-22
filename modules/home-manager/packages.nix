{ inputs, config, pkgs, ... }:
let
  cfg = config.jaren.home;

  mkElectronWaylandPackage =
    { name, package, executable }:
    pkgs.symlinkJoin {
      inherit name;
      paths = [ package ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/${executable}" \
          --set NIXOS_OZONE_WL 1 \
          --set ELECTRON_OZONE_PLATFORM_HINT wayland \
          --add-flags "--enable-features=UseOzonePlatform,WaylandWindowDecorations,WebRTCPipeWireCapturer" \
          --add-flags "--ozone-platform=wayland"
      '';
    };

  # Discord 1.0.168 from the nixpkgs-discord input (flake.nix). The 1.0.171 patch path did not launch.
  discordPinned = (import inputs.nixpkgs-discord { inherit (pkgs.stdenv.hostPlatform) system; config.allowUnfree = true; }).discord;
  discordExecutable = "Discord";
  discordWayland = mkElectronWaylandPackage {
    name = "discord-wayland";
    package = discordPinned;
    executable = discordExecutable;
  };
  vesktopWayland = mkElectronWaylandPackage {
    name = "vesktop-wayland";
    package = pkgs.vesktop;
    executable = "vesktop";
  };
  slackWayland = mkElectronWaylandPackage {
    name = "slack-wayland";
    package = pkgs.slack;
    executable = "slack";
  };
  masterCodex = pkgs.master.codex;
in
{
  home.packages = [
    pkgs.neovim
    pkgs.firefox
    pkgs.google-chrome
    pkgs.wofi
    pkgs.ripgrep
    pkgs.ghostty
    pkgs.nixd
    pkgs.hyprpaper
    pkgs.hyprcursor
    pkgs.cmake
    pkgs.just
    vesktopWayland
    slackWayland
    pkgs.hyprshot
    pkgs.grim
    pkgs.kdePackages.dolphin
    pkgs.remmina
    pkgs.gh
    pkgs.gitkraken
    pkgs.awscli2
    pkgs.playerctl
    pkgs.wayland
    pkgs.wayland-protocols
    pkgs.xwayland
    pkgs.libxkbcommon
    pkgs.helix
    pkgs.vulkan-loader
    pkgs.wgsl-analyzer
    pkgs.htop
    pkgs.acpi
    pkgs.mangohud
    pkgs.prismlauncher
    pkgs.spotify
    pkgs.wl-clipboard-rs
    pkgs.jujutsu
    pkgs.opencode
    pkgs.claude-code
    pkgs.antigravity-cli
    pkgs.herdr
    (pkgs.t3code.override { codex = masterCodex; })
    pkgs.unzip
    pkgs.gcc
    pkgs.clang-tools
    pkgs.ocaml
    pkgs.dune_3
    pkgs.opam
    pkgs.ocamlPackages.findlib
    pkgs.ocamlPackages.ocaml-lsp
    pkgs.ocamlPackages.ocamlformat
    pkgs.ocamlPackages.utop
    pkgs.md-tui
    pkgs.uv
    pkgs.python3
    pkgs.python3Packages.huggingface-hub # `hf` CLI
    pkgs.google-colab-cli # `colab` CLI
    pkgs.libreoffice
    pkgs.fastfetch
    pkgs.zathura
    pkgs.basedpyright
    pkgs.obs-studio
    masterCodex
    (pkgs.codex-acp.override { codex = masterCodex; })
    pkgs.antigravity-acp
    pkgs.piper
    pkgs.pavucontrol
    pkgs.v4l-utils
    pkgs.guvcview
    pkgs.master.ani-cli
    pkgs.mpv
    discordWayland
    pkgs.eza
    pkgs.yazi
    pkgs.ruff
    pkgs.blender
    pkgs.krita
    pkgs.code-cursor
    pkgs.cargo
    pkgs.obsidian
    (import ../../pkgs/omp.nix { inherit inputs pkgs; })
    pkgs.tern
    inputs.rose-pine-hyprcursor.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.canvas-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
  ] ++ cfg.extraPackages;

  xdg.configFile."tern/plugins/github".source = pkgs.applyPatches {
    name = "tern-github-pr-links";
    src = "${inputs.tern-github}/plugin";
    patches = [ ../../pkgs/tern-github-pr-links.patch ];
  };
}
