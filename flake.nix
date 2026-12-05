{
  description = "Main flake for all workstations managed by Reboot/Fitz.";

  # Enable the community cachix to build less stuff
  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://pwndbg.cachix.org"
      "http://custom-odin-nixos.tail90c5.ts.net:5000"
    ];

    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "pwndbg.cachix.org-1:HhtIpP7j73SnuzLgobqqa8LVTng5Qi36sQtNt79cD3k="
      "custom-odin-nixos.tail90c5.ts.net:4HayvfsG++iTVCjRk4OtrrKwvLJhwFpKE84RrKOCej4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flatpaks.url = "github:gmodena/nix-flatpak/?ref=latest";

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur.url = "github:nix-community/NUR";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixGL = {
      url = "github:nix-community/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pwndbg = {
      url = "github:pwndbg/pwndbg";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs-xr.url = "github:nix-community/nixpkgs-xr";

    distro-grub-themes.url = "github:AdisonCavani/distro-grub-themes";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mattpocock-skills = {
      url = "github:mattpocock/skills/72188b29f453b07d5759c56e303e1542cb1cea92";
      flake = false;
    };

    anthropic-skills = {
      url = "github:anthropics/skills/c82f95bc9d46711013adb11f692bcd915f559ce0";
      flake = false;
    };

    builderio-skills = {
      url = "github:BuilderIO/skills/d5f5b84927772e670ec500ed0f3210c25b422243";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-stable,
      home-manager,
      flatpaks,
      rust-overlay,
      nur,
      chaotic,
      aagl,
      nixGL,
      disko,
      pwndbg,
      nix-index-database,
      nixpkgs-xr,
      distro-grub-themes,
      sops-nix,
      nix-darwin,
      mattpocock-skills,
      anthropic-skills,
      builderio-skills
    }:
    let
      forAllSystems = function:
        nixpkgs.lib.genAttrs [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ] (system: function nixpkgs.legacyPackages.${system});
    in
    {
      nixosConfigurations = import ./nixos {
        inherit
          nixpkgs
          nixpkgs-stable
          home-manager
          flatpaks
          rust-overlay
          nur
          chaotic
          aagl
          nixGL
          disko
          pwndbg
          nix-index-database
          nixpkgs-xr
          distro-grub-themes
          sops-nix
          mattpocock-skills
          anthropic-skills
          builderio-skills
          ;
      };

      # For *nix systems that are not NixOS or macOS
      homeConfigurations = import ./home-manager.nix {
        inherit
          nixpkgs
          nixpkgs-stable
          home-manager
          flatpaks
          rust-overlay
          nur
          chaotic
          aagl
          nixGL
          pwndbg
          nix-index-database
          nixpkgs-xr
          sops-nix
          mattpocock-skills
          anthropic-skills
          builderio-skills
          ;
      };

      darwinConfigurations = import ./darwin {
        inherit
          nix-darwin
          nixpkgs
          nixpkgs-stable
          home-manager
          rust-overlay
          pwndbg
          nix-index-database
          sops-nix
          mattpocock-skills
          anthropic-skills
          builderio-skills
          ;
      };

      # Because declarative secrets tracking is annoying w/o devshell...
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          # imports all files ending in .asc/.gpg
          sopsPGPKeyDirs = [
            "${toString ./.}/keys/hosts"
            "${toString ./.}/keys/users"
          ];

          sopsAgeKeyDirs = [
            "/etc/ssh/ssh_host_ed25519_key.pub"
          ];

          # adds the customized sops to the path
          nativeBuildInputs = [
            (pkgs.callPackage sops-nix { }).sops-import-keys-hook
          ] ++ (with pkgs; [
            nixd
            nil
          ]) ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ # Makes updating mac configs a lot easier
            (nix-darwin.packages.${pkgs.stdenv.hostPlatform.system}.darwin-rebuild or nix-darwin.packages.${pkgs.stdenv.hostPlatform.system}.default)
          ];
        };
      });
    };
}
