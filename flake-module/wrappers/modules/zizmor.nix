{
  config,
  dlib,
  final,
  lib,
  prev,
  ...
}:

let
  yaml = final.defaults.formats.yaml_1_2 { };
in
{
  options.settings = lib.mkOption {
    description = "Settings for `zizmor`, written to `zizmor.yaml`.";
    default = { };
    inherit (yaml) type;
  };

  config = {
    flags = {
      "--config" = lib.mkIf (config.settings != { }) (yaml.generate "zizmor.yaml" config.settings);
      "--persona" = dlib.mkDefault "pedantic";
    };
    package = prev.zizmor;
  };
}
