{ flake-parts-lib, lib, ... }:

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, ... }:

    let
      cfg = config.git;
    in
    {
      options.git = {
        attributes = lib.mkOption {
          description = "Git per-path attributes, written to `.gitattributes`.";
          example = "* text=auto eol=lf";
          default = [ ];
          type = with lib.types; listOf str;
          apply = lib.naturalSort;
        };
        ignore = lib.mkOption {
          description = ''
            Per-directory Git ignore patterns, written to `<key>/.gitignore`.
            Refer to the root of the git repository as `"."`.
          '';
          example = "/.pre-commit-config.yaml";
          default = [ ];
          type = with lib.types; attrsOf (listOf str);
          apply = lib.mapAttrs (_: lib.naturalSort);
        };
      };

      config = {

        files.file = {
          ".gitattributes" = lib.mkIf (cfg.attributes != [ ]) {
            text = lib.concatLines cfg.attributes;
          };
        }
        // lib.mapAttrs' (dir: patterns: {
          name = "${dir}/.gitignore";
          value.text = lib.concatLines patterns;
        }) (lib.filterAttrs (_: v: v != [ ]) cfg.ignore);

        git = {
          attributes = [ "* text=auto eol=lf" ];
          ignore."." = [
            "result"
            "result-*"
          ];
        };

      };
    }
  );
}
