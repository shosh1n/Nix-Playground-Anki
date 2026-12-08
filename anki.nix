{
  pkgs,
  fetchFromGitHub,
  lame,
  rustPlatform,
  lib,
  fetchYarnDeps,
  cargo,
  rustc,
  n2,
  just,
  fixup-yarn-lock,
  writeShellScriptBin,
  stdenv,
  yarn,
  nodejs,
  yarn-berry_4,
  writableTmpDirAsHomeHook,
  rsync,
  glib,
  openssl,
  uv,
  python3Packages,
  mpv-unwrapped,
  setuptools,
  qt6,
  runCommand,
  python3,
  jq,
  fetchurl,
  protobuf_31,
  imagemagick,
  wrapGAppsHook3,
  installShellFiles,
  mesa,
  nixosTests,
}:
# use a temp derivation(?)<2026-09-22 Di>.

let
  yarn-berry = pkgs.callPackage ./yarn-berry-4.14.1.nix {};
  version = "26.09.3";
  #yarnHash = "sha256-qT+N82wIv7I+gMGD86iRjQRhNbcqh9XOrnpPbLI+DXM=";
  #yarnHash = "sha256-AKdJdPKR5QCLUVlVl4LsUUz5Y+d0PesFBbcJxGe3ToM=";
  #yarnHash = lib.fakeHash;
  yarnHash = "sha256-qT+N82wIv7I+gMGD86iRjQRhNbcqh9XOrnpPbLI+DXM=";
  cargoHash = "sha256-2atsCtbtS+0T1h+KqUXI3aGHJFQbQsIaCXSi5KFUz5E=";
  gitHash = "sha256-N55F8dDDRrCmA8GYP2QtfNs6QQrKhY7D2+yJO+4pqss=";
  src = (fetchFromGitHub {
    owner = "ankitects";
    rev = "${version}";
    repo = "anki";
    #hash = "B/mnSz8iYfFqcqCxsQOytVIoM8FC8ZDLkvU08Z94c5A=";
    hash = gitHash;
    fetchSubmodules = true;
  }).overrideAttrs(old: {
    GIT_CONFIG = 1;
    GIT_CONFIG_KEY_0 = "url.https://github.com/.insteadOf";
    GIT_CONFIG_VALUE_0 = "git@github.com:";
  });
  noInstallYarn = writeShellScriptBin "yarn" ''
    [[ "$1" == "install" ]] && exit 0
    exec ${yarn}/bin/yarn "$@"
  '';
ankiCorepack = writeShellScriptBin "corepack" ''
  if [[ "$1" == "enable" && "$2" == "yarn" ]]; then
    mkdir -p "$ANKI_COREPACK_BIN_DIR"

    ln -sf ${lib.getExe noInstallYarn} \
      "$ANKI_COREPACK_BIN_DIR/yarn"

    ln -sf ${lib.getExe noInstallYarn} \
      "$ANKI_COREPACK_BIN_DIR/yarnpkg"

    exit 0
  fi

  exec ${nodejs}/bin/corepack "$@"
'';
   briefcaseWheel = fetchurl {
    url = "https://github.com/beeware/briefcase/releases/download/v0.4.5/briefcase-0.4.5-py3-none-any.whl";
    hash = "sha256-D9BlA7A7+7UvsTE31JeR4MaGuzw5yb2QHjXr8943qio=";
   };
  complexipyWheel = fetchurl {
    url = "https://files.pythonhosted.org/packages/6c/57/46c8ae2a2265929be87c1fcf7576435303268a8ee1ac4040dfd059945a94/complexipy-5.6.1-cp314-cp314-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
    hash = "sha256-ek81WadN8rftBzihvfLGT/sdAg8RusuWlzq3waU6P/A=";
  };

  preCommitWheel = fetchurl {
    url = "https://files.pythonhosted.org/packages/45/e2/bbb7129c9e7999a6b8ee9cca3b66486c25c423ab5a75f34071798b74ce94/pre_commit-4.6.2-py2.py3-none-any.whl";
    hash = "sha256-4t3pp107zhG9ODHCbRNN8AooA8HYGL5qA4PD3Nol3E4=";
  };

typesWerkzeugWheel = fetchurl {
  url = "https://files.pythonhosted.org/packages/4a/c1/eaf8426126eafa46d649afb2fddede327043fbc2e84021b8b09a7fa15115/types_Werkzeug-1.0.9-py3-none-any.whl";
  hash = "sha256-GUvVcVoTxZjwXGPopzkyhldZCUO86UHoo2Gaa11KVOw=";
};
  pyChromeDevTools = python3Packages.buildPythonPackage rec {
    pname = "PyChromeDevTools";
    version = "1.0.4";


    src = fetchurl {
      url = "https://files.pythonhosted.org/packages/source/P/PyChromeDevTools/PyChromeDevTools-${version}.tar.gz";
      hash = "sha256-zJ5VLyIDL85IrjET67YuE47V4eoSYBH9QyYrcHWXDw8=";
    };

    format = "setuptools";
  };
