{
  flake.homeModules.fastfetch = {pkgs, ...}: {
    programs.fastfetch = {
      enable = true;
      settings = {
        logo = {
          type = "kitty-direct";
          source = "${pkgs.nixos-icons}/share/icons/hicolor/1024x1024/apps/nix-snowflake.png";
          height = 20;
          width = 50;
          padding = {
            top = 0;
            left = 1;
          };
        };
        modules = [
          "break"
          {
            type = "custom";
            format = "┌──────────────────────Hardware──────────────────────┐";
          }
          {
            type = "host";
            key = " PC";
            keyColor = "green";
          }
          {
            type = "cpu";
            key = "│ ├ ";
            keyColor = "green";
          }
          {
            type = "gpu";
            key = "│ ├󰍛 ";
            keyColor = "green";
          }
          {
            type = "memory";
            key = "│ ├󰍛 ";
            keyColor = "green";
          }
          {
            type = "disk";
            key = "└ └ ";
            keyColor = "green";
          }
          {
            type = "custom";
            format = "└────────────────────────────────────────────────────┘";
          }
          "break"
          {
            type = "custom";
            format = "┌──────────────────────Software──────────────────────┐";
          }
          {
            type = "os";
            key = " OS";
            keyColor = "red";
          }
          {
            type = "kernel";
            key = "│ ├ ";
            keyColor = "red";
          }
          {
            type = "packages";
            key = "│ ├󰏖 ";
            keyColor = "red";
          }
          {
            type = "shell";
            key = "└ └ ";
            keyColor = "red";
          }
          {
            type = "de";
            key = " DE";
            keyColor = "blue";
          }
          {
            type = "lm";
            key = "│ ├ ";
            keyColor = "blue";
          }
          {
            type = "wm";
            key = "│ ├ ";
            keyColor = "blue";
          }
          {
            type = "wmtheme";
            key = "│ ├󰉼 ";
            keyColor = "blue";
          }
          {
            type = "terminal";
            key = "└ └ ";
            keyColor = "blue";
          }
          {
            type = "custom";
            format = "└────────────────────────────────────────────────────┘";
          }
          "break"
          {
            type = "custom";
            format = "┌────────────────────Uptime / Age / DT────────────────────┐";
          }
          {
            type = "command";
            key = "  OS Age ";
            keyColor = "magenta";
            text = ''
              birth_install=$(stat -c %W /);
              current=$(date +%s);
              time_progression=$((current - birth_install));
              days_difference=$((time_progression / 86400));
              echo $days_difference days
            '';
          }
          {
            type = "uptime";
            key = "  Uptime ";
            keyColor = "magenta";
          }
          {
            type = "datetime";
            key = "  DateTime ";
            keyColor = "magenta";
          }
          {
            type = "custom";
            format = "└─────────────────────────────────────────────────────────┘";
          }
          {
            type = "colors";
            paddingLeft = 2;
            symbol = "circle";
          }
        ];
      };
    };
  };
}
