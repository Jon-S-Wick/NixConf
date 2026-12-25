{ pkgs, inputs, lib, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  winappsPkgs = inputs.winapps.packages.${system};
in
{
  # WinApps: run Windows apps via RDP/VM (Docker/Podman/libvirt backend).
  # After rebuild, configure ~/.config/winapps/winapps.conf and run `winapps-setup`.
  environment.systemPackages = [
    winappsPkgs.winapps
    winappsPkgs.winapps-launcher
    pkgs.freerdp
    pkgs.dialog
    pkgs.libnotify
    pkgs.netcat-openbsd
    pkgs.iproute2
  ];

  nix.settings = {
    substituters = lib.mkAfter [ "https://winapps.cachix.org/" ];
    trusted-public-keys = lib.mkAfter [ "winapps.cachix.org-1:HI82jWrXZsQRar/PChgIx1unmuEsiQMQq+zt05CD36g=" ];
  };
}
