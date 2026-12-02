# System configuration

Home files in this Git repository are edited in place. The files here are copies for root-owned locations; edit these sources and run only the relevant script again:

```sh
sh ~/.local/share/arch-cfg/privacy/apply-privacy.sh  # camera rules + WirePlumber mic rule; reboot for driver blacklist
sh ~/.local/share/arch-cfg/kanata/apply-kanata.sh   # checks keymaps, then restarts keyboards; keep a fallback input method
sh ~/.local/share/arch-cfg/mihomo/apply-mihomo.sh   # uses private config from ~/arch-work/xray-config/
```

Install the needed packages and private Mihomo configuration separately before running these scripts. They do not install an OS, create users, or manage secrets. Vis, msi-fan, and the inactive keyd fallback stay in the old `arch-config` repository.
