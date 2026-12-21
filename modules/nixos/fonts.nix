{ pkgs, ... }:
{
  fonts.packages = with pkgs; [
    roboto
    roboto-serif
    inter
    nerd-fonts.commit-mono
    comic-mono
    # Video caption & stylization fonts
    montserrat
    oswald
    plus-jakarta-sans
    rubik
    fraunces
    jetbrains-mono
    noto-fonts-color-emoji
  ];
}
