#!/usr/bin/env bash

echo "=== [LIVE LAB] 3. IP & DOMAIN / DNS OSINT LOOKUP ==="
read -rp "Geli IP ama Domain (tusaale 90.129.64.50 ama example.com): " raw_target

target=$(printf "%s" "$raw_target" | xargs)
if [ -z "$target" ]; then
  echo "[!] Target lama gelin."
  exit 1
fi

safe_name=$(printf "%s" "$target" | tr '/:' '__')
out_file="/home/kali/scorpx_ipdomain_${safe_name}_$(date +%Y%m%d_%H%M%S).txt"

{
  echo "=== [LIVE LAB] 3. IP & DOMAIN / DNS OSINT LOOKUP ==="
  echo "Target : $target"
  echo "Time   : $(date '+%F %T')"
  echo ""
  echo "--- DNS / Reverse Lookup ---"
  if [[ "$target" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    host "$target" 2>&1 || dig +short -x "$target" 2>&1 || echo "PTR lookup unavailable"
  else
    echo "[A]"
    dig +short A "$target" 2>&1 || host -t A "$target" 2>&1 || true
    echo "[AAAA]"
    dig +short AAAA "$target" 2>&1 || true
    echo "[MX]"
    dig +short MX "$target" 2>&1 || true
    echo "[NS]"
    dig +short NS "$target" 2>&1 || true
    echo "[TXT]"
    dig +short TXT "$target" 2>&1 || true
  fi
  echo ""
  echo "--- IP / Network Info (ipinfo.io) ---"
  if [[ "$target" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    curl -s --max-time 8 "https://ipinfo.io/${target}/json" || true
    echo ""
  else
    resolved_ip=$(dig +short A "$target" 2>/dev/null | head -n 1)
    echo "Resolved IP: ${resolved_ip:-None}"
    if [ -n "$resolved_ip" ]; then
      curl -s --max-time 8 "https://ipinfo.io/${resolved_ip}/json" || true
      echo ""
    fi
  fi
  echo ""
  echo "--- HTTP Headers Check ---"
  curl -I -s -L --max-time 8 -A "Mozilla/5.0" "http://${target}" 2>&1 || true
} | tee "$out_file"

echo "[+] Warbixinta waxaa lagu kaydiyay: $out_file"
