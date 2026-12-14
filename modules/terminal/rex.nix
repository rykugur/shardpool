{ inputs, self, ... }:
{
  perSystem = { system, ... }: {
    packages.rex = inputs.rex.packages.${system}.rex;
  };

  flake.modules.homeManager.rex = inputs.rex.homeManagerModules.default;

  flake.modules.nixos.rex =
    { config, lib, pkgs, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      # Install system-wide too: noninteractive SSH must find the CLI before
      # connecting to the primary user's personal server.
      environment.systemPackages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.rex ];
      users.users.${config.ryk.username}.linger = true;

      home-manager = {
        useGlobalPkgs = lib.mkDefault true;
        useUserPackages = lib.mkDefault true;
        users.${config.ryk.username} = {
          imports = [ self.modules.homeManager.rex ];
          home.stateVersion = lib.mkDefault config.system.stateVersion;
          programs.ssh.enable = lib.mkDefault true;
          services.rex.enable = true;
        };
      };
    };
}
