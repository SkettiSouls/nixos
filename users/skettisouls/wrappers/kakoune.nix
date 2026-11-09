{ config, ... }:
{
  flake.users.skettisouls = config.flake.lib.perSystem
    ({ pkgs, ... }:
    {
      wrappers.kakoune = pkgs.callPackage ./_kak-config/package.nix {};
    });
}
