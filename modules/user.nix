{
  pkgs,
  config,
  inputs,
  ...
}:
{

  users.defaultUserShell = pkgs.zsh;
  users.users.lavr = {
    isNormalUser = true;
    description = "Nix Lavr";
    extraGroups = [
      "wheel"
      "docker"
      "networkmanager"
      "wireshark"
    ];
    packages = with pkgs; [
      tree
    ];
  };
}
