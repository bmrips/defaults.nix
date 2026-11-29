{ prev, ... }:

{
  flags."--ignore" = [ "sema-primop-overridden" ];
  package = prev.nixf-diagnose;
}
