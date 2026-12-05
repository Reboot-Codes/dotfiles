{ pkgs, pkgs-stable, ... }:
let
  unstable = with pkgs; [
    # Dev
    vscode
    vscodium-fhs
    (lib.hiPrio zed-editor)
    (lib.hiPrio vscodium)
    starship
    nil
    kdePackages.kate
    openldap
    openssl
    pinentry-curses
    gcc_multi
    cmake
    jdk17
    # jdk8
    deno
    gh
    act
    forgejo-cli
    lazygit
    zsh
    git
    godot_4
    android-studio
    androidStudioPackages.canary
    android-tools
    (python313.withPackages (ps: [
      ps.rpyc
      ps.tkinter
      # Anthropic document skills (docx, pdf, pptx, xlsx)
      ps.pypdf
      ps.pdfplumber
      ps.reportlab
      ps.pytesseract
      ps.pdf2image
      ps.python-docx
      ps.python-pptx
      ps.openpyxl
      ps.pillow
      ps.defusedxml
      ps.lxml
    ]))
    poppler-utils
    qpdf
    tesseract
    nodejs
    filezilla
    powershell
    fzf
    x11docker
    arduino
    arduino-ide
    screen
    pandoc
    qemu
    wimlib
    scrcpy
    (lib.hiPrio kdePackages.qttools)
    d-spy
    kdePackages.yakuake
    (lib.hiPrio eclipses.eclipse-java)
    eclipses.eclipse-cpp
    eclipses.eclipse-embedcpp
    insomnia
    glade
    pods
    forge-sparks
    nixd
    crc
    qtcreator
    # kdePackages.full
    vrc-get
    alcom
    sops
    rops
		antigravity-ide
		antigravity-cli
		jq

    # MCP servers
    github-mcp-server
    forgejo-mcp
    mcp-nixos
    mcp-language-server
    mcp-server-fetch
    playwright-mcp
  ];

  stable = with pkgs-stable; [
    # Dev
    (symlinkJoin {
      name = "idea";
      paths = [ jetbrains.idea ];
      buildInputs = [ makeWrapper ];

      # stuff to make MC modding work.
      postBuild = ''
        wrapProgram $out/bin/idea \
        --prefix LD_LIBRARY_PATH : "${
          lib.makeLibraryPath [
            libpulseaudio
            libGL
            glfw
            openal
            stdenv.cc.cc.lib
          ]
        }"
      '';
    })

    # vagrant
    renpy
    unityhub
  ];
in
{
  packages = unstable ++ stable;
}
