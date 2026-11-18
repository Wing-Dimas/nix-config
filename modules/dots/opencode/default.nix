{
  pkgs,
  config,
  ...
}:

let
  jsonFormat = pkgs.formats.json { };

  opencodeConfig = {
    "$schema" = "https://opencode.ai/config.json";

    model = "9router/ag/gemini-3.8-flash-high";
    small_model = "9router/ag/gemini-3.8-flash-low";

    autoupdate = false;

    provider = {
      "9router" = {
        npm = "@ai-sdk/openai-compatible";
        name = "9router local";
        options = {
          baseURL = "http://localhost:20128/v1";
          apiKey = "sk-571d79994abc8b6b-9c8n58-5986518c";
        };
        models = {
          "ag/gemini-3.8-flash-high" = {
            name = "GFH-3.8";
            limit = {
              context = 1000000;
              output = 32000;
            };
          };
          "ag/gemini-3.8-flash-low" = {
            name = "GFL-3.8";
            limit = {
              context = 1000000;
              output = 32000;
            };
          };
        };
      };
    };
  };

# File auth.json otomatis agar provider "9router" langsung aktif di menu /models
  opencodeAuth = {
    "9router" = {
      type = "api";
      key = "9router-local";
    };
  };

  configJsonFile = jsonFormat.generate "opencode.json" opencodeConfig;
  authJsonFile = jsonFormat.generate "auth.json" opencodeAuth;

  opencodeSafe = pkgs.writeShellScriptBin "opencode" ''
    export NPM_CONFIG_PREFIX="$HOME/.npm-global"
    export PATH="$HOME/.npm-global/bin:${pkgs.nodejs_22}/bin:$PATH"

    mkdir -p "$HOME/.config/opencode"
    mkdir -p "$HOME/.local/share/opencode"

    # Salin sebagai file writable (bukan symlink read-only) agar OpenCode bisa
    # menginstal plugin @ai-sdk/openai-compatible di ~/.config/opencode
    cp -f ${configJsonFile} "$HOME/.config/opencode/opencode.json"
    chmod 644 "$HOME/.config/opencode/opencode.json"

    if [ ! -f "$HOME/.local/share/opencode/auth.json" ]; then
      cp -f ${authJsonFile} "$HOME/.local/share/opencode/auth.json"
      chmod 600 "$HOME/.local/share/opencode/auth.json"
    fi

    export OPENCODE_CONFIG="$HOME/.config/opencode/opencode.json"

    BIN_PATH="$HOME/.npm-global/lib/node_modules/opencode-linux-x64-baseline/bin/opencode"

    if [ ! -f "$BIN_PATH" ]; then
      echo "Mengunduh binary opencode-linux-x64-baseline (glibc, Non-AVX2)..."
      ${pkgs.nodejs_22}/bin/npm install -g opencode-linux-x64-baseline@latest
    fi

    exec "$BIN_PATH" "$@"
  '';
in
{
  home.packages = with pkgs; [
    opencodeSafe
    nodejs_22
  ];

  xdg.configFile."opencode/opencode.json".source =
    jsonFormat.generate "opencode.json" opencodeConfig;

  home.sessionVariables = {
    OPENCODE_CONFIG = "${config.xdg.configHome}/opencode/opencode.json";
  };
}
