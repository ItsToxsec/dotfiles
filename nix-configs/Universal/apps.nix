{ inputs, config, pkgs, ... }:
let unstable = import <unstable>
  { config = {allowUnfree = true; }; };
in
{
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.segger-jlink.acceptLicense = true;


  # List packages installed in system profile. To search, run:
  # $ nix search wget
environment.systemPackages = with pkgs; [
    amdgpu_top
    audacity
    auto-cpufreq
    azahar
    blueman
    brave
    brightnessctl
    btop
    cargo
    chirp
    #davinci-resolve
    deskflow
    dfu-programmer
    dfu-util
    #discord
    distrobox
    docker
    dos2unix
    dxvk
    ethtool
    fastfetch 
    fdupes
    feh
    ffmpeg
    filezilla
    firefox
    fprintd
    freerdp
    freetype
    freetube
    fwupd
    fuzzel
    fzf
    gcc
    gh
    gimp
    git
    glibc
    gnome-font-viewer
    gnome-network-displays
    gnumake
    go
    gparted
    gpg-tui
    grayjay
    grim
    gtk3
    gvfs
    home-manager
    htop
    imagemagick
    kdePackages.dolphin
    kdePackages.sddm
    kicad
    krita
    libreoffice-fresh
    libsecret
    # libsForQt5.kdenlive
    libvirt
    lsd
    lxappearance
    lxqt.lxqt-policykit
    macchanger
    #mariadb
    meson
    # miraclecast
    moonlight-qt
    mousepad
    netcat
    networkmanagerapplet
    nfs-utils
    ninja
    nodejs_24
    npins
    #nrfutil
    oh-my-zsh
    openvpn
    orca-slicer
    OVMFFull
    p7zip
    pamixer
    parsec-bin
    pavucontrol
    pcsx2
    picom
    pipewire
    polybar
    ppsspp
    prismlauncher
    pulseaudio
    python315
    python313Packages.pip
    python313Packages.west
    qemu_kvm
    qmk
    quickshell
    retroarch
    rofi
    #ruby_4_0
    #rubyPackages_4_0.rails
    rustup
    slurp
    spotify
    sqlite
    steam
    swtpm
    tailscale
    #unstable.teamspeak6-client
    terminator
    thunar
    thunar-volman
    thunderbird
    tldr
    tmux
    tor
    udiskie
    udisks
    unrar
    unzip
    usbutils
    vial
    virt-manager
    virtiofsd
    virtualenv
    vlc
    #vmware-workstation
    waybar
    wget
    wine
    winetricks
    wine-staging
    wireplumber
    wireshark
    wlsunset
    wofi
    xarchiver
    #xfwm4
    xwayland
    zed-editor
    zip
    #zoom-us
    zsh
    pkgsCross.avr.buildPackages.gcc
    gcc-arm-embedded
    # Unstable
    #unstable.cisco-packet-tracer_9
    unstable.freecad
    unstable.hypridle
    unstable.hyprlock
    unstable.hyprland
    unstable.hyprshade
    unstable.hyprpaper
    unstable.neovim
    #unstable.quickshell
    unstable.vscode
  ];
  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
    ];
  };
}
