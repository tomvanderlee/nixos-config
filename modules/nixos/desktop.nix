{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.desktop.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Whether to enable the graphical desktop stack: X server, GDM, GNOME,
      desktop audio (PipeWire) and printing (CUPS + Avahi). Set to false for
      headless hosts such as servers or VMs without a display. The shared
      home profile follows this setting and skips GUI applications.
    '';
  };

  config = lib.mkIf config.desktop.enable {
    services.xserver.enable = true;
    services.displayManager.gdm.enable = true;
    services.desktopManager.gnome.enable = true;

    # Defaults GNOME to dark mode without locking it - GNOME Settings'
    # Appearance toggle still writes to the user's own dconf database, which
    # is searched before this default database.
    programs.dconf.enable = true;
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/interface".color-scheme = "prefer-dark";
          # Default only: a user-level enabled-extensions list (e.g. written by
          # Extension Manager) takes precedence and must include GSConnect.
          "org/gnome/shell".enabled-extensions = [ "gsconnect@andyholmes.github.io" ];
        };
      }
    ];

    # GDM lists every AccountsService user whose SystemAccount is false, and
    # root is cached that way (shown as "System administrator").
    # services.displayManager.hiddenUsers is not read by GDM, so mark root as
    # a system account directly; f+ also corrects a stale SystemAccount=false.
    systemd.tmpfiles.rules = [
      "f+ /var/lib/AccountsService/users/root 0600 root root - [User]\\nSystemAccount=true\\n"
    ];

    services.pipewire = {
      enable = true;
      pulse.enable = true;
    };
    security.rtkit.enable = true;

    # Dummy AVRCP media player so Bluetooth headsets (AirPods tap gestures)
    # can send play/pause/skip; the declarative form of the wireplumber
    # snippet in LibrePods' README. Do not also run mpris-proxy.
    services.pipewire.wireplumber.extraConfig."51-bluez-avrcp"."monitor.bluez.properties" = {
      "bluez5.dummy-avrcp-player" = true;
    };

    # Stopgap: after resume from suspend, bonded LE mice (Logitech MX Master)
    # often do not reconnect until bluetoothd is restarted; reports exist
    # upstream for BlueZ 5.78+ (Red Hat bug 2467973, bluez/bluez#871) and
    # nothing is fixed as of 5.87. try-restart leaves a stopped daemon alone.
    # Briefly drops other connected devices (AirPods, keyboard). Remove once an
    # upstream BlueZ/kernel fix is in the pinned nixpkgs and the mouse
    # reconnects after resume without it.
    # Hooked on sleep.target, not post-resume.target (removed in NixOS 26.05):
    # the unit is active during sleep, systemd stops it once sleep.target is no
    # longer needed (i.e. at resume), and ExecStop then does the restart. See
    # systemd.special(7), sleep.target. RemainAfterExit is what keeps the unit
    # active so that there is something to stop.
    # The restart is delayed 8 seconds via a transient timer (systemd-run
    # --no-block, so resume is not held up). Hypothesis, not measured: an
    # immediate restart races with the kernel's resume work and the mouse
    # still fails to reconnect. The fixed --unit name means a second resume
    # while the timer is pending is refused (hence the leading "-") and the
    # first timer still fires; --collect frees the name afterwards.
    systemd.services.bluetooth-resume-restart = lib.mkIf config.hardware.bluetooth.enable {
      description = "Restart Bluetooth after resume so LE input devices reconnect";
      wantedBy = [ "sleep.target" ];
      before = [ "sleep.target" ];
      unitConfig.StopWhenUnneeded = true;
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.coreutils}/bin/true";
        ExecStop = "-${pkgs.systemd}/bin/systemd-run --no-block --collect --on-active=8s --unit=bluetooth-resume-restart-delayed ${pkgs.systemd}/bin/systemctl try-restart bluetooth.service";
      };
    };

    # KDE Connect via GSConnect, the GNOME Shell implementation of the same
    # protocol (the Qt daemon has no tray on GNOME). Also opens TCP/UDP
    # 1714-1764 and enables uinput. Must be the nixpkgs package, not one from
    # extensions.gnome.org: its daemon needs gjs and GTK3 typelibs that only
    # the Nix package wires up.
    programs.kdeconnect = {
      enable = true;
      package = pkgs.gnomeExtensions.gsconnect;
    };

    services.printing.enable = true;
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    # Flatpak for desktop apps that nixpkgs doesn't package. The remote is added
    # at system level by a one-shot unit; it is not a dependency of anything, so
    # failing offline at boot is harmless and --if-not-exists makes retries safe.
    # Desktop-only: Flatpak requires xdg portals, which a headless host lacks.
    services.flatpak.enable = true;
    systemd.services.flatpak-repo = {
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      path = [ pkgs.flatpak ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
      '';
    };
  };
}
