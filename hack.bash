#!/bin/bash
# =================================================================
# HACKERAI AIRGEEDRON v3.0 - INTERACTIVE WEB PENTEST FRAMEWORK
# Menu-driven, context-aware, professional-grade automation
# Kali Linux Optimized | High-End Only | No Cheap Shit
# =================================================================

# COLORS & STYLE
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; 
BLUE='\033[0;34m'; PURPLE='\033[0;35m'; CYAN='\033[0;36m'; NC='\033[0m'
BOLD='\033[1m'

# TRAP CLEANUP
trap 'printf "\n${YELLOW}[INFO] Cleaning up...${NC}\n"; exit' INT TERM

# BANNER
clear
cat << 'EOF'
${RED}${BOLD}
   _____ _           _ _____ _____  _    _ _____  _     
  / ____| |         | |  __ \_   _|/ \  | |  __ \| |    
 | (___ | |__   __ _| | |__) || | / _ \ | | |__) | |__  
  \___ \| '_ \ / _\` | |  ___/ | |/ ___ \| |  ___/| '_ \ 
  ____) | | | | (_| | | |    | || |   | | | |    | | | |
 |_____/|_| |_|\__,_|_|_|    |_\/     |_|_|    |_| |_|
                                                        
              🦅 AIRGEEDRON v3.0 - WEB ATTACK SUITE ${NC}
EOF

# GLOBAL VARS
TARGET=""
OUTPUT_DIR=""
WORDLIST="/usr/share/wordlists/dirbuster/directory-list-2.3-medium.txt"
ROCKYOU="/usr/share/wordlists/rockyou.txt"

# FUNCTIONS
check_deps() {
    local missing=()
    for tool in nmap masscan gobuster dirsearch ffuf nikto sqlmap hydra wpscan; do
        if ! command -v $tool &> /dev/null; then
            missing+=($tool)
        fi
    done
    if [ ${#missing[@]} -ne 0 ]; then
        echo -e "${RED}[ERROR] Missing tools: ${missing[*]}${NC}"
        echo "sudo apt install -y ${missing[*]}"
        exit 1
    fi
}

banner_target() {
    clear
    echo -e "${CYAN}${BOLD}🎯 TARGET LOCKED: $TARGET${NC}"
    echo -e "${BLUE}📁 OUTPUT: $OUTPUT_DIR${NC}"
    echo "═══════════════════════════════════════════════"
}

select_menu() {
    local choice
    echo -e "\n${PURPLE}┌─ $1 ──────────────────────────────────────┐${NC}"
    shift
    local i=1
    for option; do
        printf "${GREEN}%2d.${NC} %s\n" $i "$option"
        ((i++))
    done
    echo -ne "${PURPLE}└─ Select Option [1-$(($#-1))]: ${NC}"
    read choice
    echo $choice
}

progress_bar() {
    local duration=$1
    local msg=$2
    for i in $(seq 1 $duration); do
        printf "\r${YELLOW}[%s%s] %s %d%%${NC}" "$(printf '█%.0s' {1..$((i*20/duration))})" "$(printf '░%.0s' {1..$((20-(i*20/duration)))})" "$msg" $((i*100/duration))
        sleep 0.1
    done
    echo -e "\r${GREEN}[✅] $msg COMPLETE${NC}\n"
}

# MAIN MENU FUNCTION
main_menu() {
    while true; do
        banner_target
        choice=$(select_menu "MAIN ATTACK MENU" \
            "1)  🎯 Full Auto Pentest (Everything)" \
            "2)  🔍 Reconnaissance Only" \
            "3)  📁 Directory Busting" \
            "4)  🛡️ Vulnerability Scanning" \
            "5)  🔐 Brute Force Attacks" \
            "6)  💥 Metasploit Exploits" \
            "7)  📊 Generate Report" \
            "8)  🔄 New Target" \
            "0)  🚪 Exit")

        case $choice in
            1) full_auto ;;
            2) recon_suite ;;
            3) dir_busting ;;
            4) vuln_scanning ;;
            5) brute_force ;;
            6) msf_launcher ;;
            7) generate_report ;;
            8) setup_target ;;
            0) echo -e "${YELLOW}👋 Session ended.${NC}"; exit 0 ;;
            *) echo -e "${RED}Invalid option${NC}" ;;
        esac
        echo -e "\n${CYAN}⏸️  Press Enter to continue...${NC}"
        read
    done
}

# SUB-MENUS
full_auto() {
    echo -e "${GREEN}🚀 LAUNCHING FULL AUTO PENTEST${NC}"
    recon_suite
    dir_busting
    vuln_scanning
    brute_force
    generate_report
}

