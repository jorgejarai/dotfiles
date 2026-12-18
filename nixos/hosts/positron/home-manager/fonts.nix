{
  pkgs,
  lib,
  ...
}: let
  # Fetches a handful of font files for a single family directly from the
  # google/fonts GitHub repo, instead of pulling in the ~2.7GB `google-fonts`
  # package that bundles every family together.
  fetchGoogleFont = {
    name,
    license, # "ofl", "apache", or "ufl"
    dir, # family directory name in the google/fonts repo
    files, # [ { file = "Foo[wght].ttf"; hash = "sha256-..."; } ... ]
  }:
    pkgs.runCommand "google-font-${name}" {} ''
      mkdir -p $out/share/fonts/truetype
      ${lib.concatMapStringsSep "\n" (f: ''
          cp ${pkgs.fetchurl {
            url = "https://raw.githubusercontent.com/google/fonts/main/${license}/${dir}/${f.file}";
            hash = f.hash;
          }} $out/share/fonts/truetype/${f.file}
        '')
        files}
    '';

  googleFonts = [
    # (fetchGoogleFont {
    #   name = "lexend";
    #   license = "ofl";
    #   dir = "lexend";
    #   files = [
    #     {
    #       file = "Lexend[wght].ttf";
    #       hash = "sha256-...";
    #     }
    #   ];
    # })
  ];
in {
  fonts.fontconfig.enable = true;

  home.packages = with pkgs;
    [
      nerd-fonts.blex-mono
      nerd-fonts.code-new-roman
      nerd-fonts.fira-mono
      nerd-fonts.im-writing
      nerd-fonts.iosevka
      nerd-fonts.iosevka-term
      nerd-fonts.jetbrains-mono
      nerd-fonts.noto
      nerd-fonts.symbols-only

      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
    ]
    ++ googleFonts;
}
