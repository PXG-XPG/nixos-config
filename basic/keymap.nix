{ ... }:
{
  services.keyd = {
    enable = true;
    keyboards = {
      default = {
        # Select all keyboards
        ids = [ "*" ];
        settings = {
          main = {
	          # Map capslock to leftcontrol
            capslock = "leftcontrol";
            # Map escape to capslock
	          esc = "capslock";
	          # Map leftcontrol to escape
	          leftcontrol = "esc";
            # Hold right Alt as a navigation layer
            rightalt = "layer(fn)";
	        };
	        otherlayer = {};
	        fn = {
	          h = "left";
	          j = "down";
	          k = "up";
	          l = "right";
	          a = "end";         # right Alt + a -> end of line
	          i = "home";        # right Alt + i -> start of line
	          p = "pageup";      # right Alt + p -> PageUp
	          n = "pagedown";    # right Alt + n -> PageDown
	        };
        };
      };
    };
  };
}
