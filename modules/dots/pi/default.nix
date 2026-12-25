{ inputs, lib, ... }:

{
  imports = [
    inputs.pi.homeModules.default
  ];

  # Modul pi hanya memasang models.json kalau file belum ada, jadi file lama di
  # ~/.pi/agent menutupi versi baru selamanya. Hapus tiap activation; wrapper pi
  # memasang ulang dari store saat pertama dijalankan.
  home.activation.refreshPiModels = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rm -f "$HOME/.pi/agent/models.json"
  '';

  programs.pi.coding-agent = {
    enable = true;
    themes = [ ./nord.json ];
    rules = ./AGENTS.md;
    models = ./models.json;
    settings = {
      theme = "nord";
      defaultProvider = "omniroute";
      defaultModel = "ih/cb/deepseek-v4.1-flash";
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
