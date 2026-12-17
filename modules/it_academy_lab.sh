#!/usr/bin/env bash

# Colors
RED="\033[1;31m"
GRN="\033[1;32m"
YEL="\033[1;33m"
CYN="\033[1;36m"
WHT="\033[1;37m"
RST="\033[0m"

LOG_DIR="/home/kali"
SCORE_LOG="$LOG_DIR/scorpx_it_academy_scores.txt"

pause_it() {
  echo ""
  read -rp "Riix Enter si aad u sii wadato..." _
}

run_quiz() {
  local year_title="$1"
  shift
  local questions=("$@")
  local total=${#questions[@]}
  local score=0
  local idx=1

  echo ""
  echo -e "${CYN}=== [AUTO Q&A] $year_title ===${RST}"
  for entry in "${questions[@]}"; do
    IFS='|' read -r q opt_a opt_b opt_c ans exp <<< "$entry"
    echo ""
    echo -e "${WHT}Su'aasha $idx/$total: $q${RST}"
    echo "  A) $opt_a"
    echo "  B) $opt_b"
    echo "  C) $opt_c"
    read -rp "Jawaabtaada (A/B/C): " user_ans
    user_ans=$(printf "%s" "$user_ans" | tr '[:lower:]' '[:upper:]' | xargs)

    if [[ "$user_ans" == "$ans" ]]; then
      echo -e "${GRN}[+] SAX! $exp${RST}"
      ((score++))
    else
      echo -e "${RED}[-] KHALAD. Jawaabta saxda ahi waa $ans. $exp${RST}"
    fi
    ((idx++))
  done

  echo ""
  echo -e "${YEL}========================================${RST}"
  echo -e "${GRN}Natiijadaada ($year_title): $score / $total${RST}"
  echo -e "${YEL}========================================${RST}"
  printf "[%s] %s -> %d/%d\n" "$(date '+%F %T')" "$year_title" "$score" "$total" >> "$SCORE_LOG"
  echo -e "${CYN}[+] Natiijada waxaa lagu kaydiyay: $SCORE_LOG${RST}"
  pause_it
}

year_1() {
  clear
  echo -e "${CYN}=== YEAR 1: IT FUNDAMENTALS, HARDWARE & OS ===${RST}"
  echo -e "${WHT}Casharo Hormarsan:${RST}"
  echo "  1. Hardware Architecture: CPU (ALU/CU), RAM (Volatile), SSD/NVMe (Non-volatile), BIOS/UEFI."
  echo "  2. Operating Systems: Linux Kernel vs User Space, Windows Registry, Processes & Threads."
  echo "  3. File Systems: EXT4 (Linux), NTFS (Windows), Inodes, Permissions (chmod 755, 644)."
  echo "  4. CLI Mastery: ls, grep, awk, sed, find, piping (|), redirection (>, >>, 2>&1)."
  echo ""
  echo -e "${YEL}Laylis Terminal (Tijaabi):${RST} lscpu | head -n 10 ; free -h ; ls -la /etc/passwd"

  run_quiz "Year 1 - IT Fundamentals & OS" \
    "Qaybtee kombiyuutarka ka mid ah ayaa xogta ku haysa si ku-meel-gaadh ah (Volatile)?|SSD|RAM|ROM|B|RAM waxay xogta lumisaa marka korontadu go'do." \
    "Waa maxay amarka Linux ee lagu eego xuquuqda (permissions) faylasha?|ls -la|ping|chmod|A|ls -la wuxuu soo bandhigaa xuquuqda rwx iyo milkiilaha faylka." \
    "Nidaamkee faylasha (File System) ayaa si caadi ah loogu isticmaalaa Linux?|NTFS|FAT32|EXT4|C|EXT4 waa nidaamka faylasha ee ugu caansan Linux."
}

year_2() {
  clear
  echo -e "${CYN}=== YEAR 2: COMPUTER NETWORKING & PROTOCOLS ===${RST}"
  echo -e "${WHT}Casharo Hormarsan:${RST}"
  echo "  1. OSI Model (7 Layers) & TCP/IP Model: Physical -> Application."
  echo "  2. IPv4 Subnetting & CIDR: /24 (254 hosts), Private IPs (10.x, 172.16-31.x, 192.168.x)."
  echo "  3. Core Protocols: TCP (3-Way Handshake: SYN, SYN-ACK, ACK) vs UDP (Fast/Connectionless)."
  echo "  4. Key Ports: SSH (22), DNS (53), HTTP (80), HTTPS (443), RDP (3389)."
  echo ""
  echo -e "${YEL}Laylis Terminal (Tijaabi):${RST} ip a ; ss -tulnp ; dig +short example.com"

  run_quiz "Year 2 - Networking & Protocols" \
    "Port-kee ayaa lagu isticmaalaa adeegga DNS?|Port 22|Port 53|Port 443|B|DNS wuxuu ku shaqeeyaa Port 53 (UDP/TCP)." \
    "Tallaabada ugu horreysa ee TCP 3-Way Handshake waa maxay?|ACK|FIN|SYN|C|Client-ku wuxuu marka hore diraa xirmo SYN ah." \
    "Imisa host oo la isticmaali karo ayaa ku jira subnet /24?|254|256|128|A|/24 wuxuu leeyahay 256 IP, balse 2 (Network & Broadcast) ayaa laga jaraa."
}

year_3() {
  clear
  echo -e "${CYN}=== YEAR 3: SYSTEM ADMINISTRATION & VIRTUALIZATION ===${RST}"
  echo -e "${WHT}Casharo Hormarsan:${RST}"
  echo "  1. Linux Admin: systemd (systemctl), cron jobs, journalctl logs, SSH key auth."
  echo "  2. Windows Server: Active Directory (AD), Group Policy (GPO), Kerberos vs NTLM."
  echo "  3. Virtualization: Type 1 Hypervisor (ESXi, Proxmox) vs Type 2 (VirtualBox, VMware)."
  echo "  4. Backup Strategies: 3-2-1 Rule (3 copies, 2 media, 1 offsite)."
  echo ""
  echo -e "${YEL}Laylis Terminal (Tijaabi):${RST} systemctl list-units --type=service --state=running | head -n 12"

  run_quiz "Year 3 - SysAdmin & Virtualization" \
    "Amarkee Linux ah ayaa lagu maamulaa adeegyada (services) systemd?|apt|systemctl|ifconfig|B|systemctl ayaa lagu bilaabaa, joojiyaa, ama hubiyaa services-ka." \
    "Kee ayaa ah Type 1 (Bare-Metal) Hypervisor?|Proxmox / ESXi|VirtualBox|VMware Workstation|A|Type 1 wuxuu toos ugu dul shaqeeyaa hardware-ka." \
    "Waa maxay xeerka 3-2-1 ee Backup-ka?|3 users, 2 admins, 1 server|3 copies, 2 media, 1 offsite|3 disks, 2 RAID, 1 cloud|B|3 nuqul, 2 nooc oo kaydin ah, 1 meel ka baxsan goobta."
}

year_4() {
  clear
  echo -e "${CYN}=== YEAR 4: PROGRAMMING, DATABASES & WEB APIS ===${RST}"
  echo -e "${WHT}Casharo Hormarsan:${RST}"
  echo "  1. Scripting: Bash automation, Python (requests, json, socket, argparse)."
  echo "  2. Databases: SQL (SELECT, JOIN, INDEX) vs NoSQL (MongoDB, Redis)."
  echo "  3. Web & REST APIs: HTTP Methods (GET, POST, PUT, DELETE), JSON, Status Codes."
  echo "  4. Git & Version Control: clone, branch, commit, push, merge conflicts."
  echo ""
  echo -e "${YEL}Laylis Terminal (Tijaabi):${RST} python3 --version ; curl -sI https://example.com | head -n 10"

  run_quiz "Year 4 - Programming, DB & APIs" \
    "HTTP Status Code-kee ayaa tilmaamaya in bogga la waayay (Not Found)?|200|403|404|C|404 wuxuu ka dhigan yahay Not Found." \
    "HTTP Method-kee ayaa badanaa loo isticmaalaa in xog cusub loo diro server-ka?|GET|POST|HEAD|B|POST waxaa loo isticmaalaa dirista iyo abuurista xog cusub." \
    "Qalabkee ayaa loo isticmaalaa Version Control-ka koodhka?|Git|Nmap|Wireshark|A|Git ayaa lagu maamulaa isbeddellada koodhka."
}

year_5() {
  clear
  echo -e "${CYN}=== YEAR 5: CLOUD, DEVOPS & CONTAINERS ===${RST}"
  echo -e "${WHT}Casharo Hormarsan:${RST}"
  echo "  1. Cloud Models: IaaS (EC2), PaaS (App Engine), SaaS (Microsoft 365)."
  echo "  2. Containers: Docker Images, Containers, Dockerfile, Docker Compose vs VMs."
  echo "  3. Orchestration: Kubernetes (Pods, Nodes, Deployments, Services)."
  echo "  4. CI/CD & IaC: GitHub Actions, Terraform (Infrastructure as Code), Ansible."
  echo ""
  echo -e "${YEL}Laylis Terminal (Tijaabi):${RST} which docker git curl jq || true"

  run_quiz "Year 5 - Cloud & DevOps" \
    "Waa maxay faraqa ugu weyn ee u dhexeeya Container iyo Virtual Machine?|Container wuxuu wadaagaa OS Kernel-ka host-ka|Container ma lahan CPU|VM waa ka fudud yahay Container|A|Containers waxay wadaagaan kernel-ka host-ka sidaas darteed way fudud yihiin." \
    "Qalabkee ayaa ah Infrastructure as Code (IaC)?|Terraform|VLC|PuTTY|A|Terraform wuxuu kuu oggolaanayaa inaad kaabayaasha cloud-ka ku qorto koodh." \
    "Shirkadee ayaa adeegga SaaS tusaale u ah?|EC2 raw server|Google Workspace / M365|Ethernet Cable|B|SaaS waa barnaamij diyaar ah oo aad browser ka isticmaasho."
}

year_6() {
  clear
  echo -e "${CYN}=== YEAR 6: ENTERPRISE ARCHITECTURE, AI & SOC ===${RST}"
  echo -e "${WHT}Casharo Hormarsan:${RST}"
  echo "  1. Enterprise Architecture: High Availability (HA), Load Balancing, Failover, Zero Trust."
  echo "  2. Security & SOC Integration: SIEM (Splunk/ELK), Log Correlation, Incident Response."
  echo "  3. AI & Automation in IT: AIOps, Anomaly Detection, LLM API Integration."
  echo "  4. Governance & Resilience: SLA (99.99%), RTO vs RPO, Disaster Recovery Planning."
  echo ""
  echo -e "${YEL}Laylis Terminal (Tijaabi):${RST} uptime ; df -h ; cat /var/log/auth.log 2>/dev/null | tail -n 5 || true"

  run_quiz "Year 6 - Enterprise Architecture & AI" \
    "Waa maxay macnaha RTO (Recovery Time Objective)?|Inta ugu badan ee xog la lumin karo|Waqtiga ugu badan ee nidaamku maqnaan karo dib-u-soo-celinta ka hor|Qiimaha server-ka|B|RTO waa waqtiga ugu badan ee adeeggu u adkeysan karo inuu go'naado." \
    "Mabda'ee ammaan ah ayaa leh 'Never trust, always verify'?|Zero Trust|Open Access|Default Allow|A|Zero Trust wuxuu xaqiijiyaa codsi kasta gudaha iyo dibadda." \
    "Qalabkee ayaa loo isticmaalaa ururinta iyo falanqaynta logs-ka enterprise-ka?|SIEM|BIOS|DNS|A|SIEM (sida Splunk/ELK) wuxuu ururiyaa oo falanqeeyaa logs-ka."
}

while true; do
  clear
  echo -e "${RED}  ___ _____     _   ___   _   ___  ___ __  ____   __${RST}"
  echo -e "${RED} |_ _|_   _|   /_\ / __| /_\ |   \| __|  \/  \ \ / /${RST}"
  echo -e "${RED}  | |  | |    / _ \ (__ / _ \| |) | _|| |\/| |\ V / ${RST}"
  echo -e "${RED} |___| |_|   /_/ \_\___/_/ \_\___/|___|_|  |_| |_|  ${RST}"
  echo -e "${YEL}      IT Academy (Years 1-6 + Auto Q&A) v1.0${RST}"
  echo -e "${CYN}====================================================${RST}"
  echo "1. Year 1: IT Fundamentals, Hardware & OS (+ Q&A)"
  echo "2. Year 2: Computer Networking & Protocols (+ Q&A)"
  echo "3. Year 3: System Administration & Virtualization (+ Q&A)"
  echo "4. Year 4: Programming, Databases & Web APIs (+ Q&A)"
  echo "5. Year 5: Cloud, DevOps & Containers (+ Q&A)"
  echo "6. Year 6: Enterprise Architecture, AI & SOC (+ Q&A)"
  echo "7. Eeg Natiijooyinka Imtixaanka (Score Log)"
  echo "8. Dib ugu laabo SCORP X / Exit"
  echo -e "${CYN}====================================================${RST}"
  read -rp "Dooro (1-8): " choice

  case "$choice" in
    1) year_1 ;;
    2) year_2 ;;
    3) year_3 ;;
    4) year_4 ;;
    5) year_5 ;;
    6) year_6 ;;
    7)
      echo ""
      echo -e "${GRN}=== Natiijooyinkaagi Hore ===${RST}"
      if [ -f "$SCORE_LOG" ]; then
        cat "$SCORE_LOG"
      else
        echo "Weli wax imtixaan ah lama gelin."
      fi
      pause_it
      ;;
    8) break ;;
    *) echo -e "${RED}[!] Doorasho khaldan.${RST}"; sleep 1 ;;
  esac
done
