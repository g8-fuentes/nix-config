{ ... }: {
  services = {
    playerctld.enable = true;
    kdeconnect = {
      enable = true;
      indicator = true;
    };
  };
}
