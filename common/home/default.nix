{ hostConfig, pkgs, pkgs-stable, pwndbg, nix-index-database, nixpkgs-xr ? null, sops-nix ? null, lib, ... }: {
  home-manager = {
    backupFileExtension = ".bak";

    users."${hostConfig.username}" = {

      imports = [
        ./home.nix
        nix-index-database.homeModules.nix-index
        (./configs + "/${hostConfig.systemType}.nix")
      ] ++ lib.optional (sops-nix != null) sops-nix.homeManagerModules.sops;
    };
  };
}
