{ config, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  # bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 2;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_zen;
  boot.kernelParams = [ "consoleblank=60" ]; # blank the panel after 60s idle

  # networking
  networking.hostName = "borealis";
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.powersave = false;
  networking.firewall.enable = true;

  # stay awake when the lid is closed
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  # hardware stuff
  hardware.enableRedistributableFirmware = true;
  zramSwap.enable = true;
  services.fstrim.enable = true;
  services.smartd.enable = true;
  services.thermald.enable = true;
  hardware.cpu.intel.updateMicrocode = true;
  services.fwupd.enable = true; # enable bios updates

  # iris xe graphics
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
      intel-compute-runtime
    ];
  };

  # locale
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  # me
  users.users.renan = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "render" ];
    openssh.authorizedKeys.keyFiles = [ ../common/renan.pub ];
  };

  # ssh passwordless, only keys
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "renan" ];
    };
  };

  # ban ogres except me
  services.fail2ban = {
    enable = true;
    ignoreIP = [ "100.64.0.0/10" ];
    bantime-increment.enable = true;
  };

  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  # directories for rclone 
  systemd.tmpfiles.rules = [
    "d /var/lib/docker-plugins/rclone/config 0700 root root -"
    "d /var/lib/docker-plugins/rclone/cache 0700 root root -"
  ];

  # tailscale
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # packages
  environment.systemPackages = with pkgs; [
    vim git curl htop tmux rclone docker-compose
    libva-utils intel-gpu-tools # vainfo, intel_gpu_top
  ];

  nixpkgs.config.allowUnfree = true;

  # nix maintenance
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
  };
  # no need to keep more than 2 generations of the sysprofile
  systemd.services.nix-gc.preStart = ''
    ${config.nix.package}/bin/nix-env -p /nix/var/nix/profiles/system --delete-generations +2
  '';
  nix.optimise.automatic = true;

  # system state version
  system.stateVersion = "26.05";
}