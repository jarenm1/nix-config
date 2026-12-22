{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, copyDesktopItems
, makeDesktopItem
, makeWrapper
, glib
, bashInteractive
, nushell
, coreutils
, wayland
, libxkbcommon
, libGL
, libglvnd
, vulkan-loader
, libx11
, libxcursor
, libxi
, libxrandr
, libxcb
, pipewire
, linux-pam
, webkitgtk_4_1
, fontconfig
, freetype
, glib-networking
}:

let
  version = "1.0.1";
  icons = lib.mapAttrs (size: hash: fetchurl {
    url = "https://raw.githubusercontent.com/stencil-hq/tern/v${version}/app/tern/assets/icon/png/tern-${size}.png";
    inherit hash;
  }) {
    "16" = "sha256-6xmsp2IKL4PnWf8up4mIes47lspFKGTAtmsmYnWXNpk=";
    "32" = "sha256-iQ7u3v8MEeL3vcOh03J8F6Bq6XNVWTJZY+29CGsZHPQ=";
    "48" = "sha256-CHxkYdCCXn1QaTK9OGIwVjBol1XoZvsBR0kLwcYr1ns=";
    "64" = "sha256-jBNS7Wq308D1xiVM3bAS81lrFqKtVMFEhL1w4w5tEiQ=";
    "128" = "sha256-lEa+dZLwvxnW+p4ShHXK6PO9VJTl61HPebYA0U3hSyI=";
    "256" = "sha256-3fF8i/KpGAO5A5gTHZ9SnDK571HKN3h1DVjqThQuLso=";
    "512" = "sha256-vTXF31CyMA9br2yNALaonrxTClJWZBXXdPZwXt+3Cp8=";
    "1024" = "sha256-ervMwvptcJ6FWQuRTiUyUXKlG7xtPWJxmQ8fCW/bnzU=";
  };
  runtimeLibs = [
    stdenv.cc.cc.lib
    wayland
    libxkbcommon
    libGL
    libglvnd
    vulkan-loader
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
    pipewire
    linux-pam
    webkitgtk_4_1
    fontconfig
    freetype
  ];
in
stdenv.mkDerivation {
  pname = "tern";
  inherit version;

  src = fetchurl {
    url = "https://dl.stencil.so/builds/tern/20261220-234644-5803524/Tern-${version}-linux-x86_64.tar.gz";
    hash = "sha256-qfRVenGzHYBBJRl0kqe/fIhLm3tZ7EF+lfrjcYFf23E=";
  };

  nativeBuildInputs = [ autoPatchelfHook copyDesktopItems makeWrapper ];
  buildInputs = runtimeLibs;
  appendRunpaths = [ (lib.makeLibraryPath runtimeLibs) ];

  desktopItems = [
    (makeDesktopItem {
      name = "tern";
      desktopName = "Tern";
      comment = "A multiplexing terminal";
      exec = "tern %F";
      icon = "tern";
      terminal = false;
      categories = [ "System" "TerminalEmulator" ];
      startupWMClass = "tern";
      keywords = [ "terminal" "multiplexer" "shell" ];
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 tern "$out/bin/tern"
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (size: icon:
      ''install -Dm644 ${icon} "$out/share/icons/hicolor/${size}x${size}/apps/tern.png"''
    ) icons)}
    install -Dm644 -t "$out/share/doc/tern" LICENSE THIRD-PARTY-NOTICES.txt
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/tern \
      --prefix PATH : ${lib.makeBinPath [ glib bashInteractive nushell coreutils ]} \
      --prefix GIO_EXTRA_MODULES : ${glib-networking}/lib/gio/modules \
      --suffix PATH : "/etc/profiles/per-user/current/bin:/run/current-system/sw/bin:/run/wrappers/bin"
  '';
  meta = {
    description = "A multiplexing terminal";
    homepage = "https://stencil.so/tern";
    mainProgram = "tern";
    platforms = [ "x86_64-linux" ];
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
