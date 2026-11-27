{
  dlib,
  flake-parts-lib,
  lib,
  ...
}:

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, pkgs, ... }:

    let
      yaml = pkgs.defaults.formats.yaml_1_2 { };
      name = "nix-flake-check";
    in
    {
      options.ecosystems.github = {
        enable = lib.mkEnableOption "tools for GitHub development" // {
          default = dlib.hasDirectory ".github";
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
                { uses = "cachix/install-nix-action@3dc140bfc76c49fbd4dd958429132e3746bcb086"; } # v31.11.5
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

          workflowFile = (yaml.generate "github-workflow-${name}.yaml" workflow).overrideAttrs (old: {
            buildCommand = ''
              ${old.buildCommand}
              ${lib.getExe pkgs.defaults.actionlint} $out
              ${lib.getExe pkgs.defaults.zizmor} $out
              ${lib.getExe pkgs.defaults.yamlfmt} $out
            '';
          });
        in
        lib.mkIf config.ecosystems.github.enable {
          ecosystems.yaml.enable = dlib.mkDefault true;

          files.file.".github/workflows/${name}.yaml".source = workflowFile;

          pre-commit.settings.hooks = dlib.mkDefault {
            actionlint.enable = true;
            zizmor = {
              enable = true;
              package =
                let
                  # We need an even higher priority here since the package is
                  # implicitly set by the wrappers integration already.
                  prio = (dlib.defaultOverridePriority - lib.modules.defaultOverridePriority) / 2;
                  package = pkgs.defaults.zizmor.wrap {
                    settings.rules.ref-version-mismatch.ignore = [ "${name}.yaml" ];
                  };
                in
                lib.mkOverride prio package;
            };
          };
        };
    }
  );
}
