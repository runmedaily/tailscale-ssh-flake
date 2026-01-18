{
  description = "NixOS module for Tailscale VPN and SSH server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  };

  outputs = { self, nixpkgs, ... }: {
    nixosModules.default = { config, lib, pkgs, ... }:
      let
        cfg = config.services.tailscale-ssh;
      in
      {
        options.services.tailscale-ssh = {
          enable = lib.mkEnableOption "Tailscale VPN with SSH server";

          openFirewall = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Whether to open SSH port in the firewall";
          };

          sshPort = lib.mkOption {
            type = lib.types.port;
            default = 22;
            description = "Port for SSH server";
          };

          permitRootLogin = lib.mkOption {
            type = lib.types.enum [ "yes" "no" "prohibit-password" ];
            default = "no";
            description = "Whether to allow root login via SSH";
          };

          passwordAuthentication = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Whether to allow password authentication (key auth always works)";
          };
        };

        config = lib.mkIf cfg.enable {
          # Tailscale VPN
          services.tailscale.enable = true;

          # OpenSSH server
          services.openssh = {
            enable = true;
            ports = [ cfg.sshPort ];
            openFirewall = cfg.openFirewall;
            settings = {
              PermitRootLogin = cfg.permitRootLogin;
              PasswordAuthentication = cfg.passwordAuthentication;
            };
          };

          # Firewall: allow Tailscale traffic
          networking.firewall = {
            trustedInterfaces = [ "tailscale0" ];
            allowedUDPPorts = [ config.services.tailscale.port ];
          };

          # Useful packages for managing the setup
          environment.systemPackages = [ pkgs.tailscale ];
        };
      };

    # Overlay for easy access to tailscale package
    overlays.default = final: prev: { };
  };
}
