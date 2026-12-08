{ config, ... }: {
  sops = {
    defaultSopsFile = ../../secrets.yaml;

    age = {
      sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      keyFile = "/var/lib/sops-nix/key.txt";
      generateKey = true;
    };

    secrets."tokens/services/lm-studio/opencode" = {
      owner = "reboot";
    };
    secrets."tokens/services/forgejo/opencode-pat" = {
      owner = "reboot";
    };
    secrets."tokens/cloud/github/read-only" = {
      owner = "reboot";
    };
    secrets."tokens/services/opencode/server-password" = { };

    templates."opencode-web.env" = {
      owner = "reboot";
      path = "/run/secrets/opencode-web.env";
      content = ''
        OPENCODE_SERVER_USERNAME=reboot
        OPENCODE_SERVER_PASSWORD=${config.sops.placeholder."tokens/services/opencode/server-password"}
      '';
    };
  };

  homebrew = {
    casks = [
      # Dev
      "utm"
      "lm-studio"
      "antigravity-cli"
      "opencode-desktop"

      # Coms
      "zoom"
      "vesktop"
			"signal"

      # Object creation
      "freecad"
      "orcaslicer"
      "blender"

      # Games
      "prismlauncher"

      # Media & Streaming
      "iina"
      "obs"
      "spotify"
      "vlc"

      # Remote
      "parsec"
      "rustdesk"

      # Notes & Util
      "macpacker"
      "macusb"
      "obsidian"
      "textream"
    ];

    brews = [
      "ani-cli"
      "exiftool"
      "ffmpeg"
      "ghidra"
      "opencode"
    ];
  };
}
