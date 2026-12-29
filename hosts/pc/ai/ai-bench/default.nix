{ pkgs, ... }:
let
  pythonEnv = pkgs.python3.withPackages (
    ps: with ps; [
      lm-eval
      aiohttp
      requests
      tenacity
      langdetect
      immutabledict
    ]
  );

  # IFEval tokenizes sentences with NLTK; ship the data so it works offline.
  nltkData = pkgs.symlinkJoin {
    name = "ai-bench-nltk-data";
    paths = [
      pkgs.nltk-data.punkt
      pkgs.nltk-data.punkt-tab
    ];
  };

  aiBench = pkgs.writeShellScriptBin "ai-bench" ''
    export NLTK_DATA="${nltkData}"
    exec ${pythonEnv}/bin/python ${./.}/cli.py "$@"
  '';
in
{
  environment.systemPackages = [ aiBench ];
}
