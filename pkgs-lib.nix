{ self, ... }:

{
  flake.pkgsLib =
    pkgs:
    let
      inherit (pkgs) lib;
    in
    {
      # Bypass `formats.yaml_1_2` and call remarshal directly with the
      # `--yaml-style-newline="|"` option to render multiline strings as block
      # literals.
      #
      # See https://github.com/NixOS/nixpkgs/issues/465776 for more information.
      formats.yaml_1_2 =
        {
          tags ? false,
        }:
        {
          generate =
            name: value:
            let
              options = lib.cli.toCommandLineShellGNU { } {
                yaml-tags = tags;

                # Some YAML parsers like Perl's YAML::Tiny can handle neither line
                # wrapping nor line breaks in scalar strings. Hence, disable
                # wrapping and print strings containing line breaks in block form.
                width = "inf";
                yaml-style-newline = "|";
              };
            in
            pkgs.runCommand name
              {
                nativeBuildInputs = [ pkgs.remarshal ];
                inherit value;
                preferLocalBuild = true;
                __structuredAttrs = true;
              }
              ''
                json2yaml "$NIX_ATTRS_JSON_FILE" --unwrap=value "$out" ${options}
              '';

          type = lib.types.serializableValueWith { typeName = "YAML 1.2"; };
        };

      # Enable shellcheck's optional checks as configured in its wrapper.
      writeShellApplication =
        let
          optionalChecks = pkgs.defaults.shellcheck.configuration.settings.enable;
        in
        args:
        pkgs.writeShellApplication (
          args
          // {
            extraShellCheckFlags =
              args.extraShellCheckFlags or [ ]
              ++ lib.optional (optionalChecks != [ ]) "--enable=${lib.concatStringsSep "," optionalChecks}";
          }
        );
    };

  flake.overlays.pkgsLib = final: prev: {
    defaults = prev.defaults or { } // self.pkgsLib final;
  };

  perSystem = { pkgs, ... }: {
    legacyPackages = self.pkgsLib pkgs;
  };
}
