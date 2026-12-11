#!/usr/bin/env bash


while [ ! -f /tmp/background_ready ]; do sleep 0.1; done

clear

# Display SYSTEM ONE initialization and Helm output
echo -e "\e[1;36m"
cat /tmp/background.log

# Display scenario banner
echo -e "\e[1;32m"
cat /tmp/banner.txt

echo -e "\n⚡Env Ready⚡\e[0m\n"


