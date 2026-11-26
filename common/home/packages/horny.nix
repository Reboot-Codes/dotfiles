{ pkgs, pkgs-stable, ... }: let
  unstable = with pkgs; [
    # Horny
    cargo-mommy # TODO: Customize invocation properly.
    hydrus
  ];

  stable = with pkgs-stable; [
    intiface-central
  ];
in {
  packages = unstable ++ stable;
}
