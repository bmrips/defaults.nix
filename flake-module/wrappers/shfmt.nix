{ dlib, prev, ... }:

{
  flags = dlib.mkDefault {
    "--indent" = toString 4;
    "--simplify" = true;
  };
  package = prev.shfmt;
}
