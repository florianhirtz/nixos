{ config, ... }:

# Hyprland itself is installed by the NixOS module (modules/desktop.nix).
# Since Hyprland 0.57 the config is a Lua file. We keep it as a plain file in
# this repo (home/hypr/hyprland.lua) and link it live, so you can edit it and
# Hyprland reloads on save. The keybind cheat sheet is at the top of that file.
let
  repoHypr = "${config.home.homeDirectory}/nixos/home/hypr";
in
{
  xdg.configFile."hypr/hyprland.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${repoHypr}/hyprland.lua";
}
