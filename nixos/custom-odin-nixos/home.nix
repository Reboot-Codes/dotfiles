# Home-Manager Module by Reboot-Codes on 2024-08-02
{ config, pkgs, pkgs-stable, ...}: {
  home-manager = {
    users."reboot" = {
      # TODO: Configure syncthing

      home = {
        stateVersion = "23.11";
        username = "reboot";
        homeDirectory = "/home/reboot";

        file.".local/bin/rotatrix-nixos-compat.sh" = {
          executable = true;
          force = true;
          text = ''
            #!/usr/bin/env bash
            set -euo pipefail

            # Patch Rotatrix's FreeCAD and Blender OpenAxis addons so Target.app matches
            # NixOS's 15-character /proc/<pid>/comm wrapper names (.FreeCAD-wrappe / .blender-wrappe).
            patch_addons() {
              local file

              shopt -s nullglob
              for file in "$HOME/.local/share/FreeCAD"/*/Mod/rotatrix_freecad/rotatrix_freecad/openaxis_handler.py; do
                if grep -q 'app="FreeCAD"' "$file"; then
                  sed -i 's/app="FreeCAD"/app=".FreeCAD-wrappe"/g' "$file"
                fi
              done

              for file in "$HOME/.config/blender"/*/extensions/user_default/rotatrix_blender/openaxis_handler.py; do
                if grep -q 'app="Blender"' "$file"; then
                  sed -i 's/app="Blender"/app=".blender-wrappe"/g' "$file"
                fi
              done
              shopt -u nullglob
            }

            patch_addons

            if [[ "''${1:-}" == "--patch-only" ]]; then
              exit 0
            fi

            exec /home/reboot/AppImages/rotatrix.appimage "$@"
          '';
        };
      };
    };
  };
}
