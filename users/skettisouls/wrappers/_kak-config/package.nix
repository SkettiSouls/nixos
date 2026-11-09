{
  lib,
  fetchFromGitHub,
  kakoune,
  kakounePlugins,
  kakoune-unwrapped,
  symlinkJoin,
}:
let
  prev = kakoune.override {
    plugins = with kakounePlugins; [ ];

    # TODO: Remove once kakoune has a new release
    kakoune = kakoune-unwrapped.overrideAttrs {
      version = "2026.10.30";
      src = fetchFromGitHub {
        repo = "kakoune";
        owner = "mawww";
        rev = "4d4ee86c2d039c2a5f29f109e7e59105d2073046";
        hash = "sha256-pPnm0F4VKUwtFdmXZbYBYR/DQHiw71GXnvld+hAqH44=";
      };
    };
  };
in symlinkJoin {
  inherit (prev) name paths nativeBuildInputs;

  postBuild = ''
    cp -r ${lib.cleanSource "${./.}"} "$out/config"
    cp "$out/bin/kak" "$out/bin/kak-imperative"
    wrapProgram "$out/bin/kak" --set KAKOUNE_CONFIG_DIR "$out/config"
  '';

  meta.mainProgram = "kak";
}
