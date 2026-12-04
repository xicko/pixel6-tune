# pixel6-tune

two magisk modules for a rooted pixel 6, tested on android 17 with magisk 31.1.

- `tune` - battery-leaning cpu/gpu caps and a few low-overhead kernel tweaks, fine on or off the charger
- `dock` - 24/7 charger mode, holds the battery in a window and runs the phone straight off the charger

both switch live: turn a module off or on in magisk and its watchdog applies or undoes it within a minute, no reboot. each one leaves a small launcher in `/data/adb/service.d` so this works even if it was off at boot. turn dock off before you take the phone out, so it charges to 100% again.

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

## dock

a config is generated at `/data/adb/pixel6-dock.conf`

```
CHARGE_STOP=60
CHARGE_START=55
WATCH_SECS=60
```

- CHARGE_STOP: above this it cuts charger input and drains down to it
- CHARGE_START: below this it charges back up to CHARGE_STOP
- WATCH_SECS: how often the watchdog checks, in seconds

in between, the phone runs off the charger and the battery idles. android still reports it as plugged in, so stay awake while charging keeps working. turning the module off puts it back to 0-100.

reboot after editing a config. each module's action button in magisk shows its state and live values.

## extras

- `extras/compile-apps.sh` - compiles every user app with the speed filter (root)
- `extras/settings.sh` - 0.5x animations and no background wi-fi/bluetooth scanning (no root)

## build

```
./zip.sh
```

builds one zip per module. flash it in magisk, or run `magisk --install-module <zip>` as root.
