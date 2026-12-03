#!/bin/bash
# Pre-release checks for the openvpn-server image sources. Run from the repository root: ./validate-server.sh
# Does not need Docker. Exit code 0 = all checks passed.
cd "$(dirname "$0")" || exit 1
fail=0
ok()   { printf '  [ ok ] %s\n' "$1"; }
bad()  { printf '  [FAIL] %s\n' "$1"; fail=1; }

echo "Shell syntax"
for f in docker-entrypoint.sh build-image.sh backup.sh checkpsw.sh fw-rules.sh bin/*.sh; do
  [ -f "$f" ] || continue
  if head -1 "$f" | grep -q 'bash'; then sh_cmd=bash; else sh_cmd=sh; fi
  if $sh_cmd -n "$f" 2>/dev/null; then ok "$f"; else bad "$f does not parse"; fi
done

echo "Dockerfile"
grep -qE '^FROM alpine:[0-9]+\.[0-9]+' Dockerfile && ok "base image is pinned to an Alpine release" || bad "FROM must be alpine:<major.minor>"
grep -q '"openvpn~=2.7"' Dockerfile && ok "openvpn held to the 2.7 series" || bad 'openvpn must be installed as "openvpn~=2.7"'
ver=$(grep -E '^LABEL version=' Dockerfile | cut -d'"' -f2)
[ -n "$ver" ] && ok "image version $ver" || bad "LABEL version missing"
grep -q "^## \[$ver\]" CHANGELOG.md && ok "CHANGELOG has an entry for $ver" || bad "CHANGELOG.md has no section for $ver"
grep -q "local/openvpn-server:$ver" docker-compose.yml && ok "docker-compose.yml uses local/openvpn-server:$ver" || bad "docker-compose.yml image tag does not match $ver"

echo "Compose files"
for f in docker-compose.yml docker-compose-no-ui.yml; do
  if python3 -c "import sys,yaml; yaml.safe_load(open('$f'))" 2>/dev/null; then ok "$f parses"; else
    python3 -c "import yaml" 2>/dev/null && bad "$f is not valid YAML" || ok "$f (YAML module missing, skipped)"; fi
done

echo "Repository hygiene"
[ -f LICENSE ] && [ -f NOTICE ] && ok "LICENSE and NOTICE present" || bad "LICENSE or NOTICE missing"
[ ! -e .github/FUNDING.yml ] && ok "no upstream funding file" || bad ".github/FUNDING.yml still present"
grep -rn --include='*.md' --include='*.yml' --include='*.sh' -i 'buymeacoffee\|patreon' . 2>/dev/null | grep -v validate-server.sh | grep -q . && bad "donation links found" || ok "no donation links"

echo
[ $fail -eq 0 ] && echo "ALL CHECKS PASSED" || { echo "CHECKS FAILED"; exit 1; }
