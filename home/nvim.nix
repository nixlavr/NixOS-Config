{ inputs, pkgs, ... }:
{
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
      local legacyConfig = "${./nvim/config}"
      vim.opt.rtp:prepend(legacyConfig)
      dofile(legacyConfig .. "/init.lua")
      vim.cmd("packadd mini.nvim")
    '';
  };

  nix.nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
}