recon_suite() {
    banner_target
    echo -e "${GREEN}🔍 RECONNAISSANCE SUITE${NC}"
    
    # DNS
    echo -e "${BLUE}🌐 DNS Resolution...${NC}"
    dig $TARGET +short > dns.txt
    
    # Ports
    echo -e "${BLUE}🛡️ Nmap Scanning...${NC}"
    sudo nmap -sV -sC --script=http-enum $TARGET -oN nmap.txt &
    progress_bar 30 "Port Scanning"
    
    # Subdomains
    amass enum -d $TARGET -o amass.txt &
    sublist3r -d $TARGET -o sublister.txt &
    progress_bar 45 "Subdomain Enum"
    
    # Fingerprint
    whatweb $TARGET > whatweb.txt
    nikto -h $TARGET -o nikto.txt
    
    echo -e "${GREEN}✅ Recon Complete! Check: nmap.txt, whatweb.txt${NC}"
}

dir_busting() {
    banner_target
    echo -e "${GREEN}📁 DIRECTORY BUSTING${NC}"
    
    HTTP_PORTS=$(grep "http" nmap.txt 2>/dev/null | head -1 | awk '{print $5}' | cut -d'/' -f1)
    [ -z "$HTTP_PORTS" ] && HTTP_PORTS="80"
    
    for PORT in $HTTP_PORTS; do
        URL="http://$TARGET"
        [ $PORT != 80 ] && URL="http://$TARGET:$PORT"
        
        echo -e "${BLUE}🎯 Busting $URL${NC}"
        gobuster dir -u $URL -w $WORDLIST -x php,html,js -t 50 -o "gobuster_$PORT.txt" &
        dirsearch -u $URL -w $WORDLIST --format=plain -o "dirsearch_$PORT.txt" &
    done
    progress_bar 120 "Directory Enumeration"
}

vuln_scanning() {
    banner_target
    echo -e "${GREEN}🛡️ VULNERABILITY SCANNING${NC}"
    
    # SQLi
    sqlmap -u "http://$TARGET" --batch --level=3 --risk=2 -o sqlmap.txt &
    
    # CMS
    wpscan --url $TARGET --enumerate vp --no-banner > wpscan.txt 2>/dev/null &
    
    progress_bar 90 "Vuln Scanning"
    echo -e "${GREEN}✅ Vulns logged: sqlmap.txt, wpscan.txt${NC}"
}

brute_force() {
    banner_target
    echo -e "${GREEN}🔐 BRUTE FORCE ATTACKS${NC}"
    
    LOGIN_PATHS=$(grep -i "login\|admin" gobuster_* 2>/dev/null | head -3 | awk '{print $NF}')
    
    for PATH in $LOGIN_PATHS; do
        echo -e "${BLUE}⚡ Bruting $PATH${NC}"
        hydra -l admin -P $ROCKYOU $TARGET http-post-form \
            "$PATH:user=^USER^&pass=^PASS^:Invalid" -t 4 -o "hydra_$PATH.txt"
    done
}

msf_launcher() {
    banner_target
    echo -e "${GREEN}💥 METASPLOIT LAUNCHER${NC}"
    
    msfconsole -q -x "
    search $TARGET;
    search type:exploit $TARGET;
    exit" > msf_results.txt
    
    echo -e "${GREEN}✅ MSF results: msf_results.txt${NC}"
}

generate_report() {
    banner_target
    cat << EOF > HACKERAI_REPORT.html
<!DOCTYPE html>
<html>
<head><title>Pentest Report: $TARGET</title>
<style>body{font-family:monospace;background:#1a1a1a;color:#00ff00}</style>
</head>
<body>
<h1>🦅 HACKERAI AIRGEEDRON REPORT - $TARGET</h1>
<h2>Live Endpoints:</h2><pre>$(grep "200\|301" gobuster_* 2>/dev/null | head -10)</pre>
<h2>Tech Stack:</h2><pre>$(cat whatweb.txt)</pre>
<h2>Subdomains:</h2><pre>$(head -20 amass.txt 2>/dev/null)</pre>
</body>
</html>
EOF
    echo -e "${GREEN}📊 Report generated: HACKERAI_REPORT.html${NC}"
}

setup_target() {
    clear
    echo -e "${PURPLE}🎯 TARGET SETUP${NC}"
    echo -ne "${CYAN}Enter Target (domain/IP): ${NC}"
    read TARGET
    
    if [[ ! $TARGET =~ ^(http|https)?:// ]]; then
        TARGET="http://$TARGET"
    fi
    
    OUTPUT_DIR="airgeedron_$(echo $TARGET | sed 's|[^a-zA-Z0-9]|-|g')_$(date +%Y%m%d_%H%M)"
    mkdir -p $OUTPUT_DIR
    cd $OUTPUT_DIR
    
    echo -e "${GREEN}✅ Target set: $TARGET → $OUTPUT_DIR${NC}"
}

# INIT
check_deps
echo -e "${YELLOW}🔧 Checking dependencies...${NC}"
setup_target
main_menu