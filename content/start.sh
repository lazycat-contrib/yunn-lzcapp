#!/bin/sh
set -eu
umask 077
case "${YUNN_DOMAIN:-}" in
  ''|*[!a-zA-Z0-9.-]*) echo 'Invalid application domain' >&2; exit 1 ;;
esac
: "${YUNN_LICENSE_B64:?A Yunn license is required}"
case "${YUNN_PORT:-}" in
  ''|0*|*[!0-9]*|??????*) echo 'Invalid host port' >&2; exit 1 ;;
esac
if [ "$YUNN_PORT" -lt 1024 ] || [ "$YUNN_PORT" -gt 65535 ]; then
  echo 'Host port must be between 1024 and 65535' >&2
  exit 1
fi
address=$(getent ahostsv4 host.lzcapp | awk '$2 == "STREAM" { print $1; exit }')
case "$address" in
  ''|0.*|127.*|*[!0-9.]*) echo 'No usable host.lzcapp IPv4 address' >&2; exit 1 ;;
esac
test -d /music && test -r /music && test -x /music || {
  echo 'Cannot read the Music directory. Check media access.' >&2
  exit 1
}
cd /data
token=$(mktemp .license.XXXXXX)
trap 'rm -f "$token"' EXIT
printf %s "$YUNN_LICENSE_B64" | base64 -d > "$token"
unset YUNN_LICENSE_B64
test -s "$token"
mv -f "$token" license.token
trap - EXIT
cat > yunn.toml <<EOF
listen = "$address:$YUNN_PORT"
origin = "https://$YUNN_DOMAIN"
music = "/music"
data = "/data"
discovery = false
scan_interval_seconds = 900
media_cache_mib = 2048
EOF
exec /usr/local/bin/yunn-core serve /data/yunn.toml
