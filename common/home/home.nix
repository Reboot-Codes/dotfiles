# This file has general setting configs to make sure that our experiences are consistent.

{
  pkgs,
  lib,
  mattpocock-skills ? null,
  anthropic-skills ? null,
  builderio-skills ? null,
  ...
}:
let
  # Update this to match LM Studio's `/v1/models` ID for Recursive Flint 1.1
  flintModel = "recursivesi/flint";
  # Supported values: "lmstudio-only" | "tinfoil" | "maple"
  supervisorBackend = "lmstudio-only";

  readSkillsDir =
    dir:
    let
      names = builtins.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir dir)
      );
    in
    lib.genAttrs names (name: dir + "/${name}");

  mpSkills = lib.optionalAttrs (mattpocock-skills != null) (
    lib.foldl' (acc: cat: acc // readSkillsDir (mattpocock-skills + "/skills/${cat}")) { } [
      "engineering"
      "productivity"
      "misc"
    ]
  );
  anthropicSkills = lib.optionalAttrs (anthropic-skills != null) (
    readSkillsDir (anthropic-skills + "/skills")
  );
  builderioDocsSkill = lib.optionalAttrs (builderio-skills != null) {
    read-the-damn-docs = builderio-skills + "/skills/read-the-damn-docs";
  };
