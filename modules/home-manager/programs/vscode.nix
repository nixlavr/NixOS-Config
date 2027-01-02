{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.vscode;
in {
  options.myHome.programs.vscode = {
    enable = lib.mkEnableOption "VS Code";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    stylix.targets.vscode.enable = cfg.stylix.enable;

    programs.vscode = {
      enable = true;
      profiles.default = {
        extensions = with pkgs.vscode-extensions; [
          ms-azuretools.vscode-docker
          golang.go
          bradlc.vscode-tailwindcss
          pkief.material-icon-theme
          jnoortheen.nix-ide
        ];

        userSettings = {
          "terminal.integrated.defaultProfile.linux" = "zsh";
          "terminal.integrated.profiles.linux" = {
            zsh.path = lib.getExe pkgs.zsh;
          };

          "editor.fontFamily" = lib.mkForce "JetBrainsMono Nerd Font";
          "editor.lineHeight" = lib.mkForce 1.9;
          "editor.fontSize" = lib.mkForce 15;
          "files.autoSave" = "afterDelay";
          "workbench.startupEditor" = "none";
          "workbench.layoutControl.enabled" = false;
          "workbench.sideBar.location" = "left";
          "editor.fontLigatures" = false;
          "editor.minimap.enabled" = false;
          "workbench.activityBar.location" = "bottom";
          "window.commandCenter" = false;
          "chat.commandCenter.enabled" = false;
          "workbench.iconTheme" = "material-icon-theme";
          "json.schemas" = [];
          "explorer.confirmDragAndDrop" = false;
          "editor.formatOnSave" = true;
          "editor.formatOnPaste" = true;
          "editor.cursorBlinking" = "expand";
          "editor.cursorSmoothCaretAnimation" = "on";
          "editor.hideCursorInOverviewRuler" = true;
          "editor.multiCursorMergeOverlapping" = false;
          "editor.codeLensFontSize" = 12;
          "debug.console.fontSize" = lib.mkForce 17.0;
          "nix.enableLanguageServer" = true;
          "nix.serverPath" = "nixd";
          "nixd.formatting.command" = ["alejandra"];
          "nixd.options" = {
            "nixos.expr" = ''(builtins.getFlake "/home/lavr/.system").nixosConfigurations.Niri.options'';
            "home-manager.expr" = ''(builtins.getFlake "/home/lavr/.system").homeConfigurations.lavr.options'';
          };
        };
      };
    };
  };
}
