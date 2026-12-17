#!/usr/bin/env bash

echo "=== [LIVE LAB] 1. USERNAME OSINT SCAN ==="
read -rp "Geli Username: " raw_user

user=$(printf "%s" "$raw_user" | xargs)
if [ -z "$user" ]; then
  echo "[!] Username lama gelin."
  exit 1
fi

out_file="/home/kali/scorpx_user_${user}_$(date +%Y%m%d_%H%M%S).txt"
: > "$out_file"

platforms=(
  "GitHub|https://github.com/${user}"
  "GitLab|https://gitlab.com/${user}"
  "Reddit|https://www.reddit.com/user/${user}"
  "Instagram|https://www.instagram.com/${user}/"
  "X/Twitter|https://x.com/${user}"
  "Telegram|https://t.me/${user}"
  "Medium|https://medium.com/@${user}"
  "YouTube|https://www.youtube.com/@${user}"
  "Dev.to|https://dev.to/${user}"
  "Keybase|https://keybase.io/${user}"
)

echo "[$(date '+%F %T')] Baaritaanka tooska ah ayaa socda: $user" | tee -a "$out_file"

for item in "${platforms[@]}"; do
  name="${item%%|*}"
  url="${item##*|}"
  t0=$(date +%s)
  code=$(curl -s -L -o /dev/null -w "%{http_code}" --max-time 8 -A "Mozilla/5.0" "$url" || echo "000")
  dt=$(( $(date +%s) - t0 ))

  if [ "$code" = "200" ]; then
    status="FOUND/ACTIVE"
  elif [ "$code" = "404" ]; then
    status="NOT_FOUND"
  else
    status="STATUS_${code}"
  fi

  echo "[$(date '+%F %T')] [${dt}s] HTTP $code | $name -> $url [$status]" | tee -a "$out_file"
done

echo "[+] Warbixinta waxaa lagu kaydiyay: $out_file"
