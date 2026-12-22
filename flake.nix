{
  description = "NixOS configuration for box, desktop, and laptop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";
    # Discord 1.0.168. Current nixpkgs ships 1.0.171, whose Nix layout fails to find discord_utils and discord_desktop_core (black window).
    nixpkgs-discord.url = "github:NixOS/nixpkgs/696ee06af2f89383208bc455c165ed59f45ea9a9";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rose-pine-hyprcursor = {
      url = "github:ndom91/rose-pine-hyprcursor";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    canvas-cli = {
      url = "github:jarenm1/canvas-cli";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    oh-my-pi = {
      url = "github:can1357/oh-my-pi";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tern-github = {
      url = "github:semihalev/tern-github/cc72d36bbe31e2c7bd6090d648a384de6894144b";
      flake = false;
    };
    niri = {
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };
    # Production Delta services (modules/nixos/orthyra-delta.nix). The local clone's git store, pinned by
    # flake.lock to one revision of main; it does not follow nixpkgs, so builds match what orthyra's CI checks.
    orthyra.url = "git+file:///home/jaren/orthyra?ref=main";
  };

  outputs = inputs@{ flake-parts, nixpkgs, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = builtins.filter
        (path: nixpkgs.lib.hasSuffix ".mod.nix" (toString path))
        (nixpkgs.lib.filesystem.listFilesRecursive ./modules);
    };
}
