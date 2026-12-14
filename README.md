# Shardpool

Shared NixOS and home-manager modules for Dusty's headless hosts.

Named for the Cosmere's Shardpools: the source everything draws its
Investiture from.

## What lives here

| Class | Modules |
|---|---|
| `nixos` | `comin`, `impermanence`, `btrfs-rollback`, `guest-access`, `ssh-server`, `meta`, `nix-defaults`, `helix-guest`, `helix-root`, `rex` |
| `homeManager` | `helix`, `helix-lxc`, `television`, `yazi`, `zmx`, `starshipFormat`, `rex` |
| `lib` | `dustySshKeys` |
| `packages.<system>` | `rex` (`x86_64-linux`, `aarch64-linux`) |

Public, because `dotfiles` imports it. Nothing here is secret —
`dustySshKeys` holds public keys only.

## Why it exists

Standalone host repos used to take `dotfiles` as an input just to reach these
modules, which meant fetching 40 top-level inputs and 123 locked nodes —
hyprland, niri, stylix, zen-browser, nix-gaming — onto a headless box. This
flake owns the shared headless-host inputs, including Rex.

It also removed a load-bearing hack: `nix-defaults` used to set
`nixpkgs.overlays` from `inputs.self.overlays.*`, which forced consumers to
splice `inputs = dotfiles.inputs // { self = dotfiles; }` into `specialArgs`.
That block is gone; `dotfiles` carries it in its own `dotfiles-overlays`
module.

## Consumers

`dotfiles` (re-exports everything under its previous names, so its own hosts
are unaffected), `ashyn`, `khriss`, `wayne`, `oathgate`.

## Scope

Nothing desktop-specific. If a module needs a compositor, a GPU or a Wayland
session, it belongs in `dotfiles`.

## Usage

```nix
inputs.shardpool.url = "github:rykugur/shardpool";
# ...
imports = [ inputs.shardpool.modules.nixos.comin ];
ryk.comin.url = "git@github.com:rykugur/myhost.git";   # required
ryk.comin.deployKeyPath = config.sops.secrets.deploy_key.path;  # private repos
```

### Rex

`modules.nixos.rex` requires `meta` and an existing primary user account.
It enables that user's personal Home Manager service and lingering, installs
the CLI for noninteractive SSH, and configures terminfo and the SSH fallback.
It adds no network listener; connect over SSH as that user.

```nix
imports = with inputs.shardpool.modules.nixos; [ meta rex ];
```

The server's state lives in the user's home. Persist that home on hosts with
root rollback. Configuration updates keep the running server; restart the
user service intentionally to adopt a new binary, ending its running programs.

Shardpool owns the Rex snapshot pin. Consumers should use
`shardpool.packages.${system}.rex` instead of declaring another Rex input.
Update consumer shardpool pins together when version alignment matters:
separate lockfiles do not synchronize themselves.


## Documentation

Design, decisions and chronology live in Arcanum (`~/projects/arcanum`), under
`archive/specs/shardpool/` and the monthly log. This repository keeps no wiki.
