# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:

{

  nixpkgs = {
    # You can add overlays here
    overlays = [
      (_: prev: {
        openldap = prev.openldap.overrideAttrs {
          doCheck = !prev.stdenv.hostPlatform.isi686;
        };
      })
      # Temporary: podman 5.8.0 tests assume lowercase percent-encoding;
      # mirrors nixpkgs 31234f6, remove after updating nixpkgs.
      (_: prev: {
        pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
          (_: pythonPrev: {
            podman = pythonPrev.podman.overridePythonAttrs (old: {
              patches = (old.patches or [ ]) ++ [
                (prev.fetchpatch {
                  url = "https://github.com/containers/podman-py/commit/649e91b8fd462d2c1fce54c1d905d3b11c41f7af.patch";
                  hash = "sha256-YC8hOE7z1SX7dqh71DkOk385H274Ws5trEyu6HofFGE=";
                })
              ];
            });
          })
        ];
      })
      # Temporary: fastapi 0.162 emits native OpenTelemetry spans, breaking
      # span-count tests; mirrors nixpkgs 6c26ad9, remove after updating nixpkgs.
      (_: prev: {
        pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
          (_: pythonPrev: {
            opentelemetry-instrumentation-fastapi =
              pythonPrev.opentelemetry-instrumentation-fastapi.overridePythonAttrs
                (old: {
                  disabledTestPaths = (old.disabledTestPaths or [ ]) ++ [
                    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIManualInstrumentation::test_sub_app_fastapi_call"
                    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIManualInstrumentation::test_uninstrument_app"
                    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIManualInstrumentation::test_uninstrument_app_after_instrument"
                    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIFallback::test_no_instrumentation"
                    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIHostHeaderURL::test_sub_app_fastapi_call"
                    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIHostHeaderURLNewSemconv::test_sub_app_fastapi_call"
                    "instrumentation/opentelemetry-instrumentation-fastapi/tests/test_fastapi_instrumentation.py::TestFastAPIHostHeaderURLBothSemconv::test_sub_app_fastapi_call"
                  ];
                });
          })
        ];
      })
      # Temporary: mcp 1.30.0 added OAuthClientInformationFull.issuer, breaking
      # fastmcp 3.4.7's stored-client snapshot test; remove after updating nixpkgs.
      (_: prev: {
        pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
          (_: pythonPrev: {
            fastmcp = pythonPrev.fastmcp.overridePythonAttrs (old: {
              disabledTests = (old.disabledTests or [ ]) ++ [ "test_storage_data_structure" ];
            });
          })
        ];
      })
      # If you want to use overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    config = {
      allowUnfree = true;
    };
  };

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    binfmt.emulatedSystems = [ "aarch64-linux" ];

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernel.sysctl."kernel.sysrq" = 1;

    zswap.enable = true;

    supportedFilesystems = [ "ntfs" ];

    kernelModules = [
      "amdgpu"
      "nct6775"
      "snd_hda_intel"
      "snd_hda_codec_ca0132"
    ];

    initrd.kernelModules = [ "amdgpu" ];

    kernelParams = [
      "video=card0-DP-2:3440x1440@144"
      "video=card0-HDMI-A-2:1920x1200@60,rotate=180"
    ];
  };
  networking.hostName = "pc";

  services.avahi.enable = true;

  users.groups.plugdev = { };

  services.fwupd.enable = true;

  hardware.firmware = [ pkgs.alsa-firmware ];
  hardware.cpu.amd.updateMicrocode = true;

  virtualisation.docker.enable = true;
  # Enable CUPS to print documents.
  services.printing = {
    enable = true;
    drivers = [ pkgs.hplipWithPlugin ];
  };

  security.rtkit.enable = true;

  programs.corectrl.enable = true;
  programs.ccache = {
    enable = true;
    packageNames = [ "llama-cpp" ];
  };
  nix.settings.extra-sandbox-paths = [ config.programs.ccache.cacheDir ];
  hardware.amdgpu.overdrive.enable = true;
  services.lact.enable = true;

  programs.partition-manager.enable = true;

  services.acpid.enable = true;

  programs.gamescope.enable = true;

  environment.systemPackages = with pkgs; [
    compsize
    vdpauinfo
    pciutils
    mesa-demos
    mtr
    lm_sensors
    ffmpeg_7
    vulkan-tools
    libva-utils
    inxi
    exfat
    xxd
    btop
    usbutils
    pam_u2f
    libfido2
    deploy-rs
    amdgpu_top
    sops
    exfatprogs
    kdiskmark
  ];

  programs.nix-ld.enable = true;

  nix = {
    # This will add each flake input as a registry
    # To make nix3 commands consistent with your flake
    registry = lib.mapAttrs (_: value: { flake = value; }) inputs;

    # This will additionally add your inputs to the system's legacy channels
    # Making legacy nix commands consistent as well, awesome!
    nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;

    settings = {
      # Deduplicate and optimize nix store
      auto-optimise-store = true;

      # Keep build-time outputs so local rebuilds don't re-fetch them
      keep-outputs = true;

      # Extra binary cache with better aarch64 coverage for niche packages
      substituters = [
        "https://cache.nixos.org/"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

}
