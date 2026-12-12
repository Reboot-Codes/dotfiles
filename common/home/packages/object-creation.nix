{ pkgs, pkgs-stable, ... }: let
  unstable = with pkgs; [
    fritzing
    qmk
    mission-planner
    solvespace
    # rpi-imager
    usbimager
    weylus
    librecad
    (lib.hiPrio super-slicer-latest)
    prusa-slicer
    # bambu-studio
		openrocket
		calculix-ccx
    kicad
    cloudcompare
    meshlab

    # TODO: Remove once 2.4.0(-beta) is pushed to nixpkgs?
    ((orca-slicer.override {
      glew = glew.override { enableEGL = false; };
    }).overrideAttrs (oldAttrs: {
      nativeBuildInputs = (oldAttrs.nativeBuildInputs or []) ++ [ pkgs.makeWrapper ];
      postInstall = (oldAttrs.postInstall or "") + ''
        wrapProgram $out/bin/orca-slicer \
          --set GDK_BACKEND "x11"
      '';
    }))

    (lib.hiPrio freecad)
    openscad
  ];

  stable = with pkgs-stable; [
    # Object creation
    # brlcad
  ];
in {
  packages = unstable ++ stable;
}
