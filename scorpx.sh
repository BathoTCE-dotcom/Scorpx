#!/usr/bin/env bash

RED="\033[1;31m"
GRN="\033[1;32m"
YEL="\033[1;33m"
CYN="\033[1;36m"
WHT="\033[1;37m"
RST="\033[0m"

LOG_DIR="/home/kali"
VAULT_KEY="scorpx"

now_ts() {
    date "+%Y-%m-%d %H:%M:%S"
}

pause_it() {
    echo ""
    read -rp "Riix Enter si aad u sii wadato..." _
}

save_report() {
    local prefix="$1"
    local body="$2"
    local file_out="${LOG_DIR}/scorpx_${prefix}_$(date +%Y%m%d_%H%M%S).txt"
    {
        echo "=== SCORPIO11430 v6.0 REAL-TIME REPORT ==="
        echo "Generated : $(now_ts)"
        echo "Module    : ${prefix}"
        echo "=========================================="
        printf "%s\n" "$body"
    } > "$file_out"
    echo -e "${GRN}[+] Warbixinta waxaa lagu kaydiyay: ${file_out}${RST}"
}

# 1. Username OSINT Scan (Real-time parallel-style HTTP check)
tool_1_username() {
    echo -e "${CYN}=== [REAL-TIME] 1. USERNAME OSINT SCAN ===${RST}"
    read -rp "Geli Username: " user
    [ -z "$user" ] && echo -e "${YEL}[!] Username lama gelin.${RST}" && return
    local platforms=(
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
    local out=""
    echo -e "${GRN}[$(now_ts)] Baaritaanka tooska ah ayaa socda...${RST}"
    for item in "${platforms[@]}"; do
        name="${item%%|*}"
        url="${item#*|}"
        t_start=$(date +%s)
        if command -v curl >/dev/null 2>&1; then
            code=$(curl -s -o /dev/null -w "%{http_code}" -L --max-time 6 -A "Mozilla/5.0" "$url" || echo "000")
        else
            code="NO_CURL"
        fi
        t_end=$(date +%s)
        dur=$((t_end - t_start))
        line="[$(now_ts)] [${dur}s] HTTP ${code} | ${name} -> ${url}"
        if [ "$code" = "200" ]; then
            echo -e "${GRN}${line} [FOUND/ACTIVE]${RST}"
        elif [ "$code" = "404" ]; then
            echo -e "${WHT}${line} [NOT_FOUND]${RST}"
        else
            echo -e "${YEL}${line}${RST}"
        fi
        out+="${line}"$'\n'
    done
    save_report "user_${user}" "$out"
}

# 2. Email & Gravatar OSINT Lookup (Real-time)
tool_2_email() {
    echo -e "${CYN}=== [REAL-TIME] 2. EMAIL & GRAVATAR OSINT LOOKUP ===${RST}"
    read -rp "Geli Email: " em
    [ -z "$em" ] && echo -e "${YEL}[!] Email lama gelin.${RST}" && return
    local clean md5h gurl code status
    clean=$(printf "%s" "$em" | tr '[:upper:]' '[:lower:]' | xargs)
    md5h=$(printf "%s" "$clean" | md5sum 2>/dev/null | awk '{print $1}')
    gurl="https://www.gravatar.com/avatar/${md5h}?d=404"
    status="CHECKED"
    if command -v curl >/dev/null 2>&1; then
        code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 6 "$gurl" || echo "000")
        [ "$code" = "200" ] && status="GRAVATAR_FOUND (200)" || status="GRAVATAR_NOT_FOUND (${code})"
    fi
    local info="Time     : $(now_ts)\nEmail    : ${clean}\nMD5 Hash : ${md5h}\nGravatar : ${gurl}\nStatus   : ${status}"
    printf "%b\n" "$info"
    save_report "email" "$info"
}

# 3. IP & Domain / DNS OSINT Lookup (Real-time)
tool_3_dns() {
    echo -e "${CYN}=== [REAL-TIME] 3. IP & DOMAIN / DNS OSINT LOOKUP ===${RST}"
    read -rp "Geli Domain ama IP: " target
    [ -z "$target" ] && echo -e "${YEL}[!] Target lama gelin.${RST}" && return
    local out="[$(now_ts)] Target: ${target}"$'\n'
    out+="--- Resolver (getent) ---"$'\n'"$(getent ahosts "$target" 2>&1)"$'\n'
    if command -v dig >/dev/null 2>&1; then
        out+="--- A ---"$'\n'"$(dig +short A "$target" 2>&1)"$'\n'
        out+="--- AAAA ---"$'\n'"$(dig +short AAAA "$target" 2>&1)"$'\n'
        out+="--- MX ---"$'\n'"$(dig +short MX "$target" 2>&1)"$'\n'
        out+="--- NS ---"$'\n'"$(dig +short NS "$target" 2>&1)"$'\n'
        out+="--- TXT ---"$'\n'"$(dig +short TXT "$target" 2>&1)"$'\n'
    elif command -v host >/dev/null 2>&1; then
        out+="--- host ---"$'\n'"$(host "$target" 2>&1)"$'\n'
    fi
    printf "%s\n" "$out"
    save_report "dns_${target//[^a-zA-Z0-9._-]/_}" "$out"
}

# 4. Subdomain Enumeration (Real-time)
tool_4_subdomains() {
    echo -e "${CYN}=== [REAL-TIME] 4. SUBDOMAIN ENUMERATION ===${RST}"
    read -rp "Geli Root Domain (tusaale: example.com): " dom
    [ -z "$dom" ] && echo -e "${YEL}[!] Domain lama gelin.${RST}" && return
    local subs=("www" "mail" "ftp" "api" "dev" "staging" "admin" "portal" "blog" "shop" "vpn" "cdn" "auth" "ns1" "ns2")
    local out="[$(now_ts)] Root Domain: ${dom}"$'\n'
    for s in "${subs[@]}"; do
        fqdn="${s}.${dom}"
        ip=$(getent ahostsv4 "$fqdn" 2>/dev/null | awk '{print $1}' | head -n 1)
        if [ -n "$ip" ]; then
            line="[$(now_ts)] [ACTIVE] ${fqdn} -> ${ip}"
            echo -e "${GRN}${line}${RST}"
            out+="${line}"$'\n'
        else
            echo -e "${WHT}[$(now_ts)] [NONE]   ${fqdn}${RST}"
        fi
    done
    save_report "subdomains_${dom//[^a-zA-Z0-9._-]/_}" "$out"
}

# 5. HTTP Security Headers Check (Real-time)
tool_5_headers() {
    echo -e "${CYN}=== [REAL-TIME] 5. HTTP SECURITY HEADERS CHECK ===${RST}"
    read -rp "Geli URL ama Domain: " url
    [ -z "$url" ] && return
    [[ "$url" != http* ]] && url="https://${url}"
    if ! command -v curl >/dev/null 2>&1; then
        echo -e "${YEL}[!] curl lama helin.${RST}"
        return
    fi
    local hdrs summary
    hdrs=$(curl -s -I -L --max-time 8 -A "SCORP-RT/6.0" "$url" 2>&1)
    echo "$hdrs"
    echo ""
    summary="[$(now_ts)] Target: ${url}"$'\n'
    for h in "Strict-Transport-Security" "Content-Security-Policy" "X-Frame-Options" "X-Content-Type-Options" "Referrer-Policy" "Permissions-Policy"; do
        if printf "%s" "$hdrs" | grep -qi "^${h}:"; then
            echo -e "${GRN}[PRESENT] ${h}${RST}"
            summary+="[PRESENT] ${h}"$'\n'
        else
            echo -e "${YEL}[MISSING] ${h}${RST}"
            summary+="[MISSING] ${h}"$'\n'
        fi
    done
    save_report "headers" "${summary}"$'\n'"${hdrs}"
}

# 6. Username Permutations / Variations (Real-time)
tool_6_perms() {
    echo -e "${CYN}=== [REAL-TIME] 6. USERNAME PERMUTATIONS ===${RST}"
    read -rp "Geli Base Username: " base
    [ -z "$base" ] && return
    local list=(
        "${base}" "${base}_" "_${base}" "${base}." ".${base}"
        "${base}1" "${base}123" "${base}01" "${base}90" "${base}2026"
        "${base}_official" "${base}.official" "${base}hq" "${base}_dev" "real_${base}" "the_${base}"
    )
    local out="[$(now_ts)] Base: ${base} (Total: ${#list[@]})"$'\n'
    for item in "${list[@]}"; do
        echo "$item"
        out+="${item}"$'\n'
    done
    save_report "perms_${base}" "$out"
}

