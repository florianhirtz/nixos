{ config, pkgs, ... }:

{
  programs.mpv = {
    enable = true;
    config = {
      gpu-context = "wayland";
      hwdec = "auto-safe";
      profile = "high-quality";
      cache = "yes";
      demuxer-max-back-bytes = "512M";
    };
  };

  programs.streamlink = {
    enable = true;
    settings = {
      player = "${config.programs.mpv.package}/bin/mpv";
      player-args = "--cache=yes";
      twitch-low-latency = true;
    };
  };
}
