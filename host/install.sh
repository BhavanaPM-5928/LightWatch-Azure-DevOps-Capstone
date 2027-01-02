#!/bin/sh
# Safe to re-run. Assumes the Grafana apt repository is already added.
set -eu
sudo apt-get update
sudo apt-get install -y nginx unzip prometheus prometheus-node-exporter prometheus-blackbox-exporter grafana
sudo systemctl enable --now nginx prometheus prometheus-node-exporter prometheus-blackbox-exporter grafana-server