typesWaitressWheel = fetchurl {
  url = "https://files.pythonhosted.org/packages/8f/76/9892eacf410bf177167257284afbe9fb565d98f8905e29246f31f57463c6/types_waitress-3.0.1.20260724-py3-none-any.whl";
  hash = "sha256-vL60/T1+hk4ijJvqAVgKyrDZrdsQ/8jTe5FKYloT/DQ=";
};
typesPywin32Wheel = fetchurl {
  url = "https://files.pythonhosted.org/packages/81/53/9c90587245adee3a73af4b8c5374dcfb1f3f0d710d1ab139dfe35dd7258e/types_pywin32-312.0.0.20260827-py3-none-any.whl";
  hash = "sha256-8iWA4NWcnOozzxcjlqf7LxmpNMPrgjcLt0ypj449tx4=";
};
typesOrjsonWheel = fetchurl {
  url = "https://files.pythonhosted.org/packages/55/84/b34abd2d08381c5113e475908a1d79d27dc9a15f669213cee4ca03d1a891/types_orjson-3.6.2-py3-none-any.whl";
  hash = "sha256-Iu6aeSNrawv7NaBoTt7WKtkwqIpWeX+jxEmwJs99v+Q=";
};

typesFlaskCorsWheel = fetchurl {
  url = "https://files.pythonhosted.org/packages/ba/bc/88f077fde1b3139b714e99db06ed592ecf4fa1b6cbfb54eec50a966f7ecb/types_flask_cors-6.0.3.20260712-py3-none-any.whl";

  hash = "sha256-MI7PplwXq8We2+10JY0kCZyC9elMsbxPMBYxPfTl5PA=";
};
typesFlaskWheel = fetchurl {
  url = "https://files.pythonhosted.org/packages/60/6c/a98a0c29c39d8a6283ac704f3d36f0d570d8dee931e9d46d6cc60d436bec/types_Flask-1.1.6-py3-none-any.whl";
  hash = "sha256-arippeJYt2U51lL2NBQIhnKYVQsZuB8OQekWgl/DkIc=";
};

librtWheel = fetchurl {
  url = "https://files.pythonhosted.org/packages/95/82/01940e40b83c43a546c4a3c896cf34ca272a9690899d55914e4827b3dcce/librt-0.15.0-cp314-cp314-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
  hash = "sha256-1Me6y3CTDz0KVvTs8b5HSh8NlBsB3XO3VvPCVtQsuHk=";
};
pythonDeps = (with python3Packages; [
     # anki (pylib) runtime deps
      decorator
      distro
      markdown
      orjson
      protobuf
      requests
      typing-extensions
      # aqt runtime deps
      beautifulsoup4
      flask
      jsonschema
      pip-system-certs
      pyqt6
      pyqt6-sip
      pyqt6-webengine
      send2trash
      waitress
      annotated-doc
      anyio
      arrow
      asgiref
      binaryornot
      #briefcase
      # build-system deps
      editables
      hatchling
      pathspec
      pluggy
      setuptools
      trove-classifiers
      build
      chardet
      cookiecutter
      gitpython
      httpx
      platformdirs
      psutil
      python-dateutil
      rich
      tenacity
      tomli-w
      truststore
      wheel
      iniconfig
      markdown-it-py

      # transitive deps
      attrs
      blinker
      certifi
      charset-normalizer
      types-click
      types-decorator
      click
      types-requests
      types-protobuf
      types-mock
      types-markupsafe
      types-markdown
      types-jinja2
      typer
      idna
      itsdangerous
      jinja2
      jsonschema-specifications
      markupsafe
      packaging
      pip
      pysocks
      referencing
      rpds-py
      soupsieve
      urllib3
      werkzeug
      wrapt
      cfgv
      cogapp
      coverage
      distlib
      filelock
      gitdb
      h11
      httpcore
      identify
      mdurl
      websocket-client
      virtualenv
      tzdata
      typer
      tomli
      text-unidecode
      smmap
      six
      shellingham
      ruff
      mock
      mypy
      mypy-extensions
      mypy-protobuf
      nodeenv
      pygments
      pyproject-hooks
      pytest
      pytest-mock
      python-discovery
      python-slugify
      pyyaml
      ast-serialize
    ]) ++ [
      pyChromeDevTools
    ];
