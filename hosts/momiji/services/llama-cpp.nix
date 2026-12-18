{ rolling, ... }:
let
  common = {
    # engram on SSD, not in VRAM
    load-mode = "mmap";
    lazy-mode = "on";
    override-tensor = "per_layer_token_embd=CPU";

    # MTP speculative decoding
    spec-type = "draft-mtp";
    spec-draft-n-max = "2";

    n-gpu-layers = "999";
    flash-attn = "on";
    parallel = "1";
    ctx-size = "54016";

    # Unsloth thinking-mode defaults
    temp = "1.0";
    top-p = "0.95";
    top-k = "20";
    min-p = "0.0";
  };
in
{
  services.llama-cpp = {
    enable = true;
    package = rolling.llama-cpp.override { cudaSupport = true; };

    settings = {
      host = "::1";
      port = 8080;
      models-preset = (rolling.formats.ini { }).generate "models-preset.ini" {
        "Qwen4-35B-A3B-UD-IQ2_XXS" = common // {
          hf-repo = "unsloth/Qwen4-35B-A3B-GGUF";
          hf-file = "UD-IQ2_XXS/Qwen4-35B-A3B-UD-IQ2_XXS-00001-of-00002.gguf";
          alias = "Qwen4-35B-A3B-UD-IQ2_XXS";

          min-p = "0.01";            # IQ2_XXS recommendation
          presence-penalty = "1.5";  # IQ2_XXS recommendation
        };

        "Qwen4-35B-A3B-UD-IQ3_XXS" = common // {
          hf-repo = "unsloth/Qwen4-35B-A3B-GGUF";
          hf-file = "UD-IQ3_XXS/Qwen4-35B-A3B-UD-IQ3_XXS-00001-of-00002.gguf";
          alias = "Qwen4-35B-A3B-UD-IQ3_XXS";

          n-cpu-moe = "12"; # expert tensors of the first 12 layers stay in system RAM
          no-mmproj-offload = "true"; # vision in ram

          cache-type-k = "q8_0";
          cache-type-v = "q8_0";
        };
      };
    };
  };

  services.caddy.virtualHosts."ai.momiji.internal".extraConfig = ''
    import tls_internal_ca

    bind fd00::4
    reverse_proxy [::1]:8080
  '';
}
