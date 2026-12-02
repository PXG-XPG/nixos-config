# Install NixOS

> **Warning:** `install.sh` erases the target disk completely. Read it before running.

## Switch to root

```
sudo -i
```

## Check the network

```
ip a
```

## Confirm which disk you want to use

```
lsblk
```

## Pull this repository and run the install script

```
git clone https://github.com/PXG-XPG/nixos-config.git
cd nixos-config/
chmod a+x ./install.sh
./install.sh
```

## Set the passwords after installation

```
nixos-enter --root /mnt
passwd rum
passwd root
exit
shutdown -h now
```
