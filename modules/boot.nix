{ config, pkgs, lib, ... }:

{
  boot = {
    loader = {
      efi.canTouchEfiVariables = lib.mkDefault true;
      grub = {
        enable = lib.mkDefault true;
        efiSupport = true;
        device = "nodev";
        useOSProber = lib.mkDefault true;
      };
    };

    kernelPackages = lib.mkDefault pkgs.linuxPackages_zen;
    initrd.compressor = lib.mkDefault "zstd";

    plymouth = {
      enable = lib.mkDefault true;
      theme = lib.mkDefault "dna";
      themePackages = [ (pkgs.adi1090x-plymouth-themes.override { selected_themes = [ "dna" ]; }) ];
    };
  };
}
