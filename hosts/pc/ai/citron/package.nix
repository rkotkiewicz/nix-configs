{ pkgs, lib }:
let
  langfixV4 = pkgs.fetchurl {
    url = "https://media.githubusercontent.com/media/yi-sudo/qwen4-langfix/437916421358627f2f0c8b4d43002bdb8feaa6a9/langfix_v4.pt";
    hash = "sha256-XJEmQQxBNLOHU9MyPwxoSKYp/W/o/9kZYT9Py+i1BFs=";
  };
  rubyEnv = pkgs.ruby.withPackages (ps: [
    ps.webrick
    ps.rake
    ps.minitest
    ps.base64
    ps.rack
    ps.rackup
  ]);

  citriCore = pkgs.fetchFromGitHub {
    owner = "kazuho";
    repo = "citri";
    rev = "295acf5fd33800c6a5705dc2417d01bf3614a16d";
    hash = "sha256-6wm9uwik0PTMbZe3iTaWLVELvYkp73kn0FoFvUuBd2Y=";
    fetchSubmodules = true;
  };

  citriEngine = pkgs.fetchFromGitHub {
    owner = "kazuho";
    repo = "citri-qwen4-rx7900xtx";
    rev = "0d22e4bf278b8663312805eb6a28eb60626629f6";
    hash = "sha256-3oit619O9e1meMQmWmDkQ6tclOCLDUjfUPO5k4STSQ8=";
    fetchSubmodules = true;
  };
in
pkgs.stdenv.mkDerivation {
  pname = "citri-qwen4";
  version = "0.1.0";

  nativeBuildInputs = with pkgs; [
    cmake
    gnumake
    rubyEnv
    shaderc # provides glslc
    pkg-config
    unzip
    makeWrapper
  ];

  buildInputs = with pkgs; [
    vulkan-loader
    vulkan-headers
    spirv-tools
  ];

  dontConfigure = true;

  unpackPhase = ''
    runHook preUnpack
    cp -r ${citriCore} core
    cp -r ${citriEngine} engine
    chmod -R +w core engine
    runHook postUnpack
  '';

  buildPhase = ''
    runHook preBuild
    export HOME=$(mktemp -d)

    # 1. Build engine
    cd engine
    ln -sf ${langfixV4} deps/qwen4-langfix/langfix_v4.pt
    rake compile
    cd ..

    # 2. Setup core with headless UI stub (avoids offline CMake download failure)
    cd core
    mkdir -p build/citri-ui/dist
    cat > build/citri-ui/dist/index.html <<'EOF'
    <!doctype html>
    <meta charset="utf-8">
    <title>Citri (headless)</title>
    <p>Citri is running without the chat UI. Use the OpenAI-compatible API under /v1.</p>
    EOF
    cd ..

    runHook postBuild
  '';

  doCheck = false;

  installPhase = ''
    runHook preInstall

    # Install core
    mkdir -p "$out/share/citri/bin" "$out/share/citri/lib" "$out/share/citri/build/citri-ui"
    cp -r core/bin/* "$out/share/citri/bin/"
    cp -r core/lib/* "$out/share/citri/lib/"
    cp -r core/build/citri-ui/dist "$out/share/citri/build/citri-ui/"

    # Install engine
    mkdir -p "$out/share/citri-engine/lib" "$out/share/citri-engine/build"
    cp -r engine/lib/* "$out/share/citri-engine/lib/"
    cp -r engine/build/*.spv engine/build/langfix.bin engine/build/iq-tables.bin "$out/share/citri-engine/build/" 2>/dev/null || true
    if [ -d "engine/build/citri-native" ]; then
      mkdir -p "$out/share/citri-engine/build/citri-native"
      cp -r engine/build/citri-native/* "$out/share/citri-engine/build/citri-native/"
    fi
    if [ -d "engine/build/workspace" ]; then
      cp -r engine/build/workspace "$out/share/citri-engine/build/"
    fi

    # Wrapper script
    makeWrapper ${rubyEnv}/bin/ruby "$out/bin/citri" \
      --add-flags "$out/share/citri/bin/citri" \
      --add-flags "-I" \
      --add-flags "$out/share/citri-engine/lib"

    runHook postInstall
  '';

  meta = {
    description = "Citri runtime with Qwen4 engine for RDNA3";
    homepage = "https://github.com/kazuho/citri";
    license = lib.licenses.mit;
    mainProgram = "citri";
    platforms = [ "x86_64-linux" ];
  };
}
