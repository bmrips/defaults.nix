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

      config = lib.mkIf config.ecosystems.sops.enable {
        make-shells.default.packages =
          let
            inherit (pkgs.wrappers) git;
          in
          [ pkgs.sops ] ++ lib.optional git.configuration.setsDefaults git;
        wrapperOverrides.git.settings.diff.sops.textconv = dlib.mkDefault "sops decrypt";
      };
    }
  );
}
