#!/bin/bash
# The team of Sai Stationery
sudo groupadd -f developers
sudo groupadd -f support

sudo useradd -m -s /bin/bash asha
sudo usermod -aG developers asha
sudo useradd -m -s /bin/bash ravi
sudo usermod -aG developers ravi
sudo useradd -m -s /bin/bash meera
sudo usermod -aG support meera
sudo useradd -m -s /bin/bash imran
sudo usermod -aG support imran
sudo useradd -m -s /bin/bash sneha
sudo usermod -aG developers,support sneha
