{ pkgs, pkgs-stable, ... }:
let
  unstable = with pkgs; [
    # Office (see stable)
    keepassxc
    libreoffice-qt
    onlyoffice-desktopeditors
    naps2
    hunspell
    hunspellDicts.en-us
    hunspellDicts.de-de
    hunspellDicts.es-mx
    kdePackages.kcalc
    obsidian
    emacs-gtk
    # comaps
    asciidoc-full-with-plugins
    diamond
    kdePackages.kclock
    kdePackages.kleopatra
    kdePackages.filelight
    gnome-decoder
    junction
    sigil
    kdePackages.marble
    # kdePackages.itinerary
    scribus
    upscayl
    collision
    paperwork
    simple-scan
    kana
    warp
    authenticator
    gnome-obfuscate
    curtail
    xournalpp
    (lib.hiPrio lmstudio)
    lmstudio-bionic

    # Translation
    # whisper-ctranslate2
    libretranslate
    morsel
  ];

  stable = with pkgs-stable; [
    # Office
    logseq
		kiwix
    kiwix-tools
    zim
    zim-tools
    zotero
		# openboard
    translatelocally
    translatelocally-models.uk-en-tiny
    translatelocally-models.tr-en-tiny
    translatelocally-models.sq-en-tiny
    translatelocally-models.sl-en-tiny
    translatelocally-models.pl-en-tiny
    translatelocally-models.nn-en-tiny
    translatelocally-models.nb-en-tiny
    translatelocally-models.mt-en-tiny
    translatelocally-models.mk-en-tiny
    translatelocally-models.is-en-tiny
    translatelocally-models.is-en-base
    translatelocally-models.fr-en-tiny
    translatelocally-models.et-en-tiny
    translatelocally-models.es-en-tiny
    translatelocally-models.en-pl-tiny
    translatelocally-models.en-fr-tiny
    translatelocally-models.en-et-tiny
    translatelocally-models.en-es-tiny
    translatelocally-models.en-de-tiny
    translatelocally-models.en-de-base
    translatelocally-models.en-cs-tiny
    translatelocally-models.en-cs-base
    translatelocally-models.en-bg-tiny
    translatelocally-models.el-en-tiny
    translatelocally-models.de-en-tiny
    translatelocally-models.de-en-base
    translatelocally-models.cs-en-tiny
    translatelocally-models.cs-en-base
    translatelocally-models.ca-en-tiny
    translatelocally-models.bg-en-tiny
    translatelocally-models.hbs-eng-tiny
  ];
in
{
  packages = unstable ++ stable;
}
