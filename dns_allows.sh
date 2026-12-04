#!/bin/bash
#
### Resolve DNS entries for use with whitelists and Nginx

scriptDir=/opt/scripts/
in=${scriptDir}.dns_allows.conf
tmpPlain=/tmp/dns_allows_plain.tmp
tmpNginx=/tmp/dns_allows_nginx.tmp
outPlain=${scriptDir}.dns_allows.plain
outNginx=${scriptDir}.dns_allows.nginx

rm -f "$tmpPlain"
rm -f "$tmpNginx"

while read -r line; do
  if [[ -n $line ]]; then
    ip=$(getent ahostsv4 $line | awk '{print $1; exit}')
    if [[ -n $ip ]]; then
      echo "$ip" >> "$tmpPlain"
      echo "allow $ip; # from $line" >> "$tmpNginx"
    else
      failed=1
    fi
  fi
done < "$in"

if [[ -n $failed || ! -s "$tmpNginx" ]]; then
  exit 1
fi

if ! diff -q "$tmpPlain" "$outPlain"; then
  mv -f "$tmpPlain" "$outPlain"
fi

if ! diff -q "$tmpNginx" "$outNginx"; then
  mv -f "$tmpNginx" "$outNginx" && systemctl reload nginx
fi
