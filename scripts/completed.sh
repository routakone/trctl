#!/bin/bash
set -eu

PATH=/usr/bin
cfgpath=/etc/trctl/completed.toml

. /etc/trctl/completed.conf

. /usr/lib/trctl/logging.sh

name=$TR_TORRENT_NAME
hsh=$TR_TORRENT_HASH

errok=0

error() {
  log error "$1"
  errok=1
  exit 1
}

checkstatus() {
  err=$?
  if [ $err != 0 ] && [ $errok = 0 ]; then
    log error "terminating on error: $err"
  fi
}

# Mails the name of the torrent with the subject $1.
notify() {
  local subject="$1" msg
  msg=$name
  if [ -z "${mailuser:-}" ]; then
    return 0
  fi

  # sendmail does not properly escape utf-8
  # does not work with no new privileges
  printf '%s\n' "$msg" | mail -S mime-encoding=8bit -n -s "$subject" "$mailuser"
  #log notice "$subject: $msg"
}

trap checkstatus 0

logged=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --systemd)
      export shlib_systemd=1
      ;;
    --logged)
      logged=1
      ;;
    *)
      error "unknown arg: $1"
      ;;
  esac
  shift
done

if [ "$logged" = 0 ]; then
  exec systemd-cat -p notice -t completed --level-prefix=yes bash "$0" "$@" --systemd --logged
fi

# A torrent that already is in one of the destinations stays there.
for dst in "${destinations[@]}"; do
  if [ "${TR_TORRENT_DIR:-}" -ef "$dst" ] || [ "${TR_TORRENT_DIR:-}" -ef "$dst/$hsh" ]; then
    log notice "already in $dst: $name"
    exit 0
  fi
done

err=0
for dst in "${destinations[@]}"; do
    err=0
    trctl --config "$cfgpath" --yes mv --hsh "$hsh" --destination "$dst" || err=$?
    [ $err = 3 ] || break
    log warn "Not enough space in $dst"
done

# Only after the move, so that a mail that cannot be sent does not stop it.
if [ $err = 0 ]; then
    notify "Torrent completed" || log warn "could not send the mail"
else
    notify "Torrent completed but not moved" || log warn "could not send the mail"
fi
exit $err
