{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  name = "mocp-dev";

  # Build toolchain (the repo ships configure.in, so we need autotools).
  nativeBuildInputs = with pkgs; [
    gcc
    gnumake
    autoconf
    automake
    libtool
    pkg-config
    gettext   # provides AM_ICONV and other m4 macros
  ];

  buildInputs = with pkgs; [
    # Core required libraries.
    db        # BerkeleyDB (libdb) for the tags cache
    popt      # command line parsing
    ncurses   # interface
    alsa-lib  # ALSA output driver

    # Optional but commonly built output drivers / helpers.
    libjack2          # JACK output
    libsamplerate     # resampling
    file              # libmagic (file type detection)
    curl              # internet streams
    libiconv

    # A selection of decoders so the player is actually useful.
    ffmpeg            # covers many formats
    libvorbis libogg  # Ogg Vorbis
    flac              # FLAC
    libmad libid3tag  # MP3
    libsndfile        # WAV/AIFF/...
    speex
    wavpack
  ];

  # MOC's configure adds -Werror-ish strictness; keep it lenient for old code.
  hardeningDisable = [ "format" ];

  # gettext ships iconv.m4 (needed for AM_ICONV) under share/gettext/m4,
  # which is not on the default ACLOCAL_PATH.
  shellHook = ''
    export ACLOCAL_PATH="${pkgs.gettext}/share/gettext/m4:$ACLOCAL_PATH"
  '';
}
