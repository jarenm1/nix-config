{ config, lib, pkgs, ... }:
let
  whisperModel = pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin";
    hash = "sha256-OUIhcJzVrR9AxG5gMcphvOiJMebgiMGIKUxtWlX/p+I=";
  };

  # Canonical skills live in ~/.agents/skills/<name> so they stay live-editable.
  # Composable layout: core mechanics (video-edit) + platform visual design (video-design-*)
  # + modular per-effect skills (video-fx-*).
  videoSkills = [
    "video-edit"
    "video-design-shortform"
    "video-fx-html-cards"
    "video-fx-split"
    "video-fx-cryptic"
  ];

  mkSkillLinks =
    name:
    let
      target = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/skills/${name}";
    in
    {
      ".gemini/config/skills/${name}".source = target;
      ".claude/skills/${name}".source = target;
    };
in
{
  home.packages = [
    pkgs.ffmpeg-full
    pkgs.imagemagick
  ];

  home.sessionVariables = {
    WHISPER_MODEL = "${whisperModel}";
  };

  home.file = lib.mkMerge (
    [
      # Stable path fallback for non-login shells / agents that don't source hm-session-vars.sh
      { ".local/share/whisper/model.bin".source = whisperModel; }
    ]
    ++ map mkSkillLinks videoSkills
  );
}
