#!/bin/sh
# The digest-pinned 4.3.2 image already includes the fixes previously overlaid on 4.3.1.
set -eu
bundled=$1
previous=$2
count=0
while IFS='|' read -r name url checksum; do
  case "$name" in ''|'#'*) continue ;; esac
  case "$name" in *'/'*|*'..'*) exit 1 ;; esac
  case "$url" in https://repo.maven.apache.org/maven2/*) ;; *) exit 1 ;; esac
  test -f "/opt/kafka/libs/$name"
  echo "$checksum  /opt/kafka/libs/$name" | sha512sum -c -
  count=$((count+1))
done < "$bundled"
test "$count" -eq 27
while IFS='|' read -r old new url checksum; do
  case "$old" in ''|'#'*) continue ;; esac
  case "$old" in *'/'*|*'..'*) exit 1 ;; esac
  test ! -e "/opt/kafka/libs/$old"
done < "$previous"
