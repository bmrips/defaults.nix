{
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
        defaultText = ''
          True if the flake contains a `.sops.yaml` file in the flake root
          directory, false otherwise.
        '';
      };
      config.make-shells.default.packages = lib.mkIf config.ecosystems.sops.enable [
        pkgs.defaults.git
        pkgs.sops
      ];
      config.wrapperOverrides = lib.mkIf config.ecosystems.sops.enable {
        git.settings.diff.sops.textconv = dlib.mkDefault "sops decrypt";
      };
    }
  );
}
