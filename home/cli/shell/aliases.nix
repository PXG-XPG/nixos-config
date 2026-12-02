{ ... }:
{
  # Aliases shared by all shells; change them in one place
  _module.args.commonAliases = {
    su = "su -";
    mv = "mv -i";
    cp = "cp -i";
    grep = "grep --color=auto";
    ff = "fastfetch";
    ".." = "cd ..";
    "..." = "cd ../..";
  };
}
