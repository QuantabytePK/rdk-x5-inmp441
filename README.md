# INMP441 I2S microphone on the RDK X5

![INMP441 microphone on the RDK X5, made by QuantaByte](docs/og.png)

**Add a microphone to the D-Robotics RDK X5** with a cheap INMP441 I2S MEMS mic and six wires. This repository has the device tree overlay, the driver setup and the audio configuration that the RDK X5 does not ship (also searched as "RDK X5 microphone", "RDK X5 I2S mic", "INMP441 RDK X5").

The RDK X5 has an I2S port on its 40-pin header, but no official way to use it for a microphone: the I2S controller is disabled, the sound driver is blacklisted, and a plain I2S mic has no codec driver. This sets all of that up.

## Status

| | State |
|---|---|
| Overlay compiles and loads, I2S1 enabled with the X5 as clock master | works |
| Sound card `inmp441` appears, recording device opens at 48 kHz / 32-bit | works |
| PulseAudio source `i2s_mic` as the default microphone | works |
| Audio captured from a wired INMP441 | **not yet verified on hardware**: please report results |

## Wiring

| INMP441 | RDK X5 pin |
|---|---|
| SCK | 12 |
| WS | 35 |
| SD | 38 |
| VDD | 1 or 17 (3.3 V) |
| GND | any ground, e.g. 20 |
| L/R | ground (selects the left channel) |

Leave **pin 36 unconnected**: the codec driver holds it as its (unused) mode pin.

## Install

On the board:

```bash
git clone https://github.com/QuantabytePK/rdk-x5-inmp441.git
cd rdk-x5-inmp441
./install.sh
sudo reboot
```

Then record five seconds and play it back:

```bash
arecord -D hw:CARD=inmp441 -f S32_LE -r 48000 -c 2 -d 5 test.wav
```

The microphone sends on the left channel; the right channel is silent.

## How it works

1. **The overlay** (`rdk-x5-i2s1-inmp441.dts`) enables I2S1 with the X5 driving the bit and word clocks, and builds a simple sound card from it.
2. **A stand-in codec:** an INMP441 needs no setup, so the kernel's VoiceHAT codec driver is used as a plain I2S receiver. It insists on a mode GPIO, so it gets pin 36.
3. **Driver loading:** the RDK OS blacklists the sound machine driver and the VoiceHAT codec (for another HAT). The installer re-enables the first and loads the second at boot with a small service.
4. **PulseAudio:** while PulseAudio holds the card's playback side, recording fails with EINVAL. The config switches the card profile off and opens the microphone directly as the default source.

## Tested on

RDK X5 (8 GB), RDK OS 3.5.0 (Ubuntu 22.04, kernel 6.1.83).

## Related

- [rdk-x5-imx708](https://github.com/QuantabytePK/rdk-x5-imx708): Raspberry Pi Camera Module 3 on the RDK X5.
- [rdk-x5-ds3231](https://github.com/QuantabytePK/rdk-x5-ds3231): the right time on the RDK X5 without internet.
- [rdk-x5-wifi-watchdog](https://github.com/QuantabytePK/rdk-x5-wifi-watchdog): automatic recovery from RDK X5 Wi-Fi hangs.

## Author and contact

| | |
|---|---|
| Company | QuantaByte Private Limited ([quantabyte.org](https://quantabyte.org), [github.com/QuantabytePK](https://github.com/QuantabytePK)) |
| Author | Malik Zohaib Mustafa ([@zohaibcodes9642](https://github.com/zohaibcodes9642), [LinkedIn](https://www.linkedin.com/in/malikzohaibmustafa)) |
| Email | ceo@quantabyte.org |

For bugs and questions, please open an issue so that others can find the answer.

## Licence

Copyright (C) 2026 QuantaByte Private Limited. Released under GPL-2.0-only: see [LICENSE](LICENSE). Keep the copyright notice and author credit in every copy, and publish your changes if you distribute a changed version. Credit it as: "INMP441 microphone support for the RDK X5 by QuantaByte Private Limited, https://github.com/QuantabytePK/rdk-x5-inmp441".

This is an independent project, not affiliated with or endorsed by D-Robotics or TDK InvenSense. No warranty: see the licence.
