{
  dlib,
  flake-parts-lib,
  lib,
  ...
}:

let
  name = "nix-flake-check";
in
{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, pkgs, ... }:

    let
      yaml = pkgs.formats'.yaml_1_2 { };
    in
    {
      options.ecosystems.github = {
        enable = lib.mkEnableOption "tools for GitHub development" // {
          default = dlib.hasDirectory ".github";
          defaultText = ''
            True if the flake contains a `.github` directory in the flake root
            directory, false otherwise.
          '';
        };

        workflows.${name} =
          let
            stepsOption =
              order:
              lib.mkOption {
                description = "Steps to run ${order} `nix flake check`.";
                default = [ ];
                type = with lib.types; listOf (attrsOf yaml.type);
              };
          in
          {
            arguments = lib.mkOption {
              description = "Arguments to `nix flake check`.";
              example = [ "--impure" ];
              default = [ ];
              type = with lib.types; listOf str;
            };
            preSteps = stepsOption "before";
            postSteps = stepsOption "after";
          };
      };

      config =
        let
          nixFlakeCheckCfg = config.ecosystems.github.workflows.${name};

          workflow = {
            name = "Evaluate the flake and run its checks";
            on = "push";
            permissions = { };
            concurrency = {
              cancel-in-progress = true;
              group = "\${{ github.workflow }}-$\{{ github.ref }}";
            };
            jobs.${name} = {
              name = "Check Nix flake";
              runs-on = "ubuntu-latest";
              steps = [
                {
                  uses = "actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1"; # v7.0.1
                  "with".persist-credentials = false;
                }
                { uses = "NixOS/nix-installer-action@a327cb1833c3e1477682d112e58a40b219d22b78"; } # v1.1.1
              ]
              ++ nixFlakeCheckCfg.preSteps
              ++ [
                {
                  name = "Check flake";
                  run =
                    "nix flake check --print-build-logs"
                    + lib.optionalString (
                      nixFlakeCheckCfg.arguments != [ ]
                    ) " ${lib.escapeShellArgs nixFlakeCheckCfg.arguments}";
                }
              ]
              ++ nixFlakeCheckCfg.postSteps;
            };
          };

          workflowFile =
            let
              actionlint = pkgs.defaults.actionlint or pkgs.actionlint;
              zizmor = pkgs.defaults.zizmor or pkgs.zizmor;
              yamlfmt = pkgs.defaults.yamlfmt or pkgs.yamlfmt;
            in
            (yaml.generate "github-workflow-${name}.yaml" workflow).overrideAttrs (old: {
              buildCommand = ''
                ${old.buildCommand}
                ${lib.getExe actionlint} $out
                ${lib.getExe zizmor} $out
                ${lib.getExe yamlfmt} $out
              '';
            });
        in
        lib.mkIf config.ecosystems.github.enable {
          files.file.".github/workflows/${name}.yaml".source = workflowFile;
          pre-commit.settings.hooks = dlib.mkDefault {
            actionlint.enable = true;
            zizmor.enable = true;
          };
          wrapperOverrides.zizmor = {
            settings.rules.ref-version-mismatch.ignore = [ "${name}.yaml" ];
          };
        };
    }
  );
}
