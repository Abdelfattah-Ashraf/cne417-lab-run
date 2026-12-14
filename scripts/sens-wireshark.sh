#!/bin/bash
# runs on the sensor: open the part 4 capture in Wireshark on a virtual display and screenshot it
export DEBIAN_FRONTEND=noninteractive
echo "=== install"
sudo apt-get update -qq > /tmp/ws-install.log 2>&1
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends wireshark-qt xvfb xdotool imagemagick >> /tmp/ws-install.log 2>&1
echo "install_rc=$?"
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends wireshark >> /tmp/ws-install2.log 2>&1
echo "install2_rc=$?"
command -v wireshark || command -v wireshark-qt || echo "NO_WIRESHARK"
command -v import || echo "NO_IMPORT"
apt-cache policy wireshark wireshark-qt 2>&1 | head -14
echo "--- install log tail"; tail -12 /tmp/ws-install.log; tail -6 /tmp/ws-install2.log
echo "=== capture file"
ls -l /tmp/part4-sensor.pcap
sudo chmod a+r /tmp/part4-sensor.pcap
echo "=== start the virtual display"
pkill Xvfb 2>/dev/null; sleep 1
Xvfb :99 -screen 0 1600x1000x24 > /tmp/xvfb.log 2>&1 &
sleep 4
export DISPLAY=:99
echo "=== open the capture"
wireshark -o "gui.window_title:part4-sensor.pcap on Ubuntu-Sensor" /tmp/part4-sensor.pcap > /tmp/wireshark.log 2>&1 &
for i in $(seq 1 30); do
  sleep 3
  WID=$(xdotool search --name 'part4-sensor' 2>/dev/null | head -1)
  [ -n "$WID" ] && break
done
echo "window=$WID"
xdotool search --name '.' 2>/dev/null | while read w; do echo "$w :: $(xdotool getwindowname "$w" 2>/dev/null)"; done
if [ -n "$WID" ]; then
  xdotool windowactivate "$WID" 2>/dev/null; sleep 3
  import -window "$WID" /tmp/shot-wireshark-sensor.png
else
  import -window root /tmp/shot-wireshark-sensor.png
fi
echo "shot_rc=$?"
ls -l /tmp/shot-wireshark-sensor.png
echo "=== tail of the wireshark log"; tail -5 /tmp/wireshark.log
pkill wireshark 2>/dev/null; pkill Xvfb 2>/dev/null
