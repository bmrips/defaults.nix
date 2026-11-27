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
      };

      config = lib.mkIf config.ecosystems.sops.enable {
        make-shells.default.packages = [
          pkgs.sops
          (pkgs.wrappers.git.wrap { settings.diff.sops.textconv = dlib.mkDefault "sops decrypt"; })
        ];
      };
    }
  );
}
