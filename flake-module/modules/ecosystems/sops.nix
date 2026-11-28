{
  config,
  dlib,
  flake-parts-lib,
  lib,
  ...
}:

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, pkgs, ... }:
    {
      options.ecosystems.sops.enable = lib.mkEnableOption "tools for SOPS development" // {
        default = dlib.hasFile ".sops.yaml";
      };
      config.make-shells.default.packages = lib.mkIf config.ecosystems.sops.enable [
        pkgs.defaults.git
        pkgs.sops
      ];
    }
  );

  config.flake.wrapperOverrides.git =
    { system, ... }:
    lib.mkIf config.allSystems.${system}.ecosystems.sops.enable {
      settings.diff.sops.textconv = dlib.mkDefault "sops decrypt";
    };
}
