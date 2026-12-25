{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Local LLM runtime for opencode (OpenAI-compatible at /v1).
  services.ollama = {
    enable = true;
    # NVIDIA GPU on this host; harmless on hosts without NVIDIA if not imported.
    # acceleration = "cuda";
    host = "127.0.0.1";
    port = 11434;
  };

  # Keep model storage explicit; default is /var/lib/ollama.
  # environment.variables.OLLAMA_HOST is not needed when using the service defaults.
}
