{
  dlib,
  inputs,
  lib,
  self,
  ...
}:

let
  overlayModule =
    {
      config,
      lib,
      options,
      ...
    }:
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

      options.setsDefaults = lib.mkOption {
        description = "Whether the wrappers sets any defaults.";
        readOnly = true;
        type = lib.types.bool;
        default = lib.any (name: config.${name} != options.${name}.default) [
          "addFlag"
          "aliases"
          "appendFlag"
          "argv0"
          "chdir"
          "env"
          "envDefault"
          "filesToExclude"
          "flags"
          "overrides"
          "passthru"
          "prefixContent"
          "prefixVar"
          "runShell"
          "runtimeLibs"
          "runtimePkgs"
          "suffixContent"
          "suffixVar"
          "unsetVar"
        ];
      };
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

  flake.lib.wrappers.mkOverlay =
    extraModules:
    lib.composeExtensions inputs.self.overlays.pkgsLib (
      final: prev:
      let
        inherit (prev) lib;
        wrappers = lib.mapAttrs (
          name: module:
          module.wrap {
            inherit final prev;
            imports = lib.toList (extraModules.${name} or [ ]);
          }
        ) inputs.self.wrappers;
      in
      {
        inherit wrappers;
        defaults = lib.filterAttrs (_: wrapper: wrapper.configuration.setsDefaults) wrappers;
      }
    );

  flake.overlays.default = self.lib.wrappers.mkOverlay { };

  perSystem = { pkgs, ... }: {
    # Wire the wrappers manually since their full potential is only unlocked
    # through the overlay.
    wrappers.control_type = "build";
    packages = lib.intersectAttrs inputs.self.wrappers pkgs.wrappers;
  };
}
