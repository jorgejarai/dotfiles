{pkgs, ...}: {
  home.packages = with pkgs; [
    adwaita-icon-theme
    # apptainer
    arduino-ide
    audacity
    calibre
    deno
    discord
    fldigi
    flrig
    inkscape
    iw
    kdePackages.kate
    kdePackages.kdialog
    libreoffice
    lm_sensors
    lshw
    mgba
    microsoft-edge
    mpv
    naps2
    obsidian
    openscad
    pcsc-tools
    rlwrap
    roswell
    sbcl
    remmina
    solaar
    thonny
    usbutils
    vscode-fhs
    wavemon
    winboat
    wsjtx
  ];
}
