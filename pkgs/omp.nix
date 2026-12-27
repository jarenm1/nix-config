# omp for jaren (home-manager) and the `agent` account: one derivation, so both run the same build.
{ inputs, pkgs }:
inputs.oh-my-pi.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
  withWaylandScreencast = true;
}
