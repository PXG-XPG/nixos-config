{ config, deploymentPath, ... }:
{
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = config.home.username;
        email = "rum66627@gmail.com";
      };
      init = {
        defaultBranch = "main";
      };
      safe = {
        # the deployment clone is owned by root; allow the normal user to run
        # git inside it
        directory = deploymentPath;
      };
    };
  };

  programs.gh = {
    enable = true;
  };

  programs.gh-dash = {
    enable = true;
  };

  programs.lazygit = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
  };
}