uvWheels = runCommand "uv-wheels" { } (
    ''
      mkdir -p $out
    ln -s ${briefcaseWheel} $out/briefcase-0.4.5-py3-none-any.whl

 ln -s ${complexipyWheel} \
        $out/complexipy-5.6.1-cp314-cp314-manylinux_2_17_x86_64.manylinux2014_x86_64.whl

   ln -s ${preCommitWheel} \
      $out/pre_commit-4.6.2-py2.py3-none-any.whl
ln -s ${typesWerkzeugWheel} \
  $out/types_Werkzeug-1.0.9-py3-none-any.whl
ln -s ${typesWaitressWheel} \
  $out/types_waitress-3.0.1.20260724-py3-none-any.whl


ln -s ${typesOrjsonWheel} \
  $out/types_orjson-3.6.2-py3-none-any.whl

ln -s ${typesPywin32Wheel} \
  $out/types_pywin32-312.0.0.20260827-py3-none-any.whl

ln -s ${typesFlaskCorsWheel} \
  $out/types_flask_cors-6.0.3.20260712-py3-none-any.whl
ln -s ${typesFlaskWheel} \
  $out/types_Flask-1.1.6-py3-none-any.whl

ln -s ${librtWheel} \
  $out/librt-0.15.0-cp314-cp314-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl

    ''
    + (lib.strings.concatMapStringsSep "\n" (dep: "ln -vsf ${dep.dist}/*.whl $out") pythonDeps)
);

