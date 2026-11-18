{ inputs, ... }:

{
  imports = [
    inputs.pi.homeModules.default
  ];

  programs.pi.coding-agent = {
    enable = true;
    themes = [ ./nord.json ];
    rules = ./AGENTS.md;
    models = ./models.json;
    settings = {
      theme = "nord";
      defaultProvider = "9router";
      defaultModel = "ag/gemini-3.8-flash-high";
      hideThinkingBlock = false;
      quietStartup = false;
      packages = [
        "npm:@bacnh85/pi-ponytail@0.1.17"
        "npm:pi-auto-approve@0.1.1"
        "npm:pi-caveman@1.0.8"
        "npm:pi-web-access@0.35.0"
        "npm:@juicesharp/rpiv-ask-user-question@2.12.0"
        "npm:@juicesharp/rpiv-todo@2.12.0"
        "npm:billion-context@0.1.179"
        "npm:pi-cache-optimizer@2.10.5"
      ];
    };
  };
}