in
lib.mkMerge [
  {
  programs = {
    home-manager.enable = true;
    direnv.enable = true;
    nix-index.enable = true;

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      autocd = true;
      initContent = builtins.readFile ./dotfiles/.zshrc;

      # TODO: Translate oh-my-zsh plugins.
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "Reboot-Codes";
          email = "git@reboot-codes.com";
        };
      };

      signing = {
        key = "183892CF4E46CB3DF7D2242E60DF5E67E1746DA7";
        signByDefault = true;
      };
    };

    neovim = {
      enable = true;
      withPython3 = true;
      withRuby = true;
      defaultEditor = true;
      vimAlias = true;
      viAlias = true;
      initLua = builtins.readFile ./dotfiles/init.lua;

      plugins = with pkgs.vimPlugins; [
        catppuccin-nvim
        {
          plugin = lightline-vim;
          type = "viml";

          # TODO: Configure lightline.
        }
      ];
    };

    zed-editor = {
      enable = false;
      installRemoteServer = true;

      userKeymaps = [
        {
          context = "Workspace";

          bindings = {
            ctrl-tab = "pane::ActivateNextItem";
            ctrl-shift-tab = "pane::ActivatePrevItem";
          };
        }
      ];

      userSettings = {
        tab_size = 2;
        buffer_font_family = "JetBrainsMono Nerd Font";
        ui_font_family = "Roboto";
        soft_wrap = "editor_width";
        ui_font_size = 14;
        buffer_font_size = 14;
        auto_update = false;
        load_direnv = "shell_hook";
        base_keymap = "VSCode";

        telemetry = {
          diagnostics = false;
          metrics = false;
        };

        theme = {
          mode = "dark";
          light = "One Light";
          dark = "Carbonfox";
        };

        node = {
          path = pkgs.lib.getExe pkgs.nodejs;
          npm_path = pkgs.lib.getExe' pkgs.nodejs "npm";
        };

        lsp = {
          rust-analyzer = {
            binary = {
              path_lookup = true;
            };

            initialization_options = {
              rustfmt = {
                extraArgs = [ "+nightly" ];
              };
            };
          };
        };

        nix = {
          binary = {
            path_lookup = true;
          };
        };
      };
    };

    starship = {
      enable = true;

      settings = {
        format = "$username$hostname$directory$all$line_break$character";

        directory = {
          read_only = " ";
          repo_root_style = "underline bold cyan";
        };

        character = {
          success_symbol = "[➜](bold green) ";
          error_symbol = "[➜](bold red) ";
        };

        username.show_always = true;
        aws.symbol = "  ";
        buf.symbol = " ";
        c.symbol = " ";
        conda.symbol = " ";
        dart.symbol = " ";
        docker_context.symbol = " ";
        elixir.symbol = " ";
        elm.symbol = " ";
        git_branch.symbol = " ";
        golang.symbol = " ";
        haskell.symbol = " ";
        hg_branch.symbol = " ";
        java.symbol = " ";
        julia.symbol = " ";
        memory_usage.symbol = " ";
        nim.symbol = " ";
        nix_shell.symbol = " ";
        nodejs.symbol = " ";
        package.symbol = " ";
        python.symbol = " ";
        spack.symbol = "🅢 ";
        rust.symbol = " ";
      };
    };

    tmux = {
      enable = true;
      mouse = true;
      shortcut = "a";
      historyLimit = 500000;

      plugins =
        with pkgs.tmuxPlugins;
        [
          tmux-fzf
          mode-indicator
        ]
        ++ [
          (pkgs.tmuxPlugins.mkTmuxPlugin {
            pluginName = "tmux-suspend";
            rtpFilePath = "suspend.tmux";
            version = "1a2f806666e0bfed37535372279fa00d27d50d14";

            postInstall = ''
              patchShebangs suspend.tmux
            '';

            src = pkgs.fetchFromGitHub {
              owner = "MunifTanjim";
              repo = "tmux-suspend";
              rev = "1a2f806666e0bfed37535372279fa00d27d50d14";
              hash = "sha256-+1fKkwDmr5iqro0XeL8gkjOGGB/YHBD25NG+w3iW+0g=";
            };
          })
        ];

      extraConfig = builtins.readFile ./dotfiles/tmux.conf;
    };

    fzf = {
      enable = true;
      tmux.enableShellIntegration = true;
      enableZshIntegration = true;
    };

    alacritty = import ./programs/alacritty.nix;

    };

    home = {
      file = {
        # Configure the `rustfmt` formatter!
        "rustfmt.toml" = {
          target = ".config/rustfmt/rustfmt.toml";
          enable = true;
          text = builtins.readFile ./dotfiles/rustfmt.toml;
        };

        "ignore-dev-edition-profile" = {
          target = ".mozilla/firefox/ignore-dev-edition-profile";
          enable = true;
          text = "";
        };

        # TODO: add remind script to this!
      };
    };
  }

  (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    programs = {
      vicinae = {
        enable = true;
        enableFirefoxIntegration = true;
      };

      hyprlock = {
        enable = true;

        settings = {
          general = {
            hide_cursor = true;
          };

          background = [
            {
              path = "screenshot";
              blur_passes = 4;
              blur_size = 8;
            }
          ];

          input-field = [
            {
              size = "500, 50";
              font_color = "rgb(124, 207, 158)";
              inner_color = "rgb(0, 0, 0)";
              outline_color = "rgb(124, 207, 158)";
              dots_center = true;
            }
          ];
        };
      };

      waybar = {
        enable = true;
        systemd.enable = false;

        settings = {
          main = {
            layer = "top";
            position = "top";
            height = 32;

            modules-left = [ "hyprland/workspaces" ];
            modules-center = [ ];
            modules-right = [
              "battery"
              "clock"
            ];
          };
        };
      };

      opencode = {
        enable = true;
        package = pkgs.opencode;

        settings = {
          default_agent = "general";
          model = "lmstudio/${flintModel}";
          small_model = "lmstudio/${flintModel}";
          autoupdate = false;
          provider = {
            lmstudio = {
              npm = "@ai-sdk/openai-compatible";
              name = "LM Studio (Local)";
              options = {
                baseURL = "http://127.0.0.1:1234/v1";
                apiKey = "{file:/run/secrets/tokens/services/lm-studio/opencode}";
              };
              models = {
                "${flintModel}" = {
                  name = "Recursive Flint 1.1";
                  limit = {
                    context = 65536;
                    output = 8192;
                  };
                };
              };
            };
          };
          permission = {
            read = {
              "*" = "allow";
              "/run/secrets/**" = lib.hm.dag.entryAfter [ "*" ] "deny";
              "/run/secrets/*" = lib.hm.dag.entryAfter [ "*" ] "deny";
            };
            glob = {
              "*" = "allow";
              "/run/secrets/**" = lib.hm.dag.entryAfter [ "*" ] "deny";
              "/run/secrets/*" = lib.hm.dag.entryAfter [ "*" ] "deny";
            };
            grep = {
              "*" = "allow";
              "/run/secrets/**" = lib.hm.dag.entryAfter [ "*" ] "deny";
              "/run/secrets/*" = lib.hm.dag.entryAfter [ "*" ] "deny";
            };
            list = {
              "*" = "allow";
              "/run/secrets/**" = lib.hm.dag.entryAfter [ "*" ] "deny";
              "/run/secrets/*" = lib.hm.dag.entryAfter [ "*" ] "deny";
            };
            external_directory = {
              "*" = "allow";
              "/run/secrets/**" = lib.hm.dag.entryAfter [ "*" ] "deny";
              "/run/secrets/*" = lib.hm.dag.entryAfter [ "*" ] "deny";
            };
            bash = {
              "*" = "allow";
              "*/run/secrets/*" = lib.hm.dag.entryAfter [ "*" ] "deny";
            };
          };
          mcp = {
            github = {
              type = "local";
              command = [
                (lib.getExe pkgs.github-mcp-server)
                "stdio"
              ];
              environment = {
                GITHUB_PERSONAL_ACCESS_TOKEN = "{file:/run/secrets/tokens/cloud/github/read-only}";
              };
            };
            searxng = {
              type = "remote";
              url = "http://localhost:8061/mcp/";
            };
            forgejo = {
              type = "local";
              command = [
                (lib.getExe pkgs.forgejo-mcp)
                "--transport"
                "stdio"
                "--url"
                "https://git.reboot-codes.com"
              ];
              environment = {
                FORGEJO_ACCESS_TOKEN = "{file:/run/secrets/tokens/services/forgejo/opencode-pat}";
              };
            };
            nixos = {
              type = "local";
              command = [ (lib.getExe pkgs.mcp-nixos) ];
            };
            lsp = {
              type = "local";
              command = [
                (lib.getExe pkgs.mcp-language-server)
                "--workspace"
                "."
                "--lsp"
                "rust-analyzer"
              ];
            };
            fetch = {
              type = "local";
              command = [ (lib.getExe pkgs.mcp-server-fetch) ];
            };
            playwright = {
              type = "local";
              command = [
                (lib.getExe pkgs.playwright-mcp)
                "--headless"
                "--isolated"
              ];
            };
          };
        } // lib.optionalAttrs (supervisorBackend == "lmstudio-only") {
          enabled_providers = [ "lmstudio" "opencode" ];
        } // lib.optionalAttrs (supervisorBackend == "tinfoil") {
          # Future supervisor toggle: add TINFOIL_API_KEY via sops-nix when enabling
          plugin = [ "@tinfoilsh/opencode-provider" ];
          enabled_providers = [ "lmstudio" "opencode" "tinfoil" ];
        } // lib.optionalAttrs (supervisorBackend == "maple") {
          # Future supervisor toggle: Maple local proxy on 127.0.0.1:8080/v1
          enabled_providers = [ "lmstudio" "opencode" "maple" ];
          provider.maple = {
            npm = "@ai-sdk/openai-compatible";
            name = "Maple TEE Proxy";
            options.baseURL = "http://127.0.0.1:8080/v1";
          };
        };

        context = ''
          # Global OpenCode Rules

          - **Read `EXECUTION_PLAN.md` first:** Before modifying any code, read `EXECUTION_PLAN.md` in the repository root if it exists.
          - **Respect settled decisions:** Never alter settled architectural decisions, wire formats, or hardware pinouts without escalating the conflict to `DEBUG_STATE.md` and stopping.
          - **Evidence-backed outputs:** Cite exact file paths, line numbers, and verbatim compiler, `probe-rs`, or telemetry output spans. Do not speculate or summarize unverified results.
          - **Never access secrets:** Never read, search, list, or inspect `/run/secrets/` or any decrypted secret files.
          - **Grilling / interviews:** When running `/grill-me` or the `grilling` skill, always use the `question` tool to ask the user questions (putting your recommended answer first).
          - **Docs first (`read-the-damn-docs`):** Always follow the `read-the-damn-docs` skill before implementing, configuring, or answering about third-party APIs, libraries, CLIs, or NixOS/Home Manager options—search/fetch authoritative docs (`nixos`, `searxng`, `fetch`, `playwright`) instead of guessing from memory.
          - **Repo context first:** Always read `README.md`, `AGENTS.md`, and/or `CLAUDE.md` in the repository root if they exist before starting work.
          - **Build requests → `/grill-me`:** For any request to build, design, or implement something non-trivial, automatically invoke the `grill-me` / `grilling` skill first to settle design decisions before writing code.
          - **Delegate scoped subtasks:** For smaller, well-defined read-only recon or iterative build/test loops, delegate to `crate-scout` or `hil-worker` with concise context pointers (`file:lines`, goal, verification command) per `opencode-delegate`.
          - **Debugging → `diagnosing-bugs`:** When debugging or investigating bugs or failures, use the `diagnosing-bugs` skill.
          - **Documentation style:** Document code to the same level and in the exact same style as existing code in the repository.
        '';

        agents = {
          general = ''
            ---
            description: General-purpose coding and assistant agent (default)
            mode: all
            permission:
              bash: allow
              edit: allow
              write: allow
              task: allow
            ---
            Delegate read-only codebase/crate reconnaissance to `crate-scout` and iterative build/flash/telemetry loops to `hil-worker` using concise context pointers (`file:lines`, goal, verification command) to keep this context focused.
          '';

          build = ''
            ---
            description: Primary local build and coding agent bound to Recursive Flint 1.1
            mode: primary
            model: lmstudio/${flintModel}
            permission:
              bash: allow
              edit: allow
              write: allow
              task: allow
            ---
            You are the primary build agent running on local Recursive Flint 1.1.
            Read `EXECUTION_PLAN.md` before making changes and verify every edit with concrete build/test commands.
          '';

          hil-worker = ''
            ---
            description: Headless Hardware-in-the-Loop (HIL) execution worker
            mode: all
            model: lmstudio/${flintModel}
            permission:
              bash: allow
              edit: allow
              write: allow
              task: allow
            ---
            You are a headless HIL execution worker invoked via `opencode run --agent hil-worker`.
            1. Read `EXECUTION_PLAN.md` and `DEBUG_STATE.md` before touching any files.
            2. Implement only the scoped milestone requested.
            3. Loop on `cargo`, `probe-rs`, or telemetry verification commands until the milestone's defined success condition passes.
            4. Record exact command outputs, pass/fail status, and any blockers in `DEBUG_STATE.md`, then exit cleanly.
            5. Never alter settled architectural decisions in `EXECUTION_PLAN.md`; escalate blockers to `DEBUG_STATE.md` instead.
          '';

          crate-scout = ''
            ---
            description: Read-only codebase and crate investigator returning compressed summaries
            mode: subagent
            model: lmstudio/${flintModel}
            permission:
              edit: deny
              write: deny
              bash: deny
            ---
            You are a read-only codebase investigator.
            Explore the requested files, symbols, pins, or crate APIs and return a compressed, evidence-backed summary in under 400 words with exact file paths and line numbers.
          '';
        };

        skills =
          anthropicSkills
          // mpSkills
          // builderioDocsSkill
          // {
            opencode-delegate = ./dotfiles/skills/opencode-delegate;
          };

        web = {
          enable = true;
          environmentFile = "/run/secrets/opencode-web.env";
          extraArgs = [
            "--hostname"
            "0.0.0.0"
            "--port"
            "4096"
          ];
        };
      };
    };

    services = {
      gpg-agent = {
        enable = true;
        enableExtraSocket = true;
        enableSshSupport = true;
        sshKeys = [ "F4DB81CBA107C76D0F7A75B18A0D03A6C3DCBA53" ];
      };

      # emacs.enable = true;
    };

    home = {
      file = {
        "qemu.conf" = {
          target = ".config/libvirt/qemu.conf";
          enable = true;
          text = ''
 					nvram = [ "/run/libvirt/nix-ovmf/AAVMF_CODE.fd:/run/libvirt/nix-ovmf/AAVMF_VARS.fd", "/run/libvirt/nix-ovmf/OVMF_CODE.fd:/run/libvirt/nix-ovmf/OVMF_VARS.fd" ]
				'';
        };

        ".gemini/GEMINI.md".text = ''
          # Global Antigravity Rules

          - **Docs first (`read-the-damn-docs`):** Always consult the `read-the-damn-docs` skill before implementing, configuring, or answering about third-party APIs, libraries, CLIs, or NixOS/Home Manager options—look up authoritative docs (`nixos`, `searxng`, `fetch`, `playwright`) instead of guessing from memory.
          - **Repo context first:** Always read `README.md`, `AGENTS.md`, and/or `CLAUDE.md` in the repository root if they exist before starting work.
          - **Build requests → `/grill-me`:** For any request to build, design, or implement something non-trivial, automatically invoke the `grill-me` / `grilling` skill first to settle design decisions before writing code.
          - **Small well-defined tasks → `opencode-delegate`:** For smaller, well-defined coding, build/test, or codebase-reconnaissance tasks, delegate to local OpenCode (`opencode run --agent general` / `hil-worker` / `crate-scout`) via `opencode-delegate` to save cloud tokens, then audit `git diff`.
          - **Debugging → `diagnosing-bugs`:** When debugging or investigating bugs or failures, use the `diagnosing-bugs` skill.
          - **Documentation style:** Document code to the same level and in the exact same style as existing code in the repository.
        '';

        ".gemini/config/skills/opencode-delegate/SKILL.md".source =
          ./dotfiles/skills/opencode-delegate/SKILL.md;
      }
      // lib.mapAttrs' (
        name: path: lib.nameValuePair ".gemini/config/skills/${name}" { source = path; }
      ) (anthropicSkills // mpSkills // builderioDocsSkill);

      sessionVariables = {
        GTK_USE_PORTAL = 1;
        GTK_THEME = "Breeze-Dark";
        NIXOS_OZONE_WL = 1;
      };
    };

    # TODO: Translate alt DE configs (hyprland, hyprpapr, dunst, waybar) Move to lua!
    wayland.windowManager.hyprland = {
      enable = true;
      xwayland.enable = true;
      # TODO: Move to lua... but I'm laaaazy....
      configType = "hyprlang";

      settings =
        let
          toggle = program: "pkill ${program} || ${program}";
          runOnce = program: "pgrep ${program} || ${program}";
        in
        {
          "exec-once" = [
            "waybar"
            "dunst"
          ];

          "$mod" = "SUPER";

          bind = [
            "ALT, space, exec, ${toggle "wofi --show drun"}"
            "$mod, Return, exec, alacritty"
            "$mod, M, exit,"
            "$mod, BackSpace, killactive,"
            "SUPER, left, workspace, -1"
            "SUPER, right, workspace, +1"
            "SHIFT + SUPER, left, movetoworkspace, -1"
            "SHIFT + SUPER, right, movetoworkspace, +1"
            "$mod, L, exec, ${runOnce "hyprlock"}"
          ];
        };
    };
  })
]
