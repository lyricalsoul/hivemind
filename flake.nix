{
  description = "hivemind, a collection of personal nixos configs";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { nixpkgs, ... }:
    let
      # everything in scripts/remote/common/<name>.sh gets installed in the remote system path
      commonScripts = { pkgs, lib, ... }: {
        environment.systemPackages = map
          (f: pkgs.writeShellScriptBin (lib.removeSuffix ".sh" f)
            (builtins.readFile (./scripts/remote/common + "/${f}")))
          (builtins.attrNames (builtins.readDir ./scripts/remote/common));
      };
    in {
      nixosConfigurations.borealis = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [ ./borealis/config.nix commonScripts ];
      };
    };
}
