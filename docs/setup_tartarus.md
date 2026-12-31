When setting up, `sudo apt install ssh vim run-one`.

In `/home/tartarus/`, create `mount.sh` (adjust sda1 to whatever lsblk shows for the mountpoint)

```sh
#!/usr/bin/env bash
sudo cryptsetup luksOpen /dev/sda1 storage && sudo mount /dev/mapper/storage /mnt/storage
```

Then create the mount point

```sh
sudo mkdir /mnt/storage && sudo chown tartarus:tartarus /mnt/storage -R && touch /mnt/storage/.not-mounted
```

Then copy `tartarus_backup.sh` from src/ here into tartarus home.

```sh
chmod +x *.sh; ./mount.sh
```

Edit the crontab, adding the following line:

```
0 0 * * * run-one /home/tartarus/tartarus_backup.sh
```

Last, add daedalus to the ssh config, and then `ssh-copy-id daedalus` so we can ssh there without a password.
