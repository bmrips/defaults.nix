{
  dlib,
  flake-parts-lib,
  lib,
  ...
}:

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, ... }:

    {
      options.ecosystems.xml.enable = lib.mkEnableOption "tools for XML development" // {
        default = dlib.hasFileWithExtension "xml";
        defaultText = ''
          True if the flake contains a file with the `.xml` extension, false
          otherwise.
        '';
      };

      config = lib.mkIf config.ecosystems.xml.enable {
        pre-commit.settings.hooks.check-xml.enable = dlib.mkDefault true;
        treefmt.programs.xmllint.enable = dlib.mkDefault true;
      };
    }
  );
}
