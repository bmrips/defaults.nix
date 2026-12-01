inputs:

{ lib, self, ... }:

{
  imports = [
    "${inputs.files}/flake-module.nix"
    "${inputs.make-shell}/flake-module.nix"
    "${inputs.pre-commit}/flake-module.nix"
    "${inputs.treefmt}/flake-module.nix"
    "${inputs.wrappers}/parts.nix"
    ./lib.nix
    ./wrappers
  ]
  ++ inputs.import-tree.leaves ./modules;

  flake.overlays.wrappers =
    final: prev:
    let
      wrappers = builtins.mapAttrs (
        _: w:
        w.wrap {
          # NOTE: Use `_module.args` since nix-wrapper-modules can not yet
          # distinguish self/super pkgs instances. See:
          # https://github.com/nix-community/nix-wrapper-modules/issues/629
          _module.args = { inherit final prev; };
          pkgs = final;
        }
      ) self.wrappers;
    in
    {
      inherit wrappers;
      defaults =
        prev.defaults or { }
        // lib.removeAttrs wrappers [
          # These wrappers don't set any defaults.
          "git"
          "selene"
        ];
    };

  perSystem = { system, ... }: {
    _module.args.pkgs = import inputs.nixpkgs {
      inherit system;
      overlays = [
        inputs.self.overlays.pkgsLib
        self.overlays.wrappers
      ];
    };

    # Do not wire the wrappers into the `packages` output automatically.
    wrappers.control_type = "build";
  };
}
