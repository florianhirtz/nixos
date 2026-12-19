{ pkgs, username, ... }:

let
  # UZH VPN (Palo Alto GlobalProtect, portal vpn.uzh.ch, SAML + MFA login).
  # gp-saml-gui opens the UZH login in an embedded browser, then runs
  # `sudo openconnect --protocol=gp` with the resulting cookie.
  # Auth goes straight to the gateway (same host as the portal): with portal
  # auth the gateway asks for a second SAML login that openconnect can't do.
  # The HIP report wrapper is only used if the gateway asks for one.
  # Disconnect with Ctrl-C. Extra args are passed on to openconnect.
  #
  # Full tunnel: UZH pushes split routes covering only UZH networks, so
  # publishers would see the home IP and paywalled papers fail (the official
  # client likely adds publisher domains, which openconnect can't do).
  # While connected, all IPv4 goes via the tunnel and IPv6 (which the tunnel
  # doesn't carry) is blocked, so browsers fall back to IPv4.
  uzhVpnPortal = "vpn.uzh.ch";
  ip = "${pkgs.iproute2}/bin/ip";
  ipv6BlockedPrefixes = [
    "::/1"
    "8000::/1"
  ];
  forEachBlockedIpv6Prefix =
    command: pkgs.lib.concatMapStringsSep "\n" (prefix: command prefix) ipv6BlockedPrefixes;

  # Runs the stock vpnc-script, then adds the full-tunnel routes on top.
  # The gateway keeps its host route via the uplink (set by vpnc-script),
  # and the /1 routes vanish by themselves when tun0 goes away.
  uzhVpnFullTunnelScript = pkgs.writeShellScript "vpnc-script-uzh-full-tunnel" ''
    ${pkgs.vpnc-scripts}/bin/vpnc-script "$@" || exit
    case "$reason" in
      connect)
        ${ip} route replace 0.0.0.0/1 dev "$TUNDEV"
        ${ip} route replace 128.0.0.0/1 dev "$TUNDEV"
        ${forEachBlockedIpv6Prefix (prefix: "${ip} -6 route replace unreachable ${prefix}")}
        ;;
      disconnect)
        ${forEachBlockedIpv6Prefix (prefix: "${ip} -6 route del unreachable ${prefix} || true")}
        ;;
    esac
  '';

  uzh-vpn = pkgs.writeShellApplication {
    name = "uzh-vpn";
    runtimeInputs = [
      pkgs.gp-saml-gui
      pkgs.openconnect
      pkgs.iproute2
    ];
    text = ''
      # If openconnect dies without a clean disconnect, unblock IPv6 ourselves.
      unblock_leftover_ipv6() {
        ${forEachBlockedIpv6Prefix (
          prefix:
          "if ip -6 route show type unreachable | grep -qE '(^| )${prefix} '; then sudo ip -6 route del unreachable ${prefix} || true; fi"
        )}
      }
      trap unblock_leftover_ipv6 EXIT

      gp-saml-gui --gateway --sudo-openconnect ${uzhVpnPortal} -- \
        --csd-wrapper=${pkgs.openconnect}/libexec/openconnect/hipreport.sh \
        --script=${uzhVpnFullTunnelScript} "$@"
    '';
  };
in
# Everything a plain, usable system needs: user, locale, network, nix settings.
{
  # ---- Nix itself ---------------------------------------------------------
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    trusted-users = [
      "root"
      username
    ];
  };

  # Delete old generations weekly so the disk doesn't fill up.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # ---- Locale / time ----------------------------------------------------
  # CHANGE ME: copy these from the /etc/nixos/configuration.nix the installer
  # wrote (it used what you picked in the installer).
  # List zones with `timedatectl list-timezones`.
  time.timeZone = "Europe/Zurich";
  i18n.defaultLocale = "en_US.UTF-8";
  # i18n.extraLocaleSettings = { LC_TIME = "de_DE.UTF-8"; LC_PAPER = "de_DE.UTF-8"; };
  console.keyMap = "dvorak"; # TTY keyboard layout; the Hyprland layout is in home/hyprland.nix

  # ---- Networking -------------------------------------------------------
  # systemd-resolved lets VPN tunnels (openconnect's vpnc-script) push their DNS servers
  services.resolved.enable = true;

  networking.networkmanager.enable = true; # use `nmtui` for Wi-Fi in the terminal
  networking.firewall.enable = true;
  networking.networkmanager.plugins = with pkgs; [
    networkmanager-openconnect
  ];

  # ---- Your user --------------------------------------------------------
  programs.zsh.enable = true; # needed system-wide so zsh can be a login shell
  hardware.uinput.enable = true; # creates the uinput group plus a udev rule
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel" # sudo
      "networkmanager"
      "video"
      "audio"
    ];
    # The password you set in the installer is kept. To set it again: `passwd`
  };

  # ---- Sound (PipeWire) ---------------------------------------------------
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ---- Misc services ------------------------------------------------------
  services.fwupd.enable = true; # firmware updates: `fwupdmgr update`
  services.fstrim.enable = true; # weekly SSD TRIM
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
  zramSwap.enable = true; # compressed swap in RAM, no swap partition needed

  # ---- Minimal system-wide tools (user tools live in home/) ---------------
  environment.systemPackages = with pkgs; [
    git
    neovim # so root has an editor too
    wget
    curl
    unzip
    pciutils # lspci
    usbutils # lsusb
    file
    htop
    openconnect
    gp-saml-gui
    uzh-vpn # connect to the UZH VPN, see the let block at the top
  ];

  environment.variables.EDITOR = "nvim";

  nixpkgs.config.permittedInsecurePackages = [
    "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];
}
