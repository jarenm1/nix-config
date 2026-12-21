{ lib, pkgs, ... }:
{
  programs.zed-editor = {
    enable = true;
    package = pkgs.zed-editor;
  };

  programs.vscode = {
    enable = true;
    package = pkgs.vscode;
  };

  programs.helix = {
    enable = true;
    settings = {
      theme = "autumn";
      editor = {
        line-number = "relative";
        cursor-shape.insert = "bar";
        soft-wrap.enable = true;
      };
    };
  };
}
