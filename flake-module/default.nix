inputs:

{ flake-parts-lib, lib, ... }:

{
  imports = [
    "${inputs.files}/flake-module.nix"
    "${inputs.make-shell}/flake-module.nix"
    "${inputs.pre-commit}/flake-module.nix"
    "${inputs.treefmt}/flake-module.nix"
  ]
  ++ inputs.import-tree.leaves ./modules;

  options.perSystem = flake-parts-lib.mkPerSystemOption {
    options.wrapperOverrides = lib.mkOption {
      description = "Overrides for the wrappers.";
      default = { };
      type = with lib.types; attrsOf deferredModule;
    };
  };

  config.perSystem =
    { config, system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [
          inputs.self.overlays.pkgsLib
          inputs.self.overlays.wrappers
          (_final: prev: {
            defaults =
              prev.defaults // lib.mapAttrs (n: module: prev.wrappers.${n}.wrap module) config.wrapperOverrides;
          })
        ];
      };
    };
}
