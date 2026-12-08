{ pkgs, lib, ... }:
{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # nix-community cache: serves the nightly Neovim build (temporary, until
  # 0.13 is in nixpkgs) so it is substituted instead of compiled locally.
  nix.settings.extra-substituters = [ "https://nix-community.cachix.org" ];
  nix.settings.extra-trusted-public-keys = [
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  ];

  # System-wide Linux diagnostics, available to root and without home-manager.
  # Raw-socket tools are run with sudo; no wrappers are configured.
  environment.systemPackages = with pkgs; [
    tcpdump
    traceroute
    lsof
    strace
    psmisc
    pciutils
    usbutils
    iotop
    ethtool
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Per-host configuration.nix can override either of these without
  # conflicting, since they're set with mkDefault here. automatic-timezoned
  # (below) overrides time.timeZone to null at normal priority once enabled;
  # Etc/UTC only remains as the boot-time value until it detects and applies
  # the real one.
  time.timeZone = lib.mkDefault "Etc/UTC";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";

  # English language and messages, but European formats: Dutch numbers,
  # currency, paper and units. LC_TIME uses en_GB rather than nl_NL to keep
  # English weekday/month names (glibc has no en_NL); it still gives a
  # 24-hour clock, Monday-first weeks and day-first dates. LC_COLLATE/LC_CTYPE stay
  # on the default so sort order and character classes don't change.
  i18n.extraLocaleSettings = {
    LC_NUMERIC = "nl_NL.UTF-8";
    LC_MONETARY = "nl_NL.UTF-8";
    LC_PAPER = "nl_NL.UTF-8";
    LC_MEASUREMENT = "nl_NL.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Keeps the system timezone in sync with actual location with no manual
  # timedatectl step and no interactive auth prompt (unlike GNOME's own
  # "Automatic Time Zone" toggle, which nixpkgs' GNOME module doesn't wire up
  # to a passwordless polkit rule the way it does for KDE Plasma).
  services.automatic-timezoned.enable = true;

  users.users.tom = {
    isNormalUser = true;
    # Display name on the GDM login screen; without it GDM shows the
    # lowercase login name.
    description = "Tom";
    extraGroups = [
      "wheel"
      "docker"
    ];
    shell = pkgs.bash;
    # Fetched once from https://github.com/tomvanderlee.keys and pinned here
    # as a static literal (not fetched at build time, which would require
    # --impure) — update this list by hand if keys are added/rotated on
    # GitHub.
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDZQd4C53B3v7Si6NjNH8uXTrLOx5NXIWhF6R9Mk7hpDWQWwvXzCL6I/aY7cai2s8QgM5ptdVlx5pkogedPJCFEzLQoal/X6hOfNj1xAhDxEyEf7h+tflsnWqMFy92H7cC5o/xM48JRX1Fpm62xN7MrkUsZvV/t+HV6rISCNxOVXI7m0PowQT9zDGrAI2Q0dSLiqxvq/lMsU6aSJJz1kkQhcxLHJbm72mhZxf7NrF4I1OoEyuLTLpsgx8VpZwDlkp1m6+wy8xS/jNzr3ukjlTFy2RtDFyhiYTtwZI8j0ESNF3bp+FApUtHQ6dtcHGf5qHO9DaMYL94hPXuyebih723vQLVXqXDyXn7rHXD/laCPoE/2NeMA9h+g+MH6xqxbASVzWJuRq3RE+7VdIR+Y6Du1QkxLlNoPlDJTGb+n1OSMvVKum+XzNdneEP4txeXjvg/sfB/d53BCLaWB9tQEelNJaSue6JxckYNug4NE68b5dx4gvPw5qiKM8fzDZJSyvS0="
    ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];
  };

  networking.networkmanager.enable = true;

  # Rootful: standard system service, starts at boot independent of any
  # login session (rootless was tried first but its per-user systemd unit
  # didn't reliably start in already-logged-in sessions after a switch).
  # tom's docker group membership is root-equivalent access, accepted here
  # for reliability over the rootless isolation guarantee.
  virtualisation.docker.enable = true;

  # Lets prebuilt, foreign dynamically-linked binaries run on NixOS - needed
  # for uv-managed prebuilt Python interpreters and native wheel extensions,
  # which expect a standard (non-NixOS) dynamic loader path. The libraries
  # below extend nix-ld's own baseline (openssl, bzip2, etc.) with
  # common CPython build dependencies it doesn't already include.
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    ncurses
    libffi
    sqlite
    readline
    gdbm
    expat
    # Listed explicitly rather than relying on nix-ld's defaults.
    stdenv.cc.cc.lib # libstdc++.so.6
    zlib
    libuuid
    libxcrypt-legacy # libcrypt.so.1
    # libicuuc.so.NN, loaded at startup by prebuilt self-contained .NET
    # executables (e.g. the Azure-installed Bicep CLI) for globalization.
    icu
  ];
}
