let
  pkgs = import <nixpkgs> { config.allowUnfree = true; };
  anki = pkgs.callPackage ./anki.nix {  setuptools = pkgs.python3Packages.setuptools;};

  nixglSrc = pkgs.runCommand "nixgl-patched" {} ''
    cp -r ${builtins.fetchTarball
      "https://github.com/nix-community/nixGL/archive/main.tar.gz"
    } $out

    chmod -R u+w $out

    sed -i '/^[[:space:]]*kernel = null;[[:space:]]*$/d' $out/nixGL.nix
  '';
   nixgl = import nixglSrc {
     inherit pkgs;
   };
 in
 {
   inherit anki;

   anki-nixgl = pkgs.writeShellScriptBin "anki" ''
     exec ${nixgl.auto.nixGLDefault}/bin/nixGL \
       ${anki}/bin/anki "$@"
   '';
 }
