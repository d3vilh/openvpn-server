#!/bin/bash
# Exit immediately if a command exits with a non-zero status
# VERSION 0.4
set -e

# Benchmarking the start time get
start_time=$(date +%s)

printf "\033[1;34mBuilding OpenVPN Server Image.\033[0m\n"
# Image version is taken from the LABEL in the Dockerfile
VERSION=$(grep -E '^LABEL version=' Dockerfile | cut -d'"' -f2)
docker build --force-rm=true -t local/openvpn-server:"$VERSION" -t local/openvpn-server:latest .
printf "Built local/openvpn-server:%s\n" "$VERSION"

# Report what is inside the image, so it can be compared with the old one
printf "\033[1;34mComponent versions in the image:\033[0m\n"
docker run --rm --entrypoint sh local/openvpn-server:"$VERSION" -c \
  'cat /etc/alpine-release; openvpn --version | head -1; openssl version; /usr/share/easy-rsa/easyrsa version | grep -E "^(Version|SSL Lib)"; apk list -I 2>/dev/null | grep -E "^(openvpn|openssl|libssl3|libcrypto3|easy-rsa|oath-toolkit-oathtool|musl|lz4-libs|lzo)-[0-9]"'

# Benchmarking the end time record
end_time=$(date +%s)

# Calculate the execution time in seconds
execution_time=$((end_time - start_time))

# Calculate the execution time in minutes and seconds
minutes=$((execution_time / 60))
seconds=$((execution_time % 60))

# Print the execution time in mm:ss format
printf "\033[1;34mExecution time: %02d:%02d\033[0m (%d sec)\n" $minutes $seconds $execution_time