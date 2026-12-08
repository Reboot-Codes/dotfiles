{ pkgs, pkgs-stable, ... }:
let
  kdenlivePythonBase = pkgs.python3.override {
    packageOverrides = pyFinal: pyPrev:
      pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        torch = pyPrev.torch.override {
          triton = pyPrev.triton-no-cuda;
          rocmSupport = true;
          cudaSupport = false;
        };
      };
  };

  kdenlivePython = kdenlivePythonBase.withPackages (
    ps: with ps; [
      # Object tracking (SAM2)
      sam2
      opencv-python

      # Speech-to-Text (Whisper & SeamlessM4T)
      openai-whisper
      srt
      sentencepiece
      protobuf
      transformers
    ]
  );

  unstable = with pkgs; [
    # A/V/I (check stable)
    (symlinkJoin {
      name = "kdenlive";
      paths = [ kdePackages.kdenlive ];
      nativeBuildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/kdenlive \
          --prefix PATH : "${kdenlivePython}/bin"
      '';
      meta = kdePackages.kdenlive.meta;
    })
    glaxnimate
    audacity
    polyphone
    qsynth
    krita
		pixieditor
    libresprite
    vlc
    openutau
    obs-cli
    vital
    handbrake
    easyeffects
    imagemagickBig
    rnnoise
    rnnoise-plugin
    # cubicsdr
    amarok
    strawberry
    tauon
    kdePackages.elisa
    drawpile
    blender
    lunacy
    blockbench
    # fooyin
    furnace
    musescore
    muse-sounds-manager
    blanket
    qsstv
    inkscape-with-extensions
    gimp-with-plugins
    shortwave
    quodlibet-full
    # natron
    nuclear
    losslesscut-bin
    # sooperlooper
    fretboard
    livecaptions
    # pulseeffects-legacy
    polyphone
    # mandelbulber
  ];

  stable = with pkgs-stable; [
    (pkgs.wrapOBS {
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-multi-rtmp
        obs-mute-filter
        input-overlay
        obs-gstreamer
        waveform
        obs-3d-effect
        looking-glass-obs
        obs-vkcapture
        # obs-shaderfilter
        obs-source-record
        # obs-replay-source
        obs-freeze-filter
        obs-vintage-filter
        obs-composite-blur
        obs-command-source
        # obs-vertical-canvas
        # obs-move-transition
        obs-transition-table
        obs-3d-effect
        # obs-tuna
        obs-vaapi
        # obs-nvfbc
        obs-teleport
      ];
    })

    sdrpp
    gqrx
    lmms
    carla
  ];
in
{
  packages = unstable ++ stable;
}
