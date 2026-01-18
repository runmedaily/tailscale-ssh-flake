# Tailscale SSH Flake

A NixOS module that provides Tailscale VPN and SSH server with sensible defaults.

## Features

- Tailscale VPN with firewall configured
- OpenSSH server with secure defaults (no root login)
- Password authentication enabled by default for initial setup
- Easy to lock down after adding SSH keys

## Installation

### 1. Add to your flake inputs

```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    tailscale-ssh.url = "github:runmedaily/tailscale-ssh-flake";
  };

  outputs = { self, nixpkgs, tailscale-ssh, ... }: {
    nixosConfigurations.your-hostname = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        tailscale-ssh.nixosModules.default
      ];
    };
  };
}
```

### 2. Enable the module

```nix
# configuration.nix
{
  services.tailscale-ssh.enable = true;
}
```

### 3. Rebuild and authenticate

```bash
sudo nixos-rebuild switch --flake /etc/nixos#your-hostname
sudo tailscale up
```

Follow the URL to authorize your device in the Tailscale admin console.

## Configuration Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `enable` | bool | `false` | Enable Tailscale + SSH |
| `openFirewall` | bool | `true` | Open SSH port in firewall |
| `sshPort` | int | `22` | SSH server port |
| `permitRootLogin` | enum | `"no"` | Root SSH access (`"yes"`, `"no"`, `"prohibit-password"`) |
| `passwordAuthentication` | bool | `true` | Allow password login |

## Hardening After Initial Setup

Once you've added your SSH keys to `~/.ssh/authorized_keys`, disable password authentication:

```nix
# configuration.nix
{
  services.tailscale-ssh = {
    enable = true;
    passwordAuthentication = false;
  };
}
```

Then rebuild:

```bash
sudo nixos-rebuild switch --flake /etc/nixos#your-hostname
```

## Adding SSH Keys

### From the client machine

```bash
ssh-copy-id user@tailscale-ip
```

### Or manually on the server

```bash
mkdir -p ~/.ssh
echo "ssh-ed25519 AAAA... your-key-comment" >> ~/.ssh/authorized_keys
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

## Connecting via Tailscale

After both machines are on Tailscale:

```bash
# Find your Tailscale IP
tailscale ip -4

# Connect from another Tailscale device
ssh user@100.x.y.z
```

## License

MIT
