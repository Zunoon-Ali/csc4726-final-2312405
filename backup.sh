#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || -z ${1:-} ]]; then
  echo 'Usage: sudo ./backup.sh team'
  exit 1
fi
team=$1
if [[ ! $team =~ ^[a-zA-Z0-9_-]+$ ]]; then
  echo 'Team must be a directory name under /srv.' >&2
  exit 1
fi
directory="/srv/$team"
if [[ ! -d $directory || -L $directory ]]; then
  echo "$directory does not exist"
  exit 1
fi
if [[ $EUID -ne 0 ]]; then
  echo 'Run this script with sudo.' >&2
  exit 1
fi
if [[ ! -d /srv/backups || -L /srv/backups ]] ||
   [[ $(stat -c '%U:%G:%a' /srv/backups) != 'root:root:700' ]]; then
  echo '/srv/backups must be a root-owned directory with mode 700.' >&2
  exit 1
fi

destination="/srv/backups/${team}_$(date +%F).tar.gz"
temporary=$(mktemp /srv/backups/.backup.XXXXXXXX)
trap 'rm -f -- "$temporary"' EXIT
tar -czf "$temporary" -C / "srv/$team"
chmod 600 "$temporary"
mv -f -- "$temporary" "$destination"
trap - EXIT
echo "Backup saved to $destination"
