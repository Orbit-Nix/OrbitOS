# Local LLMs: an Ollama server, a web UI for it, and a native client.
#
# Not imported by any example host, it is a line you uncomment. The ports are
# opened in the firewall so other machines on your network can use the models
# too. Ollama is a large download and the first model you pull is larger still,
# so this is opt in for a reason.

{ config, pkgs, ... }:

{
  # 1. Ollama Service Setup (Modern nixpkgs syntax)
  services.ollama = {
    enable = true;

    # Updated package selection for CUDA 12 acceleration
    # (Matches MX150 / Pascal GPU support)
    package = pkgs.ollama-cuda;

    # Environment variables use environmentVariables (or env in newer unstable)
    environmentVariables = {
      OLLAMA_KEEP_ALIVE = "30m";
      OMP_NUM_THREADS = "4";
      OLLAMA_NUM_PARALLEL = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
    };
  };

  # 2. Open WebUI Setup
  services.open-webui = {
    enable = true;
    port = 14409;

    environment = {
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
      WEBUI_AUTH = "False";
      ENABLE_SIGNUP = "False";
      DO_NOT_TRACK = "True";
    };
  };

  # 3. Native Desktop & CLI Tools
  environment.systemPackages = with pkgs; [
    ollama
    alpaca # GTK4 desktop client for Ollama
  ];

  # 4. Open Local Ports (Optional)
  networking.firewall.allowedTCPPorts = [
    11434
    14409
  ];
}
