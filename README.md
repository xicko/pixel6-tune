# pixel6-tune

a magisk module for a rooted pixel 6, tested on android 17 with magisk 31.1. battery-leaning cpu/gpu caps and a few low-overhead kernel tweaks, fine on or off the charger.

it switches live: turn it off or on in magisk and its watchdog applies or undoes it within a minute, no reboot. it leaves a small launcher in `/data/adb/service.d` so this works even if it was off at boot.

## tune

a config is generated at `/data/adb/pixel6-tune.conf`

```
PRIME_MAX=2252000
MID_MAX=1999000
GPU_MAX=762000
SWAPPINESS=100
WATCH_SECS=60
```

- PRIME_MAX: x1 prime cores max in khz, stock 2802000
- MID_MAX: a76 middle cores max in khz, stock 2253000
- GPU_MAX: mali gpu max in khz, stock 848000
- SWAPPINESS: zram swappiness, stock 60
- WATCH_SECS: how often the watchdog checks, in seconds

the caps only ever pull a limit down, so thermal throttling still wins, and the watchdog puts them back after the camera or a thermal release resets them. it also turns off block iostats and quiets kernel logging.

reboot after editing the config. the module's action button in magisk shows its state and live values.

## extras

- `extras/compile-apps.sh` - compiles every user app with the speed filter (root)
- `extras/settings.sh` - 0.5x animations and no background wi-fi/bluetooth scanning (no root)

## build

```
./zip.sh
```

builds the module zip. flash it in magisk, or run `magisk --install-module <zip>` as root.
