# Lab automation: three-VM VirtualBox segment with a sensor capture

This repository holds the automation for a small security lab and the evidence a run produces.

What a run does:

1. Installs VirtualBox 7.1 on the runner and downloads three guest images.
2. Builds three headless VMs: a Kali attacker, a Metasploitable target and an Ubuntu sensor.
3. Creates a **Host-Only** network with `VBoxManage hostonlyif` (10.10.10.0/24, host at 10.10.10.1) and attaches adapter 2 of all three VMs to it with promiscuous mode set to allow-all.
4. Boots them, sets static addresses, and checks reachability in both directions.
5. Starts `tshark` on the sensor interface, runs a scripted multi-stage attack from the attacker, and stops the capture.
6. Opens the capture in Wireshark on the sensor itself (virtual display) and screenshots the window.

Outputs (workflow artifacts, and committed back under `out/`, `screenshots/` and `artifacts/`):

- `artifacts/pcaps/part4-sensor.pcap` - the attack captured on the sensor interface
- `artifacts/pcaps/part4-kali.pcap` - the same attack captured on the attacker
- `screenshots/shot-wireshark-sensor.png` - Wireshark running on the sensor
- `out/03-build.txt` - every `VBoxManage` command and the resulting network settings
- `out/manifest.md` - sizes and SHA-256 of every file the run produced

Run it from Actions -> "lab-p4-sensor" -> Run workflow.
