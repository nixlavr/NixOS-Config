{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.neovim;
in {
  options.myHome.programs.neovim.enable = lib.mkEnableOption "Neovim";

  config = lib.mkIf cfg.enable {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      extraPackages = with pkgs; [
        lua-language-server
        clang-tools
        gopls
        nixd
        stylua
        prettierd
        vue-language-server
        typescript-language-server
        tailwindcss-language-server
        alejandra
      ];
      initLua = ''
        local legacyConfig = "${../../../home/dotfiles/nvim/config}"
        vim.opt.rtp:prepend(legacyConfig)
        dofile(legacyConfig .. "/init.lua")
        vim.cmd("packadd mini.nvim")
      '';
    };

    nix.nixPath = ["nixpkgs=${inputs.nixpkgs}"];
  };
}
