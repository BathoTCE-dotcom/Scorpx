#!/usr/bin/env bash

echo "=== [LIVE LAB] EMAIL & GRAVATAR OSINT LOOKUP ==="
read -rp "Geli Email: " raw_email

clean_email=$(printf "%s" "$raw_email" | tr '[:upper:]' '[:lower:]' | xargs)
if [[ -z "$clean_email" || "$clean_email" != *"@"* ]]; then
  echo "[!] Email sax ah lama gelin."
  exit 1
fi

hash=$(printf "%s" "$clean_email" | md5sum | awk '{print $1}')
avatar_url="https://www.gravatar.com/avatar/${hash}?d=404"
json_url="https://en.gravatar.com/${hash}.json"
out_file="/home/kali/scorpx_email_${hash:0:12}_$(date +%Y%m%d_%H%M%S).txt"

http_code=$(curl -s -L -o /dev/null -w "%{http_code}" --max-time 8 "$avatar_url" || echo "000")
profile_json=$(curl -s --max-time 8 "$json_url" || true)

{
  echo "Email       : $clean_email"
  echo "MD5 Hash    : $hash"
  echo "Avatar HTTP : $http_code"
  echo "Avatar URL  : $avatar_url"
  echo "Profile JSON: ${profile_json:-None}"
} | tee "$out_file"

echo "[+] Warbixinta waxaa lagu kaydiyay: $out_file"
