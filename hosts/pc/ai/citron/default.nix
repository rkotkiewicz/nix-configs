{
  pkgs,
  lib,
  ...
}:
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
  ]);
in
pkgs.stdenv.mkDerivation {
  pname = "citron";
  version = "0.15.0";

  # fetchgit treats a non-hex rev as a tag and cannot fetch branch names,
  # so pin to a full commit SHA; bump deliberately when tracking main.
  src = pkgs.fetchFromGitHub {
    owner = "kazuho";
    repo = "citron";
    rev = "4c3325f4d340afb235dcd2149c364047f129916f";
    hash = "sha256-XCgBMASEDtOwloZ117pGWh5u1C61MnkzEIkDDkvXU6I=";
    fetchSubmodules = true;
  };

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

  # Upstream stores the table as a Git LFS pointer; link it to the pinned store object.
  postPatch = ''
    ln -sf ${langfixV4} deps/qwen4-langfix/langfix_v4.pt
  '';

  # server.rb refuses --listen unless build/citron-ui/dist/index.html exists.
  buildPhase = ''
    runHook preBuild
    export HOME=$(mktemp -d)
    rake compile

    mkdir -p build/citron-ui/dist
    cat > build/citron-ui/dist/index.html <<'EOF'
    <!doctype html>
    <meta charset="utf-8">
    <title>Citron (headless)</title>
    <p>Citron is running without the chat UI. Use the OpenAI-compatible API under /v1.</p>
    EOF
    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    rake test
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/share/citron/bin" \
      "$out/share/citron/build/citron-native" \
      "$out/share/citron/build/citron-ui"
    cp -r lib "$out/share/citron/"
    install -m755 bin/citron bin/citron-bench "$out/share/citron/bin/"
    cp build/*.spv build/langfix.bin build/iq-tables.bin "$out/share/citron/build/"
    cp -r build/workspace "$out/share/citron/build/"
    cp build/citron-native/citron_native.so "$out/share/citron/build/citron-native/"
    cp -r build/citron-ui/dist "$out/share/citron/build/citron-ui/"

    makeWrapper ${rubyEnv}/bin/ruby "$out/bin/citron" \
      --add-flags "$out/share/citron/bin/citron"
    makeWrapper ${rubyEnv}/bin/ruby "$out/bin/citron-bench" \
      --add-flags "$out/share/citron/bin/citron-bench" \
      --prefix PATH : ${lib.makeBinPath [ rubyEnv ]}

    runHook postInstall
  '';

  meta = {
    description = "Ruby inference engine for Qwen4 on RDNA3";
    homepage = "https://github.com/kazuho/citron";
    license = lib.licenses.mit;
    mainProgram = "citron";
    platforms = [ "x86_64-linux" ];
  };
}
