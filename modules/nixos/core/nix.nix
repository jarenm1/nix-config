{ ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.builders-use-substitutes = true;
  # Bounded builds: a big C++ build with cores=0 ran 24 compilers at ~0.5 GB each and exhausted RAM and swap.
  # At most 2 derivations at once, 6 cores each, and the daemon's builds are capped below total RAM so a build
  # fails (and can be retried smaller) instead of pushing the desktop and Delta production into swap.
  nix.settings.max-jobs = 2;
  nix.settings.cores = 6;
  systemd.services.nix-daemon.serviceConfig = {
    MemoryHigh = "10G";
    MemoryMax = "12G";
    MemorySwapMax = "1G";
  };
  nix.settings.min-free = 5 * 1024 * 1024 * 1024;
  nix.settings.max-free = 20 * 1024 * 1024 * 1024;
  nix.settings.trusted-users = [ "jaren" ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };
}
