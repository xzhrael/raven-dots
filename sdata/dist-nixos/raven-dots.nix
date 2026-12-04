# Managed by raven-dots (NixOS 26.11+ native module)
# Imported automatically into /etc/nixos/configuration.nix by `./setup install`.
{ config, pkgs, ... }:

let
  ravenUser = import ./raven-dots-user.nix;
in
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Graphics & portals
  hardware.graphics.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  networking.networkmanager.enable = true;

  # Audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Display manager for minimal "no desktop" NixOS installs (only enabled if user has no DM yet)
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd Hyprland";
      user = "greeter";
    };
  };

  # Hyprland & session stack
  programs.hyprland = {
    enable = true;
    withUWSM = false;
    xwayland.enable = true;
  };
  programs.fish.enable = true;
  programs.ydotool.enable = true;
  programs.nix-ld.enable = true; # Needed for uv Python builds and AppImages

  # Core desktop services
  services.dbus.enable = true;
  services.gvfs.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.hyprlock = {};
  security.polkit.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      kdePackages.xdg-desktop-portal-kde
    ];
  };

  users.users.${ravenUser}.extraGroups = [
    "video"
    "input"
    "networkmanager"
    "ydotool"
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    material-symbols
    rubik
    twemoji-color-font
  ];

  environment.systemPackages = with pkgs; [
    # Shell & UI
    quickshell
    qt6.qt5compat
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtpositioning
    qt6.qtsvg
    qt6.qtwayland
    kdePackages.kirigami
    kdePackages.syntax-highlighting
    kdePackages.kconfig
    kdePackages.kdialog
    kdePackages.bluedevil
    kdePackages.plasma-nm
    kdePackages.breeze
    kdePackages.breeze-icons
    kdePackages.polkit-kde-agent-1
    darkly
    darkly-qt5
    adw-gtk3
    bibata-cursors

    # Hyprland utilities & apps
    hypridle
    hyprlock
    hyprpicker
    hyprshot
    hyprsunset
    kitty
    nautilus
    fuzzel
    wlogout
    wl-clipboard
    cliphist
    slurp
    swappy
    grim
    wf-recorder
    tesseract
    wtype

    # CLI, theming, audio & system tools
    starship
    fastfetch
    matugen
    eza
    fish
    bc
    curl
    wget
    ripgrep
    jq
    yq-go
    rsync
    git
    uv
    python3
    libnotify
    brightnessctl
    ddcutil
    playerctl
    pavucontrol
    libcava
    libqalculate
    songrec
    translate-shell
    gsettings-desktop-schemas
    glib
    imagemagick
    gtk4
    libadwaita
    gobject-introspection
  ];
}
