{ ... }:

{
  # niri управляется из Home Manager, чтобы правки шли через git/rebuild.
  # Monolith не трогает этот файл (programs.monolith.niriConfig = false).
  xdg.configFile."niri/config.kdl".source = ./niri/config.kdl;
}
