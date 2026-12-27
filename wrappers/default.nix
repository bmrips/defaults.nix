{
  dlib,
  inputs,
  lib,
  ...
}:

let
  overlayModule =
    { config, lib, ... }:
    {
      # NOTE: Add options for distinguishing `final/prev` pkgs instances. This
      # is required for overlays and not supported yet. See:
      # https://github.com/nix-community/nix-wrapper-modules/issues/629

      imports = [ (lib.mkAliasOptionModule [ "final" ] [ "pkgs" ]) ];

      options.prev = lib.mkOption {
        description = "The `final` package set in an overlay.";
        default = config.pkgs;
        defaultText = "config.pkgs";
        type = lib.types.pkgs;
      };

      config._module.args = { inherit (config) final prev; };
    };
in
{
  imports = [ "${inputs.wrappers}/parts.nix" ];

  flake.wrappers = lib.mapAttrs' (path: _type: {
    name = lib.removeSuffix ".nix" path;
    value = { wlib, ... }: {
      _module.args = { inherit dlib; };
      imports = [
        wlib.modules.default
        overlayModule
        (./modules + "/${path}")
      ];
    };
  }) (builtins.readDir ./modules);

  flake.overlays.default = lib.composeExtensions inputs.self.overlays.pkgsLib (
    final: prev:
    let
      wrappers = lib.mapAttrs (_: w: w.wrap { inherit final prev; }) inputs.self.wrappers;
    in
    {
      inherit wrappers;
      defaults =
        prev.defaults or { }
        // prev.lib.removeAttrs wrappers [
          # These wrappers don't set any defaults.
          "git"
          "selene"
        ];
    }
  );

  perSystem = { pkgs, ... }: {
    # Wire the wrappers manually since their full potential is only unlocked
    # through the overlay.
    wrappers.control_type = "build";
    packages = lib.intersectAttrs inputs.self.wrappers pkgs.wrappers;
  };
}