in



 python3Packages.buildPythonApplication(finalAttrs: {

outputs = [
    "out"
    "doc"
    "man"
    "lib"
  ];
  inherit src version;

  pyproject = false;
  patches = [
    ./yarn-4.14-support.patch
    ./skip-formatting-python-code.patch
    ./disable-auto-update.patch
            ];
  dontValidateYarnLock = true;
  pname = "anki";
  postPatch = ''
      mkdir -p .git
      mkdir -p out
      echo "nixbuild" > out/buildhash
    '';
  YARN_ENABLE_NETWORK = "0";
  YARN_ENABLE_OFFLINE_MODE = "1";
  missingHashes = ./missing-hashes.json;
    offlineCache = yarn-berry.fetchYarnBerryDeps {
      inherit (finalAttrs) src missingHashes patches;
      hash = yarnHash;
    };

  cargoDeps = rustPlatform.importCargoLock {
    lockFile = "${src}/Cargo.lock";
    outputHashes = {
      "linkcheck-0.4.1" = "lnQTjwhIJpbdFscOP9fAZcLsqJNHU/AwcTjENbmEmR8=";
      "percent-encoding-iri-2.2.0" = "kCBeS1PNExyJd4jWfDfctxq6iTdAq69jtxFQgCCQ8kQ=";
    };
  };


  nativeBuildInputs = [
                        qt6.wrapQtAppsHook
                        yarn-berry.yarnBerryConfigHook
                        cargo
                        installShellFiles
                        rustPlatform.cargoSetupHook
                        n2
                        just
                        nodejs
                        writableTmpDirAsHomeHook
                        rsync
                        uv
                        python3Packages.setuptools
                        python3Packages.mypy-protobuf
                        jq
                        imagemagick
                      ]   ++ lib.optional stdenv.hostPlatform.isLinux wrapGAppsHook3;
  buildInputs = [
    qt6.qtbase
    qt6.qtsvg
    qt6.qtmultimedia
    qt6.qtwebengine
  ] ++ lib.optional stdenv.hostPlatform.isLinux qt6.qtwayland;
 checkFlags = [
    # this test is flaky, see https://github.com/ankitects/anki/issues/3619
    # also remove from anki-sync-server when removing this
    "--skip=deckconfig::update::test::should_keep_at_least_one_remaining_relearning_step"
  ];


  nativeCheckInputs = with python3Packages; [
    pytest
    mock
    astroid
  ];
    dontUseNinjaInstall = false;
    dontWrapQtApps = true;
    dontWrapGApps = stdenv.hostPlatform.isLinux;
    env = {
      RELEASE = true;
      OFFLINE_BUILD = "1";
      PROTOC_BINARY = lib.getExe protobuf_31;

      RUST_BACKTRACE = "full";
      RUST_LOG = "debug";

      NODE_BINARY = lib.getExe nodejs;

      UV_NO_MANAGED_PYTHON = "1";
      UV_SYSTEM_PYTHON = true;
      UV_BINARY = lib.getExe uv;
      UV_OFFLINE = "1";
      UV_FIND_LINKS = "${uvWheels}";
      UV_PYTHON_DOWNLOADS = "never";

      PYTHON_BINARY = lib.getExe python3;
    };

  configurePhase = ''
    runHook preConfigure
    runHook postConfigure
    '';

  buildPhase = ''
    echo ${python3.version} > .python-version

    strip_versions() { sed 's/==[0-9][^ ;]*//g'; }
    mkdir -p ./out/pyenv
    uv export --no-dev | strip_versions > requirements.txt
    uv pip install --prefix ./out/pyenv -r requirements.txt

    uv export --project qt --extra qt --extra audio \
      --no-emit-package "pyqt6-qt6" \
      --no-emit-package "pyqt6-webengine-qt6" \
      | strip_versions > requirements.txt
    uv pip install --prefix ./out/pyenv -r requirements.txt
    uv export --project pylib | strip_versions > requirements.txt
    uv pip install --prefix ./out/pyenv -r requirements.txt

    mkdir -p ./out/pyenv/bin
    ln -sf $PYTHON_BINARY ./out/pyenv/bin/python
    ln -sf ${lib.getExe python3Packages.mypy-protobuf} ./out/pyenv/bin/protoc-gen-mypy

    mv node_modules out

    patchShebangs ./ninja

    export PYTHONPATH=$PYTHONPATH:$PWD/out/pyenv/${python3.sitePackages}

    jq 'del(.packageManager)' package.json > package.json.tmp && mv package.json.tmp package.json
    export ANKI_COREPACK_BIN_DIR="$PWD/out/extracted/node/bin"
    export PATH="${ankiCorepack}/bin:$PATH"
    YARN_BINARY="${lib.getExe noInstallYarn}" PIP_USER=1 \
    ./ninja -j4 build wheels
  '';

 checkPhase =
    let
      disabledTestsString =
        lib.pipe
          [
            # assumes / is not writeable, somehow fails on nix-portable brwap
            "test_create_open"
          ]
          [
            (lib.map (test: "not ${test}"))
            (lib.concatStringsSep " and ")
            lib.escapeShellArg
          ];
   in
    ''
      runHook preCheck
      export PYTHONPATH=$PYTHONPATH:$PWD/out/pyenv/${python3.sitePackages}
      ANKI_TEST_MODE=1 PYTHONPATH=$PYTHONPATH:$PWD/out/pylib \
        pytest -p no:cacheprovider pylib/tests -k ${disabledTestsString}
      ANKI_TEST_MODE=1 PYTHONPATH=$PYTHONPATH:$PWD/out/pylib:$PWD/pylib:$PWD/out/qt \
        pytest -p no:cacheprovider qt/tests -k ${disabledTestsString} --ignore qt/tests/test_installer.py
      runHook postCheck
    '';
  installPhase = ''
    runHook preInstall

    mkdir -p $lib $out
    uv pip install out/wheels/*.whl --prefix $lib
    # remove non-anki bins from dependencies
    find $lib/bin -type f ! -name "anki*" -delete
    # and put bin into $out so people can access it. Leave $lib separate to avoid collisions, see
    # https://github.com/NixOS/nixpkgs/issues/438598
    mv $lib/bin $out/bin
    ankilinux='qt/installer/linux-template/{{ cookiecutter.format }}/{{ cookiecutter.app_name }}'

    install -D -t $out/share/applications "$ankilinux"/anki.desktop
    install -D -t $doc/share/doc/anki README* LICENSE*
    install -D -t $out/share/mime/packages "$ankilinux"/anki.xml

    mkdir -p $out/share/icons/hicolor/{32x32,128x128}/apps
    magick "$ankilinux"/anki.xpm $out/share/icons/hicolor/32x32/apps/anki.png
    magick "$ankilinux"/anki.png -resize 128x128 $out/share/icons/hicolor/128x128/apps/anki.png
    installManPage "$ankilinux"/anki.1
    runHook postInstall
  '';

  preFixup = ''
    makeWrapperArgs+=(
      ${lib.optionalString stdenv.hostPlatform.isLinux ''"''${gappsWrapperArgs[@]}"''}
      "''${qtWrapperArgs[@]}"
      --prefix PATH ':' "${lame}/bin:${mpv-unwrapped}/bin"
      --prefix PYTHONPATH ':' "$lib/${python3.sitePackages}"
    )
  '';
  passthru = {
   tests.anki-sync-server = nixosTests.anki-sync-server;
  };

  meta = {
    description = "Spaced repetition flashcard program";
    mainProgram = "anki";
    longDescription = ''
      Anki is a program which makes remembering things easy. Because it is a lot
      more efficient than traditional study methods, you can either greatly
      decrease your time spent studying, or greatly increase the amount you learn.

      Anyone who needs to remember things in their daily life can benefit from
      Anki. Since it is content-agnostic and supports images, audio, videos and
      scientific markup (via LaTeX), the possibilities are endless. For example:
      learning a language, studying for medical and law exams, memorizing
      people's names and faces, brushing up on geography, mastering long poems,
      or even practicing guitar chords!
    '';
    homepage = "https://apps.ankiweb.net";
    changelog = "https://github.com/ankitects/anki/releases/tag/${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    inherit (mesa.meta) platforms;
  };

})
