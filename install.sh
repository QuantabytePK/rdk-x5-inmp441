#!/bin/sh
# Install the INMP441 microphone overlay on the RDK X5. Run on the board as your normal user; reboot afterwards.
set -e
cd "$(dirname "$0")"
command -v dtc >/dev/null || sudo apt-get install -y device-tree-compiler
dtc -@ -q -I dts -O dtb -o /tmp/rdk-x5-i2s1-inmp441.dtbo rdk-x5-i2s1-inmp441.dts
sudo cp /tmp/rdk-x5-i2s1-inmp441.dtbo /boot/overlays/
grep -q '^dtoverlay=rdk-x5-i2s1-inmp441' /boot/config.txt 2>/dev/null || echo 'dtoverlay=rdk-x5-i2s1-inmp441' | sudo tee -a /boot/config.txt >/dev/null
# The vendor blacklists the sound machine driver by default; allow it and load it at boot.
[ -f /lib/modprobe.d/blacklist-hobot-audio-common.conf ] && sudo mv /lib/modprobe.d/blacklist-hobot-audio-common.conf /lib/modprobe.d/blacklist-hobot-audio-common.conf.disabled
printf 'snd-soc-hobot-sound-machine\n' | sudo tee /etc/modules-load.d/rdk-x5-inmp441.conf >/dev/null
sudo cp rdk-x5-inmp441.service /etc/systemd/system/ && sudo systemctl daemon-reload && sudo systemctl enable rdk-x5-inmp441.service
mkdir -p ~/.config/pulse && cp pulse-default.pa ~/.config/pulse/default.pa
echo "Done. Reboot, then test with: arecord -D hw:CARD=inmp441 -f S32_LE -r 48000 -c 2 -d 5 test.wav"
