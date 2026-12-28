inputs:

{
  config,
  flake-parts-lib,
  lib,
  ...
}:

{
  imports = [
    "${inputs.files}/flake-module.nix"
    "${inputs.make-shell}/flake-module.nix"
    "${inputs.pre-commit}/flake-module.nix"
    "${inputs.treefmt}/flake-module.nix"
  ]
  ++ inputs.import-tree.leaves ./modules;

  options.appliedOverlays = lib.mkOption {
    description = "Overlays that are applied to the flake's pkgs instance.";
    default = [ ];
    # uniq -> ordered: https://github.com/NixOS/nixpkgs/issues/147052
    type = with lib.types; listOf (uniq (functionTo (functionTo (lazyAttrsOf unspecified))));
  };

  config.perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = config.appliedOverlays;
      };
    };

  options.perSystem = flake-parts-lib.mkPerSystemOption {
    options.wrapperOverrides = lib.mkOption {
      description = "Overrides for the wrappers.";
      default = { };
      type = with lib.types; attrsOf deferredModule;
    };
  };

  config.appliedOverlays = lib.singleton (
    final: prev:
    let
      inherit (prev.stdenv.hostPlatform) system;
      inherit (config.allSystems.${system}) wrapperOverrides;
    in
    inputs.self.lib.wrappers.mkOverlay wrapperOverrides final prev
  );
}
