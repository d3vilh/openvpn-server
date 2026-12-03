# Changelog

Changes in this fork relative to upstream [d3vilh/openvpn-server](https://github.com/d3vilh/openvpn-server) `0.5.5`.
The format follows [Keep a Changelog](https://keepachangelog.com/) and the project uses [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-01

### Changed
- Base image pinned to `alpine:3.24` (was the moving `alpine` tag).
- OpenVPN is installed from the 2.7 series (`openvpn~=2.7`); the image carried 2.6.x before.
- `build-image.sh` reads the version from the `Dockerfile` and tags `local/openvpn-server:<version>` and `latest`.
- The compose files use the locally built `local/openvpn-server` and `local/openvpn-ui` images.
- Image labels updated (maintainer, source, description).

### Added
- `validate-server.sh` (script syntax, pins, version consistency, compose files).
- `NOTICE`, `.gitattributes`.

### Removed
- Upstream funding configuration (`.github/FUNDING.yml`).

### Notes
- `build-image.sh` prints the Alpine, OpenVPN, OpenSSL and EasyRSA versions after the build.
- OpenVPN 2.7 no longer compresses outgoing data and rejects some long-deprecated options; the default `server.conf`
  of this repository uses none of them. Check `docker logs openvpn` for warnings after the first start.
- Not changed in this release: `bin/oath.sh` (2FA) and the EasyRSA scripts.
