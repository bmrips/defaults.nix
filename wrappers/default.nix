{
  dlib,
  inputs,
  lib,
  ...
}:

{
  imports = [ "${inputs.wrappers}/parts.nix" ];

  flake.wrappers = lib.mapAttrs' (path: _type: {
    name = lib.removeSuffix ".nix" path;
    value = { pkgs, wlib, ... }: {
      _module.args = {
        inherit dlib;
        # NOTE: Use `_module.args` since nix-wrapper-modules can not yet
        # distinguish final/prev pkgs instances. See:
        # https://github.com/nix-community/nix-wrapper-modules/issues/629
        final = lib.mkDefault pkgs;
        prev = lib.mkDefault pkgs;
      };
      imports = [
        wlib.modules.default
        (./modules + "/${path}")
      ];
    };
  }) (builtins.readDir ./modules);

  flake.overlays.default = lib.composeExtensions inputs.self.overlays.pkgsLib (
    final: prev:
    let
      wrappers = builtins.mapAttrs (
        _: w:
        w.wrap {
          # NOTE: Use `_module.args` since nix-wrapper-modules can not yet
          # distinguish final/prev pkgs instances. See:
          # https://github.com/nix-community/nix-wrapper-modules/issues/629
          _module.args = { inherit final prev; };
          pkgs = final;
        }
      ) inputs.self.wrappers;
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

  perSystem = { lib, pkgs, ... }: {
    # Wire the wrappers manually since their full potential is only unlocked
    # through the overlay.
    wrappers.control_type = "build";
    packages = lib.intersectAttrs inputs.self.wrappers pkgs.wrappers;
  };
}
