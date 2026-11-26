{ pkgs, ... }:
{
  # As contas ficam em ~/.config/aerc/accounts.conf, escrito pelo wizard do
  # proprio aerc no primeiro `aerc`. De proposito nao declaramos `extraAccounts`
  # aqui: config de conta pela metade (sem credencial no sops) geraria um
  # cliente que falha em silencio.
  programs.aerc = {
    enable = true;
    extraConfig = {
      ui = {
        threading-enabled = true;
        sidebar-width = 24;
        index-columns = "date<=20,name<=28,flags>=4,subject";
        timestamp-format = "2006-01-02 15:04";
        this-day-time-format = "15:04";
        dirlist-tree = true;
      };
      viewer = {
        alternatives = "text/plain,text/html";
      };
      compose = {
        file-picker-cmd = "yazi";
      };
      # cada filtro aponta para um binario garantido: bat e chafa vem do
      # core/cli, o w3m entra junto aqui embaixo.
      filters = {
        "text/plain" = "bat -fP";
        "text/html" = "w3m -T text/html -o display_link_number=1 -dump";
        "image/*" = "chafa -";
      };
    };
  };

  home.packages = [ pkgs.w3m ];
}