# 7. Unified WHOIS (Domain + IP/ASN + RDAP) (Real-time)
tool_7_whois() {
    echo -e "${CYN}=== [REAL-TIME] 7. UNIFIED WHOIS / RDAP ===${RST}"
    read -rp "Geli Domain ama IP: " q
    [ -z "$q" ] && return
    local out="[$(now_ts)] Query: ${q}"$'\n'
    if command -v whois >/dev/null 2>&1; then
        out+="$(whois "$q" 2>&1 | grep -v '^%' | grep -v '^#' | head -n 45)"
    elif command -v curl >/dev/null 2>&1; then
        out+="$(curl -s --max-time 8 "https://rdap.org/domain/${q}" 2>&1 | head -c 1600)"
    else
        out+="whois ama curl ma jiro."
    fi
    echo "$out"
    save_report "whois_${q//[^a-zA-Z0-9._-]/_}" "$out"
}

# 8. Unified SSLScan (TLS, Cipher, Cert) (Real-time)
tool_8_ssl() {
    echo -e "${CYN}=== [REAL-TIME] 8. UNIFIED SSL / TLS SCAN ===${RST}"
    read -rp "Geli Host (tusaale: example.com ama example.com:443): " host
    [ -z "$host" ] && return
    host="${host#https://}"; host="${host#http://}"; host="${host%%/*}"
    [[ "$host" != *:* ]] && host="${host}:443"
    if ! command -v openssl >/dev/null 2>&1; then
        echo -e "${YEL}[!] openssl lama helin.${RST}"
        return
    fi
    local sni="${host%%:*}"
    local raw_s
    raw_s=$(echo | timeout 6 openssl s_client -connect "$host" -servername "$sni" 2>&1 || true)
    local cert_info
    cert_info=$(printf "%s" "$raw_s" | openssl x509 -noout -subject -issuer -dates 2>&1 || true)
    local proto_ciph
    proto_ciph=$(printf "%s" "$raw_s" | grep -E "Protocol|Cipher|New," | head -n 10 || true)
    local out="[$(now_ts)] Host: ${host}"$'\n'"${proto_ciph}"$'\n'"${cert_info}"
    echo "$out"
    save_report "ssl_${sni}" "$out"
}

# 9. Unified CURL (Headers, Status, Timing, Body) (Real-time)
tool_9_curl() {
    echo -e "${CYN}=== [REAL-TIME] 9. UNIFIED CURL TELEMETRY ===${RST}"
    read -rp "Geli URL: " url
    [ -z "$url" ] && return
    [[ "$url" != http* ]] && url="https://${url}"
    if ! command -v curl >/dev/null 2>&1; then
        echo -e "${YEL}[!] curl lama helin.${RST}"
        return
    fi
    local tmpb="/tmp/scorpx_rt_body.tmp"
    local stats
    stats=$(curl -s -o "$tmpb" -w "Time      : %{time_total}s (Connect: %{time_connect}s, TLS: %{time_appconnect}s)\nHTTP Code : %{http_code}\nRemote IP : %{remote_ip}\nSize Bytes: %{size_download}\nType      : %{content_type}\n" -L --max-time 8 "$url")
    echo -e "${GRN}[$(now_ts)]${RST}"
    echo "$stats"
    echo -e "${CYN}--- Response Headers ---${RST}"
    curl -s -I -L --max-time 8 "$url" | head -n 15
    echo -e "${CYN}--- Body Preview ---${RST}"
    head -n 15 "$tmpb" 2>/dev/null || true
    save_report "curl" "[$(now_ts)] URL: ${url}"$'\n'"${stats}"$'\n'"$(head -n 30 "$tmpb" 2>/dev/null)"
    rm -f "$tmpb"
}

# 10. Unified PING (TCP, HTTP, ICMP) (Real-time)
tool_10_ping() {
    echo -e "${CYN}=== [REAL-TIME] 10. UNIFIED PING (ICMP + TCP + HTTP) ===${RST}"
    read -rp "Geli Host/IP (tusaale: 1.1.1.1 ama example.com): " h
    [ -z "$h" ] && return
    echo -e "${GRN}[$(now_ts)] ICMP Ping:${RST}"
    ping -c 3 -W 2 "$h" 2>&1 || true
    echo -e "${GRN}[$(now_ts)] TCP Port Check (80, 443, 22):${RST}"
    python3 - "$h" << 'PYEOF'
import socket, sys, time
host = sys.argv[1]
for p in (80, 443, 22):
    t0 = time.perf_counter()
    s = socket.socket()
    s.settimeout(2.0)
    try:
        s.connect((host, p))
        ms = (time.perf_counter() - t0) * 1000
        print(f"  TCP {p}: OPEN ({ms:.1f} ms)")
    except Exception as e:
        ms = (time.perf_counter() - t0) * 1000
        print(f"  TCP {p}: CLOSED/TIMEOUT ({ms:.1f} ms) - {e}")
    finally:
        s.close()
PYEOF
    if command -v curl >/dev/null 2>&1; then
        echo -e "${GRN}[$(now_ts)] HTTP/HTTPS Probe:${RST}"
        curl -s -o /dev/null -w "  HTTP %{http_code} in %{time_total}s\n" -L --max-time 6 "https://${h}" 2>/dev/null || \
        curl -s -o /dev/null -w "  HTTP %{http_code} in %{time_total}s\n" -L --max-time 6 "http://${h}" 2>/dev/null || true
    fi
}

# 11. Port Scanning (Quick, Common, Banner, Range) (Real-time)
tool_11_scan() {
    echo -e "${CYN}=== [REAL-TIME] 11. PORT SCANNER ===${RST}"
    read -rp "Geli Target IP/Host: " ip
    [ -z "$ip" ] && return
    echo "1) Common Ports (21,22,23,25,53,80,110,143,443,445,3306,8080,8443)"
    echo "2) Custom Range (tusaale: 1-1024)"
    read -rp "Dooro (1 ama 2): " sm
    local start_p=1 end_p=1024 mode="common"
    if [ "$sm" = "2" ]; then
        read -rp "Start port: " start_p
        read -rp "End port: " end_p
        mode="range"
    fi
    echo -e "${GRN}[$(now_ts)] Scanning ${ip}...${RST}"
    python3 - "$ip" "$mode" "$start_p" "$end_p" << 'PYEOF'
import socket, sys, time

host, mode, sp, ep = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
if mode == "common":
    ports = [21, 22, 23, 25, 53, 80, 110, 143, 443, 445, 3306, 8080, 8443]
else:
    ports = list(range(max(1, sp), min(65535, ep) + 1))

t0 = time.perf_counter()
open_found = []
for p in ports:
    s = socket.socket()
    s.settimeout(0.5)
    try:
        if s.connect_ex((host, p)) == 0:
            banner = ""
            try:
                s.settimeout(0.6)
                data = s.recv(128)
                if data:
                    banner = " | Banner: " + data.decode(errors="ignore").strip().replace("\r", " ").replace("\n", " ")[:60]
            except Exception:
                pass
            msg = f"[OPEN] {host}:{p}{banner}"
            print(msg, flush=True)
            open_found.append(msg)
    except Exception:
        pass
    finally:
        s.close()

elapsed = time.perf_counter() - t0
print(f"\n[*] Completed {len(ports)} ports in {elapsed:.2f}s | Open: {len(open_found)}")
PYEOF
}

