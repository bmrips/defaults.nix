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
      options.ecosystems.markdown.enable = lib.mkEnableOption "tools for Markdown development" // {
        default = dlib.hasFileWithExtension [
          "markdown"
          "md"
        ];
        defaultText = ''
          True if the flake contains a file with the `.markdown` or `.md`
          extension, false otherwise.
        '';
      };

      config = lib.mkIf config.ecosystems.markdown.enable {
        git.attributes = [
          "*.md diff=markdown"
          "*.markdown diff=markdown"
        ];
        pre-commit.settings.hooks.markdownlint.enable = dlib.mkDefault true;
        treefmt.programs.mdformat.enable = dlib.mkDefault true;
      };
    }
  );
}
