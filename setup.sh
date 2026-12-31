#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo 'Usage: sudo ./setup.sh N'
  exit 1
fi
if [[ ! $1 =~ ^[0-9]{3}$ ]]; then
  echo 'N must be the last three digits of your registration number.' >&2
  exit 1
fi
if [[ $EUID -ne 0 ]]; then
  echo 'Run this script with sudo.' >&2
  exit 1
fi

n=$1
for team in "sales$n" "hr$n"; do
  if ! getent group "$team" >/dev/null; then
    groupadd "$team"
  fi
done

ensure_user() {
  local user=$1 team=$2
  if ! id "$user" >/dev/null 2>&1; then
    useradd -m -g "$team" -s /bin/bash "$user"
  elif ! id -nG "$user" | tr ' ' '\n' | grep -Fxq "$team"; then
    usermod -aG "$team" "$user"
  fi
}

ensure_user "ali$n" "sales$n"
ensure_user "sara$n" "sales$n"
ensure_user "omar$n" "hr$n"
ensure_user "zara$n" "hr$n"

for team in "sales$n" "hr$n"; do
  directory="/srv/$team"
  if [[ ! -e $directory && ! -L $directory ]]; then
    mkdir "$directory"
    chown "root:$team" "$directory"
    chmod 2770 "$directory"
  elif [[ -L $directory || ! -d $directory ]] ||
       [[ $(stat -c '%U:%G:%a' "$directory") != "root:$team:2770" ]]; then
    echo "Refusing to change existing $directory with unexpected ownership or permissions." >&2
    exit 1
  fi
done

if [[ ! -e /srv/backups && ! -L /srv/backups ]]; then
  mkdir /srv/backups
  chown root:root /srv/backups
  chmod 700 /srv/backups
elif [[ -L /srv/backups || ! -d /srv/backups ]] ||
     [[ $(stat -c '%U:%G:%a' /srv/backups) != 'root:root:700' ]]; then
  echo 'Refusing to change /srv/backups with unexpected ownership or permissions.' >&2
  exit 1
fi
echo "Office setup complete for $n."