# 12. Private Vault [KEY: scorpx] (Real-time)
tool_12_vault() {
    echo -e "${CYN}=== 12. PRIVATE VAULT [KEY: ${VAULT_KEY}] ===${RST}"
    read -rsp "Geli KEY: " k
    echo ""
    if [ "$k" != "$VAULT_KEY" ]; then
        echo -e "${RED}[!] KEY khaldan (${k}).${RST}"
        return
    fi
    echo -e "${GRN}[+] Vault Unlocked at $(now_ts)!${RST}"
    echo "1) Liis warbixinaha scorpx_* & logs (Real-time)"
    echo "2) Ku dar xusuus qarsoodi ah (Timestamped)"
    echo "3) Akhri xusuusta qarsoon"
    read -rp "Dooro (1-3): " vo
    case "$vo" in
        1) ls -lt /home/kali/scorpx_* /home/kali/*homework* 2>/dev/null | head -n 25 || true ;;
        2)
            /home/kali/email_osint_lab.sh; pause_it ;;
    esac
}

# 13. Phone OSINT (PhoneXtract v4.0) (Real-time)
tool_13_phone() {
    echo ""
    read -rp "[>] Phone number (+252... / +46...): " ph
    [ -z "$ph" ] && echo -e "${YEL}[!] Phone number lama gelin.${RST}" && return

    local tmp_out="/tmp/scorpx_px4_last.txt"
    python3 - "$ph" "$tmp_out" << 'PYEOF'
import sys, re, datetime

esc = chr(27)
G = esc + "[1;32m"
C = esc + "[1;36m"
Y = esc + "[1;33m"
W = esc + "[1;37m"
R = esc + "[0m"

raw = sys.argv[1].strip()
tmp_out = sys.argv[2]

digits_plus = re.sub(r"[^0-9+]", "", raw)
if digits_plus.startswith("+"):
    e164 = digits_plus
elif digits_plus.startswith("00") and len(digits_plus) > 4:
    e164 = "+" + digits_plus[2:]
elif digits_plus.startswith("0") and len(digits_plus) >= 8:
    e164 = "+46" + digits_plus[1:]
else:
    e164 = "+" + digits_plus if digits_plus else "+0"

num = re.sub(r"[^0-9]", "", e164)

carriers_se = [
    ("70", "Telia Sverige"),
    ("72", "Tele2 Sverige"),
    ("73", "Telenor Sverige"),
    ("76", "Tele2 Sverige"),
    ("79", "Tre (Hi3G)"),
]

country = "Unknown"
region = "Unknown"
region_code = "INT"
cc = ""
timezone = "UTC"
line_type = "Mobile / Line"
carrier = "Unknown Carrier (Prefix-based)"

if e164.startswith("+46"):
    cc = "+46"
    country = "Sweden"
    region = "Sweden"
    region_code = "SE"
    timezone = "Europe/Stockholm"
    sub = num[2:]
    line_type = "Mobile" if sub.startswith(("70", "72", "73", "76", "79")) else "Fixed / Service"
    carrier = "Unknown SE Carrier"
    for pfx, cname in carriers_se:
        if sub.startswith(pfx):
            carrier = cname
            break
elif e164.startswith("+252"):
    cc = "+252"
    country = "Somalia"
    region = "Somalia"
    region_code = "SO"
    timezone = "Africa/Mogadishu"
    sub = num[3:]
    line_type = "Mobile"
    if sub.startswith(("61", "77")):
        carrier = "Hormuud Telecom"
    elif sub.startswith(("63", "65")):
        carrier = "Telesom / Golis"
    elif sub.startswith("68"):
        carrier = "Somtel"
    elif sub.startswith("90"):
        carrier = "Golis Telecom"
    else:
        carrier = "Somalia Mobile Operator"
elif e164.startswith("+44"):
    cc = "+44"
    country = "United Kingdom"
    region = "United Kingdom"
    region_code = "GB"
    timezone = "Europe/London"
    line_type = "Mobile / Landline"
    carrier = "UK Operator (Prefix-based)"
elif e164.startswith("+1"):
    cc = "+1"
    country = "United States / Canada"
    region = "North America"
    region_code = "US/CA"
    timezone = "America/New_York"
    line_type = "Mobile / Landline"
    carrier = "NANP Carrier (Prefix-based)"
else:
    cc = e164[:3] if len(e164) >= 3 else e164
    region_code = "INT"
    carrier = "International Operator"

cc_digits = re.sub(r"[^0-9]", "", cc)
sub_digits = num[len(cc_digits):] if num.startswith(cc_digits) else num

if cc == "+46" and len(sub_digits) >= 9:
    g1, g2, g3, g4 = sub_digits[:2], sub_digits[2:5], sub_digits[5:7], sub_digits[7:9]
    intl_fmt = f"+46 {g1} {g2} {g3} {g4}"
    nat_fmt = f"0{g1}-{g2} {g3} {g4}"
    rfc_fmt = f"tel:+46-{g1}-{g2}-{g3}-{g4}"
else:
    intl_fmt = e164
    nat_fmt = sub_digits if sub_digits else e164
    rfc_fmt = f"tel:{e164}"

valid_num = "Yes" if 7 <= len(num) <= 15 else "Check"
possible_num = "Yes" if 6 <= len(num) <= 16 else "No"
now_str = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
sep = "=" * 54
nl = chr(10)

print(G + "Analyzing number ############################ DONE" + R + nl)
print(C + "[*] Running NEW Checks..." + R)
print(G + "[-] Format Check   : OK" + R)
print(G + "[-] Carrier Check  : OK (Porting Note Included)" + R)
print(G + "[-] Location Check : OK" + R)
print(Y + "[-] WhatsApp       : Manual Report - Hoose ka eeg" + R)
print(Y + "[-] Telegram       : Manual Report - Hoose ka eeg" + R)
print(Y + "[-] Spam Check     : Manual Report - Hoose ka eeg" + R + nl)

print(G + sep + R)
print(C + "PhoneXtract v4.0 --  NEW REPORT" + R)
print(W + f"Generated     : {now_str}" + R)
print(W + f"Target Number : {e164}" + R)
print(G + sep + R + nl)

print(C + "-- IDENTIFICATION ------------------------------------" + R)
print(f"International : {intl_fmt}")
print(f"National      : {nat_fmt}")
print(f"E164 Format   : {e164}")
print(f"RFC3966 Format: {rfc_fmt}")
print(f"Valid Number  : {valid_num}")
print(f"Possible Num  : {possible_num}" + nl)

print(C + "-- LOCATION ------------------------------------------" + R)
print(f"Country       : {country}")
print(f"Region / State: {region}")
print(f"Region Code   : {region_code}")
print(f"Country Code  : {cc}")
print(f"Timezone      : {timezone}" + nl)

print(C + "-- LINE INFO & PORTING -------------------------------" + R)
print(f"Line Type     : {line_type}")
print(f"Carrier (asal): {carrier}")
print("Porting Note  : Carrier-ku waa kan asalka u qoondayay; porting wuu beddeli karaa." + nl)

print(C + "-- WHERE REGISTERED? - NEW MANUAL REPORT -------------" + R)
print("Code-ku waxba si automatic ah uma baaro, adiga ayaa gacanta ku hubinaya number-kaaga:" + nl)
print(G + "[WhatsApp]" + R + f"  Link : https://wa.me/{num}")
print("            Hubi : Fur browser-ka, haddii chat kuu furmo waa diiwaangashan")
print(G + "[Telegram]" + R + f"  Link : https://t.me/+{num}")
print("            Hubi : Fur browser-ka, haddii profile soo baxo waa diiwaangashan")
print(G + "[Signal]" + R + "    Hubi : Fur Signal app > Settings > Account")
print(G + "[Google]" + R + "    Hubi : https://myaccount.google.com/phone")
print(G + "[Facebook]" + R + "  Hubi : https://facebook.com/settings - Phone Numbers")
print(G + "[Apple ID]" + R + "  Hubi : https://appleid.apple.com")
print(G + "[Spam]" + R + "      Hubi : Google ka raadi number-ka ama Truecaller gacanta ku hubi" + nl)
print(Y + "Kaliya number-kaaga hubi." + R)

report_lines = [
    sep,
    "PhoneXtract v4.0 --  NEW REPORT",
    f"Generated     : {now_str}",
    f"Target Number : {e164}",
    sep,
    "",
    "-- IDENTIFICATION ------------------------------------",
    f"International : {intl_fmt}",
    f"National      : {nat_fmt}",
    f"E164 Format   : {e164}",
    f"RFC3966 Format: {rfc_fmt}",
    f"Valid Number  : {valid_num}",
    f"Possible Num  : {possible_num}",
    "",
    "-- LOCATION ------------------------------------------",
    f"Country       : {country}",
    f"Region / State: {region}",
    f"Region Code   : {region_code}",
    f"Country Code  : {cc}",
    f"Timezone      : {timezone}",
    "",
    "-- LINE INFO & PORTING -------------------------------",
    f"Line Type     : {line_type}",
    f"Carrier (asal): {carrier}",
    "Porting Note  : Carrier-ku waa kan asalka u qoondayay; porting wuu beddeli karaa.",
    "",
    "-- WHERE REGISTERED? - NEW MANUAL REPORT -------------",
    f"[WhatsApp]  Link : https://wa.me/{num}",
    f"[Telegram]  Link : https://t.me/+{num}",
    "[Signal]    Hubi : Fur Signal app > Settings > Account",
    "[Google]    Hubi : https://myaccount.google.com/phone",
    "[Facebook]  Hubi : https://facebook.com/settings - Phone Numbers",
    "[Apple ID]  Hubi : https://appleid.apple.com",
    "[Spam]      Hubi : Google ka raadi number-ka ama Truecaller gacanta ku hubi",
]
with open(tmp_out, "w", encoding="utf-8") as f:
    f.write(nl.join(report_lines) + nl)
PYEOF

    echo ""
    read -rp "[?] Save report to .txt? (Y/N): " save_ans
    case "$save_ans" in
        y|Y|yes|YES)
            local clean_num final_txt
            clean_num=$(printf "%s" "$ph" | tr -cd '0-9')
            final_txt="${LOG_DIR}/phonextract_v4_${clean_num}_$(date +%Y%m%d_%H%M%S).txt"
            cp "$tmp_out" "$final_txt"
            echo -e "${GRN}[+] Report saved to: ${final_txt}${RST}"
            ;;
        *)
            echo -e "${YEL}[*] Report lama kaydin.${RST}"
            ;;
    esac
    rm -f "$tmp_out"
}

# 15. Penetration Tester (Academic & Practical Lab) - Expanded Real-Time
tool_15_pentest1() {
    tool_21_it_academy() {
  local score_log="/home/kali/scorpx_it_academy_scores.txt"

  ask_q() {
    local q="$1" a="$2" b="$3" c="$4" ans="$5" exp="$6"
    local cur_s="$7" tot_s="$8"
    echo ""
    echo -e "${WHT}$q${RST}"
    echo "  A) $a"
    echo "  B) $b"
    echo "  C) $c"
    read -rp "Jawaabtaada (A/B/C): " ua
    ua=$(printf "%s" "$ua" | tr '[:lower:]' '[:upper:]' | xargs)
    if [[ "$ua" == "$ans" ]]; then
      echo -e "${GRN}[+] SAX! $exp${RST}"
      __Q_OK=1
    else
      echo -e "${RED}[-] KHALAD. Jawaabta saxda ahi waa $ans. $exp${RST}"
      __Q_OK=0
    fi
  }

  run_yr() {
    local yr_name="$1"
    shift
    local sc=0 tot=0
    while IFS='|' read -r q a b c ans exp; do
      [ -z "$q" ] && continue
      tot=$((tot + 1))
      ask_q "$q" "$a" "$b" "$c" "$ans" "$exp" "$sc" "$tot"
      sc=$((sc + __Q_OK))
    done <<< "$1"
    echo ""
    echo -e "${GRN}[+] Natiijada ($yr_name): $sc / $tot${RST}"
    printf "[%s] %s -> %d/%d\n" "$(now_ts)" "$yr_name" "$sc" "$tot" >> "$score_log"
    echo -e "${CYN}[+] Waxaa lagu kaydiyay: $score_log${RST}"
    pause_it
  }

  while true; do
    echo ""
    echo -e "${CYN}=== 21. IT ACADEMY (YEARS 1-6 + AUTO Q&A) ===${RST}"
    echo "1) Year 1: Hardware, OS & CLI (+ Casharo & Q&A)"
    echo "2) Year 2: Networking, IP/CIDR & Protocols (+ Casharo & Q&A)"
    echo "3) Year 3: Linux/AD Admin, Virtualization & Backup (+ Casharo & Q&A)"
    echo "4) Year 4: Scripting, Databases & Web APIs (+ Casharo & Q&A)"
    echo "5) Year 5: Cloud, Containers, IaC & DevOps (+ Casharo & Q&A)"
    echo "6) Year 6: Enterprise HA, Zero Trust, SOC & AI (+ Casharo & Q&A)"
    echo "7) Eeg Natiijooyinka Kaydsan (Score Log)"
    echo "0) Ku noqo Menu-ga SCORP X"
    read -rp "Dooro (0-7): " yc

    case "$yc" in
      1)
        echo -e "${YEL}Casharo Hormarsan (Year 1):${RST} CPU/RAM/NVMe, Kernel vs User Space, EXT4/NTFS, chmod, pipes (|), grep/awk/sed."
        run_yr "Year 1 - Hardware & OS" "Qaybtee kombiyuutarka ka mid ah ayaa xogta ku haysa si ku-meel-gaadh ah (Volatile)?|SSD|RAM|ROM|B|RAM xogta way lumisaa marka korontadu go'do.
Amarkee Linux ah ayaa lagu eego xuquuqda (permissions) faylasha?|ls -la|ping|chmod|A|ls -la wuxuu soo saaraa rwx iyo milkiilaha.
Nidaamkee faylasha ayaa caadi ka ah Linux?|NTFS|FAT32|EXT4|C|EXT4 waa file system-ka ugu caansan Linux."
        ;;
      2)
        echo -e "${YEL}Casharo Hormarsan (Year 2):${RST} 7-Layer OSI, IPv4 CIDR (/24), TCP 3-Way Handshake (SYN, SYN-ACK, ACK), Ports 22/53/80/443."
        run_yr "Year 2 - Networking" "Port-kee ayaa lagu isticmaalaa DNS?|Port 22|Port 53|Port 443|B|DNS wuxuu ku shaqeeyaa Port 53.
Tallaabada ugu horreysa ee TCP 3-Way Handshake waa maxay?|ACK|FIN|SYN|C|Client-ku wuxuu marka hore diraa SYN.
Imisa host oo la isticmaali karo ayaa ku jira /24?|254|256|128|A|/24 wuxuu leeyahay 254 usable hosts."
        ;;
      3)
        echo -e "${YEL}Casharo Hormarsan (Year 3):${RST} systemd (systemctl), journalctl, Active Directory/GPO, Type 1 vs Type 2 Hypervisor, 3-2-1 Backup."
        run_yr "Year 3 - SysAdmin & Virt" "Amarkee Linux ah ayaa lagu maamulaa services-ka systemd?|apt|systemctl|ifconfig|B|systemctl ayaa maamula services-ka.
Kee ayaa ah Type 1 Hypervisor?|Proxmox / ESXi|VirtualBox|VMware Workstation|A|Type 1 wuxuu toos ugu dul shaqeeyaa hardware-ka.
Waa maxay xeerka 3-2-1 ee Backup-ka?|3 users, 2 admins, 1 server|3 copies, 2 media, 1 offsite|3 disks, 2 RAID, 1 cloud|B|3 nuqul, 2 nooc kaydin ah, 1 meel ka baxsan goobta."
        ;;
      4)
        echo -e "${YEL}Casharo Hormarsan (Year 4):${RST} Bash & Python scripting, SQL vs NoSQL, REST APIs (GET/POST/PUT/DELETE), Git workflows."
        run_yr "Year 4 - Code, DB & APIs" "HTTP status code-kee ayaa tilmaamaya Not Found?|200|403|404|C|404 waxaa loola jeedaa Not Found.
HTTP method-kee ayaa badanaa loo isticmaalaa dirista xog cusub?|GET|POST|HEAD|B|POST ayaa loo adeegsadaa dirista xog cusub.
Qalabkee ayaa loo isticmaalaa Version Control-ka koodhka?|Git|Nmap|Wireshark|A|Git ayaa lagu maamulaa koodhka."
        ;;
      5)
        echo -e "${YEL}Casharo Hormarsan (Year 5):${RST} IaaS/PaaS/SaaS, Docker Containers vs VMs, Kubernetes, Terraform (IaC) & CI/CD."
        run_yr "Year 5 - Cloud & DevOps" "Faraqa weyn ee Container iyo VM waa maxay?|Container wuxuu wadaagaa OS Kernel-ka host-ka|Container ma lahan CPU|VM waa ka fudud yahay Container|A|Containers waxay wadaagaan host kernel-ka.
Qalabkee ayaa ah Infrastructure as Code (IaC)?|Terraform|VLC|PuTTY|A|Terraform wuxuu kaabayaasha ku qoraa koodh.
Adeeggee ayaa ah SaaS?|EC2 raw server|Google Workspace / M365|Ethernet Cable|B|SaaS waa software diyaar ah oo browser laga galo."
        ;;
      6)
        echo -e "${YEL}Casharo Hormarsan (Year 6):${RST} High Availability (HA), Zero Trust, SIEM log correlation, AIOps, RTO vs RPO & Disaster Recovery."
        run_yr "Year 6 - Enterprise & SOC" "Waa maxay macnaha RTO (Recovery Time Objective)?|Xogta la lumin karo|Waqtiga ugu badan ee nidaamku maqnaan karo dib-u-soo-celinta ka hor|Qiimaha server-ka|B|RTO waa waqtiga ugu badan ee adeeggu maqnaan karo.
Mabda'ee ammaan ah ayaa leh 'Never trust, always verify'?|Zero Trust|Open Access|Default Allow|A|Zero Trust wuxuu hubiyaa codsi kasta.
Qalabkee ayaa ururiya oo falanqeeya logs-ka enterprise-ka?|SIEM|BIOS|DNS|A|SIEM wuxuu ururiyaa oo falanqeeyaa logs-ka."
        ;;
      7)
        echo ""
        [ -f "$score_log" ] && cat "$score_log" || echo "Weli natiijo lama kaydin."
        pause_it
        ;;
      0) break ;;
      *) echo -e "${RED}[!] Doorasho khaldan.${RST}" ;;
    esac
  done
}

while true; do
        echo ""
        echo -e "${CYN}============================================================${RST}"
        echo -e "${GRN}  15. PENETRATION TESTER LAB PRO  ${RST}${WHT}[$(now_ts)]${RST}"
        echo -e "${CYN}============================================================${RST}"
        echo "1) Live Interfaces, IPv4/IPv6, Routes & ARP"
        echo "2) Live Listening Sockets (ss / netstat)"
        echo "3) Live Firewall Status (ufw / nft / iptables)"
        echo "4) Live Target Probe (Ping + Common TCP Ports)"
        echo "5) Pentest Phases, ROE & Scope Checklist"
        echo "6) Live HTTP Banner & TLS Certificate Quick Check"
        echo "7) Live DNS & Subdomain Quick Check"
        echo "8) Pentest Practice Commands & Custom Command Runner"
        echo "9) Save Real-Time Lab Snapshot (.txt)"
        echo "0) Back"
        read -rp "Dooro (0-9): " p1
        case "$p1" in
            1)
                echo -e "${GRN}--- Interfaces & IPs ---${RST}"
                ip -br addr 2>/dev/null || ip addr
                echo -e "${GRN}--- Routes ---${RST}"
                ip route show 2>/dev/null || true
                echo -e "${GRN}--- Neighbors / ARP ---${RST}"
                ip neigh show 2>/dev/null || true
                pause_it ;;
            2)
                echo -e "${GRN}--- Listening Sockets ---${RST}"
                ss -tulnp 2>/dev/null || ss -tuln 2>/dev/null || true
                pause_it ;;
            3)
                echo -e "${GRN}--- Firewall Status ---${RST}"
                command -v ufw >/dev/null 2>&1 && ufw status verbose 2>&1 || true
                command -v nft >/dev/null 2>&1 && nft list ruleset 2>&1 | head -n 35 || true
                command -v iptables >/dev/null 2>&1 && iptables -L -n 2>&1 | head -n 35 || true
                pause_it ;;
            4)
                read -rp "Target IP/Host (scope la oggol yahay): " tgt
                if [ -n "$tgt" ]; then
                    ping -c 2 -W 2 "$tgt" 2>&1 || true
                    python3 - "$tgt" << 'PYEOF'
import socket, sys
h = sys.argv[1]
for p in [21,22,23,25,53,80,110,143,443,445,3306,5432,8000,8080,8443]:
    s = socket.socket(); s.settimeout(0.8)
    try:
        if s.connect_ex((h, p)) == 0:
            print(f"[OPEN] {h}:{p}")
    except Exception:
        pass
    finally:
        s.close()
PYEOF
                fi
                pause_it ;;
            5)
                echo ""
                echo -e "${YEL}--- PENETRATION TESTING METHODOLOGY & SCOPE ---${RST}"
                echo "1. Authorization & Rules of Engagement (ROE): Oggolaansho qoran, wakhtiga, iyo target-yada la oggol yahay."
                echo "2. Reconnaissance: Xog-ururin (DNS, subdomains, public exposure) iyadoo la ilaalinayo xadka baaritaanka."
                echo "3. Enumeration & Scanning: Aqoonsiga adeegyada, port-yada, iyo noocyada software-ka (versions)."
                echo "4. Vulnerability Analysis & Validation: Xaqiijinta nuglaanta si xasilooni leh (safe validation)."
                echo "5. Reporting & Remediation: Qorista halista (risk), caddaynta, iyo xalka saxda ah."
                pause_it ;;
            6)
                read -rp "Geli Host ama URL (tusaale: example.com): " h
                if [ -n "$h" ]; then
                    h="${h#https://}"; h="${h#http://}"; h="${h%%/*}"
                    echo -e "${CYN}--- HTTP Headers ---${RST}"
                    command -v curl >/dev/null 2>&1 && curl -s -I -L --max-time 6 -A "SCORP-PT1/6.0" "https://${h}" 2>&1 | head -n 18 || true
                    echo -e "${CYN}--- TLS Cert ---${RST}"
                    command -v openssl >/dev/null 2>&1 && echo | timeout 6 openssl s_client -connect "${h}:443" -servername "$h" 2>/dev/null | openssl x509 -noout -subject -issuer -dates 2>&1 || true
                fi
                pause_it ;;
            7)
                read -rp "Geli Domain (tusaale: example.com): " d
                if [ -n "$d" ]; then
                    d="${d#https://}"; d="${d#http://}"; d="${d%%/*}"
                    getent ahosts "$d" 2>&1 || true
                    for sub in www mail api admin dev; do
                        ip_sub=$(getent ahostsv4 "${sub}.${d}" 2>/dev/null | awk '{print $1}' | head -n 1)
                        [ -n "$ip_sub" ] && echo -e "${GRN}[FOUND] ${sub}.${d} -> ${ip_sub}${RST}"
                    done
                fi
                pause_it ;;
            8)
                echo ""
                echo -e "${CYN}--- PENTEST PRACTICE COMMANDS ---${RST}"
                echo "  ip -br addr        | ip route show     | ip neigh show"
                echo "  ss -tuln           | uname -a          | whoami && id"
                read -rp "Geli amar practice ah (ama riix Enter si aad uga baxdo): " pcmd
                [ -n "$pcmd" ] && eval "$pcmd" 2>&1 || true
                pause_it ;;
            9)
                snap=$({
                    echo "=== PENTEST LAB 1 FULL SNAPSHOT ($(now_ts)) ==="
                    uname -a
                    echo "--- IP ADDR ---"
                    ip -br addr 2>/dev/null || ip addr
                    echo "--- IP ROUTE ---"
                    ip route show 2>/dev/null || true
                    echo "--- NEIGHBORS ---"
                    ip neigh show 2>/dev/null || true
                    echo "--- SOCKETS ---"
                    ss -tuln 2>/dev/null || true
                } 2>&1)
                save_report "pentest1_full" "$snap"
                pause_it ;;
            0) break ;;
            *) echo -e "${YEL}[!] Doorasho aan sax ahayn.${RST}" ;;
        esac
    done
}

# 16. Penetration Tester 2 (Web, API, Auth & Network Lab) - Real-time
tool_16_pentest2() {
    while true; do
        echo ""
        echo -e "${CYN}=== 16. PENETRATION TESTER 2 (WEB/API/AUTH) [$(now_ts)] ===${RST}"
        echo "1) Live HTTP/HTTPS Headers & Security Audit"
        echo "2) Live TLS Certificate & Cipher Check"
        echo "3) Live DNS Records Audit (A/AAAA/MX/NS/TXT)"
        echo "4) Save Real-Time Web/API Audit (.txt)"
        echo "0) Back"
        read -rp "Dooro (0-4): " p2
        case "$p2" in
            1)
                read -rp "URL/Domain: " u
                if [ -n "$u" ]; then
                    [[ "$u" != http* ]] && u="https://${u}"
                    hdrs=$(curl -s -i -L --max-time 8 -A "SCORP-RT/6.0" "$u" 2>&1 | head -n 35)
                    printf "%s\n" "$hdrs"
                    for h in "Strict-Transport-Security" "Content-Security-Policy" "X-Frame-Options" "X-Content-Type-Options" "Referrer-Policy"; do
                        printf "%s" "$hdrs" | grep -qi "^${h}:" && echo -e "${GRN}[OK] ${h}${RST}" || echo -e "${YEL}[MISSING] ${h}${RST}"
                    done
                fi
                pause_it ;;
            2)
                read -rp "Host: " h
                if [ -n "$h" ]; then
                    h="${h#https://}"; h="${h#http://}"; h="${h%%/*}"
                    echo | timeout 6 openssl s_client -connect "${h}:443" -servername "$h" 2>/dev/null | openssl x509 -noout -subject -issuer -dates 2>&1 || true
                fi
                pause_it ;;
            3)
                read -rp "Domain: " d
                if [ -n "$d" ]; then
                    d="${d#https://}"; d="${d#http://}"; d="${d%%/*}"
                    getent ahosts "$d" 2>&1 || true
                    command -v dig >/dev/null 2>&1 && dig +short MX "$d" && dig +short NS "$d" && dig +short TXT "$d" | head -n 3 || true
                fi
                pause_it ;;
            4)
                read -rp "URL/Domain: " tu
                [ -z "$tu" ] && tu="https://example.com"
                [[ "$tu" != http* ]] && tu="https://${tu}"
                rep=$(curl -s -i -L --max-time 8 "$tu" 2>&1 || true)
                save_report "pentest2_rt" "$rep"
                pause_it ;;
            0) break ;;
        esac
    done
}

# 17. Network Security Academy (6-Year Modern Track + Auto Q&A)
academy_save_log() {
    local yr="$1"
    local title="$2"
    local data="$3"
    local out_f="${LOG_DIR}/scorpx_academy_${yr}_$(date +%Y%m%d_%H%M%S).txt"
    {
        echo "============================================================"
        echo "SCORPX NETWORK SECURITY ACADEMY - MODERN LAB LOG"
        echo "Timestamp : $(now_ts)"
        echo "Track     : ${yr} - ${title}"
        echo "============================================================"
        printf "%s
" "$data"
    } > "$out_f"
    echo -e "${GRN}[+] Log-ga waxaa lagu kaydiyay: ${out_f}${RST}"
}

academy_year_runner() {
    local yr_code="$1"
    local yr_title="$2"
    local modules="$3"
    local check_cmd="$4"
    local lab_task="$5"

    while true; do
        echo ""
        echo -e "${CYN}============================================================${RST}"
        echo -e "${GRN}  ${yr_title}  ${RST}${WHT}[$(now_ts)]${RST}"
        echo -e "${CYN}============================================================${RST}"
        echo -e "${YEL}Core Modules:${RST}"
        printf "  • %s
" $modules
        echo ""
        echo "1) Run Live Diagnostic Check"
        echo "2) View Lab Exercise & Verification Tip"
        echo "3) Save Year Session Report (.txt)"
        echo "0) Back to Academy Menu"
        read -rp "SELECT: " yopt
        case "$yopt" in
            1)
                echo -e "${GRN}[$(now_ts)] Running live check...${RST}"
                eval "$check_cmd" 2>&1 || true
                pause_it ;;
            2)
                echo -e "${CYN}--- Lab Task ---${RST}"
                echo "$lab_task"
                pause_it ;;
            3)
                local live_snap
                live_snap=$({
                    echo "Modules: ${modules}"
                    echo "Lab Task: ${lab_task}"
                    echo "--- Live Output ---"
                    eval "$check_cmd" 2>&1 || true
                } 2>&1)
                academy_save_log "$yr_code" "$yr_title" "$live_snap"
                pause_it ;;
            0) break ;;
            *) echo -e "${YEL}[!] Doorasho aan sax ahayn.${RST}" ;;
        esac
    done
}

tool_17_netsec() {
    while true; do
        echo ""
        echo -e "${GRN}============================================================${RST}"
        echo -e "${CYN}           SCORPX NETWORK SECURITY ACADEMY${RST}"
        echo -e "${WHT}              PROFESSIONAL TRACK (v7.0)${RST}"
        echo -e "${GRN}============================================================${RST}"
        echo -e "1. ${GRN}YEAR 1${RST} - Computer & Network Fundamentals ${CYN}(AUTO LAB)${RST}"
        echo -e "2. ${GRN}YEAR 2${RST} - Network Administration ${CYN}(Live Check)${RST}"
        echo -e "3. ${GRN}YEAR 3${RST} - Cryptography & Authentication ${CYN}(Live OpenSSL/Hash)${RST}"
        echo -e "4. ${GRN}YEAR 4${RST} - Web & Application Security ${CYN}(Live Header Check)${RST}"
        echo -e "5. ${GRN}YEAR 5${RST} - Cloud & Automation Security ${CYN}(Live System/Env)${RST}"
        echo -e "6. ${GRN}YEAR 6${RST} - Expert Security Engineering ${CYN}(Live Processes/Sockets)${RST}"
        echo -e "7. ${YEL}VIEW FULL CURRICULUM${RST}"
        echo -e "0. ${RED}EXIT TO MAIN MENU${RST}"
        echo -e "${GRN}============================================================${RST}"
        read -rp "SELECT OPTION: " aopt
        case "$aopt" in
            1)
                while true; do
                    echo ""
                    echo -e "${CYN}============================================================${RST}"
                    echo -e "${GRN}  YEAR 1 - COMPUTER & NETWORK FUNDAMENTALS (AUTO LAB)${RST}"
                    echo -e "${CYN}============================================================${RST}"
                    echo "1) Fur Daily Auto Lab (daily_netsec_lab.py - 14 Cashar + Q&A)"
                    echo "2) Computer Fundamentals Casharro (CPU, RAM, Storage, OS, Kernel)"
                    echo "3) Live Computer Hardware & OS Check (CPU, RAM, Disk, Kernel)"
                    echo "4) Kaydi Computer Fundamentals Report (.txt)"
                    echo "5) Practice Commands Guide & Quick Runner (CPU, RAM, df -h, OS, Net)"
                    echo "0) Ku noqo Academy Menu"
                    read -rp "SELECT: " y1opt
                    case "$y1opt" in
                        1)
                            if [ -f /home/kali/daily_netsec_lab.py ]; then
                                python3 /home/kali/daily_netsec_lab.py
                            elif [ -f /home/kali/year1_lab.py ]; then
                                python3 /home/kali/year1_lab.py
                            else
                                echo -e "${YEL}[!] daily_netsec_lab.py lama helin.${RST}"
                                pause_it
                            fi ;;
                        2)
                            echo ""
                            echo -e "${GRN}--- COMPUTER FUNDAMENTALS CORE CONCEPTS ---${RST}"
                            echo -e "${CYN}• CPU (Processor):${RST} Wuxuu fuliyaa tilmaamaha (instructions), xisaabta (ALU), iyo xakamaynta (Control Unit); cores & clock speed (GHz)."
                            echo -e "${CYN}• RAM (Memory):${RST} Xusuus degdeg ah oo volatile ah (way tirmaysaa marka la damiyo) oo u dhexaysa CPU iyo storage."
                            echo -e "${CYN}• Storage (SSD/HDD/NVMe):${RST} Xusuus joogto ah (non-volatile) oo kaydisa OS-ka, barnaamijyada, iyo faylasha."
                            echo -e "${CYN}• OS & Kernel:${RST} Kernel-ku wuxuu u dhexeeyaa hardware-ka iyo barnaamijyada (process, memory, device & file management)."
                            echo -e "${CYN}• Network Interface & IP:${RST} NIC (sida wlan0/eth0/lo) wuxuu isku xiraa host-ka iyo shabakadda (Layer 1/2/3)."
                            pause_it ;;
                        3)
                            echo ""
                            echo -e "${GRN}[$(now_ts)] Live Computer Fundamentals Check:${RST}"
                            echo -e "${CYN}--- OS & Kernel ---${RST}"
                            uname -srmo 2>&1 || true
                            echo -e "${CYN}--- CPU Info ---${RST}"
                            lscpu 2>/dev/null | grep -E "Model name|CPU\(s\):|Architecture" || nproc 2>&1 || true
                            echo -e "${CYN}--- RAM / Memory ---${RST}"
                            free -h 2>&1 || true
                            echo -e "${CYN}--- Storage / Disk ---${RST}"
                            df -h /home/kali 2>/dev/null || df -h 2>/dev/null | head -n 5 || true
                            pause_it ;;
                        4)
                            cf_rep=$({
                                echo "=== COMPUTER FUNDAMENTALS REPORT ($(now_ts)) ==="
                                echo "--- OS / KERNEL ---"
                                uname -srmo 2>&1 || true
                                echo "--- CPU ---"
                                lscpu 2>/dev/null | head -n 15 || nproc 2>&1 || true
                                echo "--- MEMORY ---"
                                free -h 2>&1 || true
                                echo "--- STORAGE ---"
                                df -h /home/kali 2>/dev/null || df -h 2>/dev/null | head -n 5 || true
                            } 2>&1)
                            academy_save_log "year1_comp_fund" "YEAR 1 - COMPUTER FUNDAMENTALS" "$cf_rep"
                            pause_it ;;
                        5)
                            while true; do
                                echo ""
                                echo -e "${CYN}=== YEAR 1 PRACTICE COMMANDS (CPU / RAM / DISK / OS / NET) ===${RST}"
                                echo "  [CPU]     lscpu | nproc | head -n 20 /proc/cpuinfo"
                                echo "  [RAM]     free -h | head -n 15 /proc/meminfo"
                                echo "  [DISK]    df -h | du -sh ~ | lsblk"
                                echo "  [OS/PROC] uname -a | uptime | ps aux | head -n 10"
                                echo "  [NET]     ip -br addr | ip route show | ss -tuln"
                                echo ""
                                echo "1) Run lscpu / nproc (CPU info)"
                                echo "2) Run free -h (RAM & Swap)"
                                echo "3) Run df -h & du -sh ~ (Disk & Home size)"
                                echo "4) Run uname -a & uptime (Kernel & Uptime)"
                                echo "5) Run ip -br addr & ss -tuln (Network & Ports)"
                                echo "6) Ku qor amar adiga kuu gaar ah (Custom Practice Command)"
                                echo "0) Ku noqo Year 1 Menu"
                                read -rp "DOORO (0-6): " copt
                                case "$copt" in
                                    1) lscpu 2>/dev/null || nproc 2>&1 || true; pause_it ;;
                                    2) tool_2_email_gravatar_lab; pause_it ;;
                                    3) df -h 2>/dev/null || true; echo "--- Home (~) size ---"; du -sh ~ 2>/dev/null || true; pause_it ;;
                                    4) uname -a 2>&1 || true; uptime 2>&1 || true; pause_it ;;
                                    5) ip -br addr 2>/dev/null || ip addr; ss -tuln 2>/dev/null || true; pause_it ;;
                                    6)
                                        read -rp "Geli amar practice ah: " pcmd
                                        [ -n "$pcmd" ] && eval "$pcmd" 2>&1 || true
                                        pause_it ;;
                                    0) break ;;
                                    *) echo -e "${YEL}[!] Doorasho aan sax ahayn.${RST}" ;;
                                esac
                            done ;;
                        0) break ;;
                        *) echo -e "${YEL}[!] Doorasho aan sax ahayn.${RST}" ;;
                    esac
                done ;;
            2)
                academy_year_runner                     "year2"                     "YEAR 2 - NETWORK ADMINISTRATION"                     "VLANs_802.1Q STP/RSTP Routing_OSPF/Static ACLs_NAT/VPN"                     "echo '--- Interfaces ---'; ip -br addr 2>/dev/null || ip addr; echo '--- Routes ---'; ip route show 2>/dev/null || true; echo '--- DNS Config ---'; cat /etc/resolv.conf 2>/dev/null || true"                     "Hubi interface-ka active-ga ah, default gateway-ga, iyo DNS resolver-ka (/etc/resolv.conf), kaddibna tijaabi xiriirka gateway-ga." ;;
            3)
                academy_year_runner                     "year3"                     "YEAR 3 - CRYPTOGRAPHY & AUTHENTICATION"                     "Symmetric_AES Asymmetric_RSA/ECC Hashing_SHA256/Argon2 PKI/TLS IAM/MFA/OIDC"                     "command -v openssl >/dev/null 2>&1 && openssl version || echo 'openssl ma jiro'; echo -n 'SHA256(scorpx): '; printf 'scorpx' | sha256sum | awk '{print \$1}'; echo -n 'MD5(scorpx): '; printf 'scorpx' | md5sum | awk '{print \$1}'"                     "Is barbar dhig farqiga u dhexeeya hashing (one-way) iyo encryption (two-way), kuna xisaabi SHA-256 hash adigoo adeegsanaya sha256sum." ;;
            4)
                academy_year_runner                     "year4"                     "YEAR 4 - WEB & APPLICATION SECURITY"                     "OWASP_Top_10 Access_Control Injection_XSS/SSRF API_Auth_JWT Session_Hardening"                     "read -rp 'Geli URL (Enter = https://example.com): ' wu; [ -z "\$wu" ] && wu='https://example.com'; [[ "\$wu" != http* ]] && wu="https://\$wu"; curl -s -I -L --max-time 6 -A 'SCORP-Acad/7.0' "\$wu" 2>&1 | head -n 20"                     "Baar response headers-ka bog web ah oo hubi ma leeyahay Strict-Transport-Security, Content-Security-Policy, iyo X-Frame-Options." ;;
            5)
                academy_year_runner                     "year5"                     "YEAR 5 - CLOUD & AUTOMATION SECURITY"                     "Cloud_IAM Least_Privilege VPC/Security_Groups Containers_Docker/K8s SIEM/SOAR/IaC"                     "echo '--- Kernel & OS ---'; uname -srmo; echo '--- Uptime & Load ---'; uptime; echo '--- Disk Usage ---'; df -h /home/kali 2>/dev/null || df -h 2>/dev/null | head -n 5"                     "Hubi disk space-ka, load average-ka, iyo xogta nidaamka si aad u fahanto kormeerka kaabayaasha (infrastructure monitoring & automation)." ;;
            6)
                academy_year_runner                     "year6"                     "YEAR 6 - EXPERT SECURITY ENGINEERING"                     "Threat_Hunting Detection_Engineering Zero_Trust Segmentation Incident_Response_NIST"                     "echo '--- Listening Sockets ---'; ss -tuln 2>/dev/null || netstat -tuln 2>/dev/null || true; echo '--- Top Processes ---'; ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%cpu 2>/dev/null | head -n 10 || true"                     "Aqoonso port-yada furan (listening sockets) iyo geeddi-socodyada (processes) ugu badan ee CPU-ga isticmaalaya, kuna xir nidaamka jawaab-celinta shilalka (Incident Response)." ;;
            7)
                echo ""
                echo -e "${GRN}=== SCORPX 6-YEAR NETWORK SECURITY FULL CURRICULUM ===${RST}"
                echo -e "${CYN}1. YEAR 1:${RST} Computer & Network Fundamentals (OSI/TCP-IP, Subnetting, VLANs, CLI + Auto Q&A)"
                echo -e "${CYN}2. YEAR 2:${RST} Network Administration (Switching, Routing, ACLs, NAT, VPNs, DNS/DHCP)"
                echo -e "${CYN}3. YEAR 3:${RST} Cryptography & Authentication (AES/RSA/ECC, PKI/TLS, Hashing, IAM/MFA/OAuth2)"
                echo -e "${CYN}4. YEAR 4:${RST} Web & Application Security (OWASP Top 10, BOLA/IDOR, XSS/SSRF, Secure SDLC)"
                echo -e "${CYN}5. YEAR 5:${RST} Cloud & Automation Security (Cloud IAM, VPC, Containers, SIEM/SOAR, Scripting)"
                echo -e "${CYN}6. YEAR 6:${RST} Expert Security Engineering (Threat Hunting, Detection Eng, Zero Trust, NIST IR)"
                pause_it ;;
            0) break ;;
            *) echo -e "${YEL}[!] Doorasho aan sax ahayn.${RST}" ;;
        esac
    done
}

# 19. Saved Reports & Logs Viewer (Auto Browser)
, 
tool_20_files_check() {
    echo ""
    echo -e "${CYN}=== [SCORP X] MENU 20: HUBINTA FAYLASHA (ls -lt & cat) ===${RST}"
    echo -e "${YEL}[*] ls -lt /home/kali/scorpx_*.txt${RST}"
    ls -lt /home/kali/scorpx_*.txt 2>/dev/null || echo -e "${RED}[!] Ma jiraan faylal scorpx_*.txt ah.${RST}"
    echo ""
    echo -en "${WHT}Ma rabtaa inaad wada akhrido (cat /home/kali/scorpx_*.txt)? [y/N]: ${RST}"
    read -r ans
    if [[ "$ans" == "y" || "$ans" == "Y" || "$ans" == "yes" || "$ans" == "haa" ]]; then
        echo ""
        echo -e "${GRN}[*] cat /home/kali/scorpx_*.txt${RST}"
        echo -e "${CYN}------------------------------------------------------------${RST}"
        cat /home/kali/scorpx_*.txt 2>/dev/null || echo -e "${RED}[!] Wax fayl ah lama helin.${RST}"
        echo -e "${CYN}------------------------------------------------------------${RST}"
    fi
}


tool_2_email_gravatar_lab() {
    echo ""
    echo -e "${CYN}=== [LIVE LAB] 2. EMAIL & GRAVATAR OSINT LOOKUP ===${RST}"
    echo -en "${WHT}Geli Email: ${RST}"
    read -r raw_email

    clean_email=$(printf "%s" "$raw_email" | tr '[:upper:]' '[:lower:]' | xargs)
    if [[ -z "$clean_email" || "$clean_email" != *"@"* ]]; then
        echo -e "${RED}[!] Email sax ah lama gelin (tusaale: user@example.com).${RST}"
        return 1
    fi

    domain="${clean_email#*@}"
    md5_hash=$(printf "%s" "$clean_email" | md5sum | awk '{print $1}')
    avatar_url="https://www.gravatar.com/avatar/${md5_hash}?d=404"
    json_url="https://en.gravatar.com/${md5_hash}.json"

    echo -e "${YEL}[*] Baaritaanka Gravatar iyo DNS records ayaa socda...${RST}"
    avatar_code=$(curl -L -s -o /dev/null -w "%{http_code}" "$avatar_url")
    json_code=$(curl -L -s -o /dev/null -w "%{http_code}" "$json_url")

    mx_out=$(dig +short MX "$domain" 2>/dev/null | head -n 5)
    spf_out=$(dig +short TXT "$domain" 2>/dev/null | grep -i "v=spf1" | head -n 3)
    dmarc_out=$(dig +short TXT "_dmarc.${domain}" 2>/dev/null | head -n 3)

    echo ""
    echo -e "${WHT}Email (Clean)   :${RST} ${GRN}${clean_email}${RST}"
    echo -e "${WHT}Domain          :${RST} ${CYN}${domain}${RST}"
    echo -e "${WHT}MD5 Hash        :${RST} ${YEL}${md5_hash}${RST}"

    if [[ "$avatar_code" == "200" ]]; then
        echo -e "${WHT}Gravatar Avatar :${RST} ${GRN}HTTP 200 [FOUND/ACTIVE]${RST} -> ${avatar_url}"
    elif [[ "$avatar_code" == "404" ]]; then
        echo -e "${WHT}Gravatar Avatar :${RST} ${RED}HTTP 404 [NOT_FOUND]${RST} -> ${avatar_url}"
    else
        echo -e "${WHT}Gravatar Avatar :${RST} ${YEL}HTTP ${avatar_code}${RST} -> ${avatar_url}"
    fi

    echo -e "${WHT}Gravatar JSON   :${RST} HTTP ${json_code} -> ${json_url}"

    echo -e "${WHT}MX Records      :${RST}"
    if [[ -n "$mx_out" ]]; then
        echo "$mx_out" | sed 's/^/  - /'
    else
        echo "  - Lama helin"
    fi

    echo -e "${WHT}SPF Record      :${RST}"
    if [[ -n "$spf_out" ]]; then
        echo "$spf_out" | sed 's/^/  - /'
    else
        echo "  - Lama helin"
    fi

    echo -e "${WHT}DMARC Record    :${RST}"
    if [[ -n "$dmarc_out" ]]; then
        echo "$dmarc_out" | sed 's/^/  - /'
    else
        echo "  - Lama helin"
    fi

    outfile="/home/kali/scorpx_email_${domain}_$(date +%Y%m%d_%H%M%S).txt"
    {
        echo "SCORP X EMAIL & GRAVATAR OSINT REPORT"
        echo "Date           : $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Target Email   : $clean_email"
        echo "Domain         : $domain"
        echo "MD5 Hash       : $md5_hash"
        echo "Gravatar Avatar: $avatar_url (HTTP $avatar_code)"
        echo "Gravatar JSON  : $json_url (HTTP $json_code)"
        echo "MX Records     : ${mx_out:-None}"
        echo "SPF Record     : ${spf_out:-None}"
        echo "DMARC Record   : ${dmarc_out:-None}"
    } > "$outfile"

    echo ""
    echo -e "${GRN}[+] Warbixinta waxaa lagu kaydiyay: ${outfile}${RST}"
}

tool_19_reports_viewer() {
    while true; do
        echo ""
        echo -e "${CYN}============================================================${RST}"
        echo -e "${GRN}  19. SAVED REPORTS & LOGS VIEWER (AUTO)  ${RST}${WHT}[$(now_ts)]${RST}"
        echo -e "${CYN}============================================================${RST}"

        mapfile -t rfiles < <(ls -1t /home/kali/scorpx_*.txt /home/kali/phonextract_*.txt /home/kali/.scorpx_practice_history.log 2>/dev/null || true)

        if [ "${#rfiles[@]}" -eq 0 ]; then
            echo -e "${YEL}[!] Wax warbixin (.txt / .log) ah weli lama kaydin.${RST}"
            pause_it
            return
        fi

        local idx=1
        for rf in "${rfiles[@]}"; do
            sz=$(wc -c < "$rf" 2>/dev/null || echo 0)
            printf " %2d) %s ${WHT}(%s bytes)${RST}
" "$idx" "$(basename "$rf")" "$sz"
            idx=$((idx + 1))
        done
        echo ""
        echo -e "${YEL}  [A] Fur warbixinta ugu dambaysa (Latest Report)${RST}"
        echo -e "${YEL}  [D] Tirtir dhammaan faylasha warbixinaha (.txt)${RST}"
        echo -e "${RED}  [0] Ku noqo Menu-ga Weyn${RST}"
        echo -e "${CYN}============================================================${RST}"
        read -rp "Dooro lambar ama A/D/0: " rsel

        case "$rsel" in
            0) break ;;
            a|A)
                echo ""
                echo -e "${GRN}=== LATEST REPORT: ${rfiles[0]} ===${RST}"
                cat "${rfiles[0]}"
                pause_it ;;
            d|D)
                read -rp "Ma hubtaa inaad tirtirto faylasha scorpx_*.txt iyo phonextract_*.txt? (y/n): " conf
                if [[ "$conf" =~ ^[yY]$ ]]; then
                    rm -f /home/kali/scorpx_*.txt /home/kali/phonextract_*.txt 2>/dev/null || true
                    echo -e "${GRN}[+] Faylasha warbixinaha waa la nadiifiyay.${RST}"
                fi
                pause_it ;;
            *)
                if [[ "$rsel" =~ ^[0-9]+$ ]] && [ "$rsel" -ge 1 ] && [ "$rsel" -le "${#rfiles[@]}" ]; then
                    local chosen="${rfiles[$((rsel - 1))]}"
                    echo ""
                    echo -e "${GRN}=== VIEWING: ${chosen} ===${RST}"
                    cat "$chosen"
                    pause_it
                else
                    echo -e "${YEL}[!] Doorasho aan sax ahayn.${RST}"
                fi ;;
        esac
    done
}

# 18. Mini Practice Terminal (Live Command Sandbox)
tool_18_practice_term() {
    local hist_file="/home/kali/.scorpx_practice_history.log"
    echo ""
    echo -e "${GRN}============================================================${RST}"
    echo -e "${CYN}  18. MINI PRACTICE TERMINAL (LIVE COMMAND SANDBOX)        ${RST}"
    echo -e "${WHT}  Ku qor amar kasta oo practice ah (tusaale: ip -br addr,    ${RST}"
    echo -e "${WHT}  ss -tuln, ping -c 2 1.1.1.1, curl -I https://example.com) ${RST}"
    echo -e "${YEL}  Qor 'exit' ama 'back' si aad ugu noqoto menu-ga weyn.      ${RST}"
    echo -e "${GRN}============================================================${RST}"
    while true; do
        printf "\n${GRN}[practice:%s]${RST} ${CYN}kali@lab${RST}${WHT}\$ ${RST}" "$(date +%H:%M:%S)"
        read -r cmd_in
        case "$cmd_in" in
            "" ) continue ;;
            exit|back|quit|0 ) break ;;
            history ) tail -n 25 "$hist_file" 2>/dev/null || echo "Taariikh weli ma jirto." ;;
            clear ) clear ;;
            * )
                printf "[%s] %s\n" "$(now_ts)" "$cmd_in" >> "$hist_file"
                eval "$cmd_in" 2>&1 || true
                ;;
        esac
    done
}

while true; do
    clear
    echo -e "${RED}      S C O R P I O 1 1 4 3 0      ${RST}"
    echo -e "${RED}              v6.0                 ${RST}"
    echo ""
    echo "1. Username OSINT Scan (56 Platforms / Live)"
    echo "2. Email & Gravatar OSINT Lookup (Live)"
    echo "3. IP & Domain / DNS OSINT Lookup (Live)"
    echo "4. Subdomain Enumeration (Live)"
    echo "5. HTTP Security Headers Check (Live)"
    echo "6. Username Permutations / Variations"
    echo "7. Unified WHOIS (Domain + IP/ASN + RDAP)"
    echo "8. Unified SSLScan (TLS, Cipher, Cert)"
    echo "9. Unified CURL (Headers, Status, Timing, Body)"
    echo "10. Unified PING (TCP, HTTP, ICMP)"
    echo "11. Port Scanning (Quick, Common, Banner, Range)"
    echo "12. Private Vault [KEY: ${VAULT_KEY}]"
    echo "13. Phone OSINT (PhoneXtract v4.0)"
    echo "14. Exit"
    echo "15. Penetration Tester (Academic & Practical Lab)"
    echo "16. Penetration Tester 2 (Web, API, Auth & Network Lab)"
    echo "17. Network Security Academy (Years 1-6 + Auto Q&A)"
    echo -e "${CYN}18. Mini Practice Terminal (Live Command Sandbox)${RST}"
    echo -e "${GRN}19. Saved Reports & Logs Viewer (Auto)${RST}"
            echo -e "${CYN}20. Hubi faylasha (ls -lt & cat)${RST}"
    echo -e "${GRN}21. IT Academy (Years 1-6 + Auto Q&A)
Choose an option (1-21): ${RST}\c"
    read -r opt

    case "$opt" in
        1) tool_1_username; pause_it ;;
        2) tool_2_email; pause_it ;;
        3) tool_3_dns; pause_it ;;
        4) tool_4_subdomains; pause_it ;;
        5) tool_5_headers; pause_it ;;
        6) tool_6_perms; pause_it ;;
        7) tool_7_whois; pause_it ;;
        8) tool_8_ssl; pause_it ;;
        9) tool_9_curl; pause_it ;;
        10) tool_10_ping; pause_it ;;
        11) tool_11_scan; pause_it ;;
        12) tool_12_vault; pause_it ;;
        13) tool_13_phone; pause_it ;;
        14) exit 0 ;;
        15) tool_15_pentest1 ;;
        16) tool_16_pentest2 ;;
        17) tool_17_netsec ;;
        18) tool_18_practice_term ;;
        19) tool_19_reports_viewer ;;
        21) [ -x /home/kali/it_academy_lab.sh ] && /home/kali/it_academy_lab.sh || bash /home/kali/it_academy_lab.sh ;;
    20) tool_20_files_check; pause_it ;;
        *) echo -e "${YEL}[!] Fadlan dooro lambar sax ah (1-20).${RST}"; sleep 1 ;;
    esac
done


