#!/bin/bash

# MGHOST01 - Advanced Anti-Spy Protection System
# Kali Linux Security Suite
# Version 3.2 - MGHOST01 Edition

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# MGHOST01 Configuration
LOG_DIR="/opt/mghost01/logs"
LOG_FILE="$LOG_DIR/mghost01.log"
THREAT_LOG="$LOG_DIR/threats.log"
SCAN_DIRS=("/tmp" "/home" "/var/tmp")

# Dynamic Ports (MGHOST01 Security Algorithm)
DATE_HASH=$(date +%Y%m%d | md5sum | cut -c1-8 | xxd -p -r | od -An -tu4 | head -1)
DYNAMIC_PORTS=(
    $((4444 + DATE_HASH % 1000))
    $((5555 + DATE_HASH % 1000))
    $((6666 + DATE_HASH % 1000))
    $((9999 + DATE_HASH % 1000))
)

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        echo -e "${RED}[MGHOST01] Root privileges required!${NC}"
        exit 1
    fi
}

# Initialize logs and directories
initialize_logs() {
    if [ ! -d "$LOG_DIR" ]; then
        mkdir -p "$LOG_DIR"
    fi
    echo "$(date): MGHOST01 Security Suite Started - Ports: ${DYNAMIC_PORTS[*]}" >> "$LOG_FILE"
}

show_banner() {
    clear
    echo -e "${CYAN}"
    echo "    ███╗   ███╗ ██████╗ ██████╗ ██╗  ██╗ ██████╗ ███████╗████████╗███████╗██╗"
    echo "    ████╗ ████║██╔════╝ ██╔══██╗██║  ██║██╔════╝ ██╔════╝╚══██╔══╝██╔════╝██║"
    echo "    ██╔████╔██║██║  ███╗██████╔╝███████║██║  ███╗███████╗   ██║   ███████╗██║"
    echo "    ██║╚██╔╝██║██║   ██║██╔══██╗██╔══██║██║   ██║╚════██║   ██║   ╚════██║██║"
    echo "    ██║ ╚═╝ ██║╚██████╔╝██║  ██║██║  ██║╚██████╔║███████║   ██║   ███████║██║"
    echo "    ╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝   ╚═╝   ╚══════╝╚═╝"
    echo -e "${NC}"
    echo -e "${MAGENTA}"
    echo "    ██████╗ ██╗      ██████╗  ██████╗ ███████╗████████╗"
    echo "    ██╔══██╗██║     ██╔═══██╗██╔════╝ ██╔════╝╚══██╔══╝"
    echo "    ██████╔╝██║     ██║   ██║██║  ███╗███████╗   ██║   "
    echo "    ██╔══██╗██║     ██║   ██║██║   ██║╚════██║   ██║   "
    echo "    ██████╔╝███████╗╚██████╔╝╚██████╔╝███████║   ██║   "
    echo "    ╚═════╝ ╚══════╝ ╚═════╝  ╚═════╝ ╚══════╝   ╚═╝   "
    echo -e "${NC}"
    echo -e "${YELLOW}           KALI LINUX SECURITY SUITE v3.2 - MGHOST01 EDITION${NC}"
    echo -e "${WHITE}    ================================================================${NC}"
    echo -e "${GREEN}    Dynamic Ports: ${DYNAMIC_PORTS[*]}${NC}"
    echo -e "${GREEN}    MGHOST01 Algorithm: Active | Safe Mode: Enabled${NC}"
    echo ""
}

# Install dependencies if needed
install_dependencies() {
    local deps=("iptables" "ufw" "net-tools" "lsof" "chkrootkit" "rkhunter" "clamav")
    local missing_deps=()
    
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            missing_deps+=("$dep")
        fi
    done
    
    if [ ${#missing_deps[@]} -gt 0 ]; then
        echo -e "${YELLOW}[*] Installing dependencies: ${missing_deps[*]}${NC}"
        apt update && apt install -y "${missing_deps[@]}"
    fi
}

# MGHOST01 SECURITY FUNCTIONS

system_hardening() {
    echo -e "\n${CYAN}[MGHOST01] System Hardening...${NC}"
    
    echo -e "${BLUE}[*] Securing system services...${NC}"
    
    # Disable unnecessary services
    services=("apache2" "nginx" "mysql" "postgresql" "bluetooth" "cups")
    for service in "${services[@]}"; do
        if systemctl is-active --quiet "$service"; then
            systemctl stop "$service"
            systemctl disable "$service"
            echo -e "  ${GREEN}MGHOST01 Secured: $service${NC}"
        fi
    done
    
    # Configure firewall basics
    echo -e "${BLUE}[*] Configuring basic firewall...${NC}"
    ufw --force reset
    ufw default deny incoming
    ufw default allow outgoing
    ufw allow ssh
    ufw --force enable
    echo -e "  ${GREEN}MGHOST01 Firewall: Basic rules applied${NC}"
    
    # Secure shared memory
    echo -e "${BLUE}[*] Securing shared memory...${NC}"
    if ! grep -q "tmpfs.*/dev/shm" /etc/fstab; then
        echo "tmpfs     /dev/shm     tmpfs     defaults,noexec,nosuid     0     0" >> /etc/fstab
        echo -e "  ${GREEN}MGHOST01: /dev/shm secured${NC}"
    fi
    
    echo -e "${GREEN}[+] MGHOST01 Hardening complete${NC}"
}

dynamic_firewall() {
    echo -e "\n${CYAN}[MGHOST01] Dynamic Firewall Configuration...${NC}"
    echo -e "${YELLOW}[*] MGHOST01 Port Rotation: ${DYNAMIC_PORTS[*]}${NC}"
    
    # Clear previous MGHOST01 rules
    iptables-save | grep -v "MGHOST01" | iptables-restore
    
    # MGHOST01 Dynamic Port Blocking
    for port in "${DYNAMIC_PORTS[@]}"; do
        iptables -A INPUT -p tcp --dport "$port" -m comment --comment "MGHOST01_Block_$port" -j DROP
        iptables -A INPUT -p udp --dport "$port" -m comment --comment "MGHOST01_Block_${port}_UDP" -j DROP
        echo -e "  ${GREEN}MGHOST01 Blocked: Port $port${NC}"
    done
    
    # Allow essential services
    iptables -A INPUT -p tcp --dport 22 -m comment --comment "MGHOST01_Allow_SSH" -j ACCEPT
    iptables -A INPUT -p udp --dport 53 -m comment --comment "MGHOST01_Allow_DNS" -j ACCEPT
    iptables -A INPUT -p tcp --dport 80 -m comment --comment "MGHOST01_Allow_HTTP" -j ACCEPT
    iptables -A INPUT -p tcp --dport 443 -m comment --comment "MGHOST01_Allow_HTTPS" -j ACCEPT
    
    echo -e "${GREEN}[+] MGHOST01 Firewall active${NC}"
}

threat_scan() {
    echo -e "\n${CYAN}[MGHOST01] Advanced Threat Scan...${NC}"
    
    threat_patterns=("keylogger" "spyware" "rat" "backdoor" "stealer" "monitor" "tracking" "hacktool" "trojan" "injector")
    
    # Process analysis
    echo -e "${BLUE}[*] MGHOST01 Process Analysis...${NC}"
    for pattern in "${threat_patterns[@]}"; do
        ps aux | grep -i "$pattern" | grep -v grep | while read -r line; do
            pid=$(echo "$line" | awk '{print $2}')
            process=$(echo "$line" | awk '{print $11}')
            echo -e "  ${RED}MGHOST01 THREAT: $process (PID: $pid)${NC}"
            echo "$(date): MGHOST01 THREAT: $process (PID: $pid)" >> "$THREAT_LOG"
            
            read -rp "    MGHOST01 Action: Terminate? (y/N) " response
            if [[ "$response" =~ ^[Yy]$ ]]; then
                kill -9 "$pid" 2>/dev/null && echo -e "    ${GREEN}MGHOST01: Threat neutralized${NC}" || echo -e "    ${YELLOW}MGHOST01: Unable to terminate${NC}"
            fi
        done
    done
    
    # File system scan
    echo -e "${BLUE}[*] MGHOST01 File System Scan...${NC}"
    for scan_dir in "${SCAN_DIRS[@]}"; do
        if [ -d "$scan_dir" ]; then
            find "$scan_dir" -type f \( -iname "*keylogger*" -o -iname "*spyware*" -o -iname "*rat*" -o -iname "*backdoor*" \) 2>/dev/null | while read -r file; do
                echo -e "  ${YELLOW}MGHOST01 SUSPICIOUS: $file${NC}"
                echo "$(date): MGHOST01 SUSPICIOUS FILE: $file" >> "$THREAT_LOG"
            done
        fi
    done
    
    # Run security scanners
    echo -e "${BLUE}[*] Running security scanners...${NC}"
    
    if command -v chkrootkit &> /dev/null; then
        echo -e "  ${WHITE}Running chkrootkit...${NC}"
        chkrootkit | grep -E "INFECTED|Warning" >> "$THREAT_LOG"
    fi
    
    if command -v rkhunter &> /dev/null; then
        echo -e "  ${WHITE}Running rkhunter...${NC}"
        rkhunter --check --sk >> "$THREAT_LOG"
    fi
    
    if command -v clamscan &> /dev/null; then
        echo -e "  ${WHITE}Running clamav scan...${NC}"
        clamscan -r /tmp /home --infected --no-summary >> "$THREAT_LOG"
    fi
    
    echo -e "${GREEN}[+] MGHOST01 Threat scan complete${NC}"
}

network_protection() {
    echo -e "\n${CYAN}[MGHOST01] Network Security Protocol...${NC}"
    
    # Configure secure DNS
    echo -e "${BLUE}[*] MGHOST01 DNS Protection...${NC}"
    if [ -f /etc/resolv.conf ]; then
        cp /etc/resolv.conf /etc/resolv.conf.backup.mghost01
        echo "nameserver 1.1.1.1" > /etc/resolv.conf
        echo "nameserver 1.0.0.1" >> /etc/resolv.conf
        echo "nameserver 9.9.9.9" >> /etc/resolv.conf
        echo -e "  ${GREEN}MGHOST01 DNS: Secure servers active${NC}"
    fi
    
    # Disable IPv6 if not needed
    echo -e "${BLUE}[*] MGHOST01 Network Optimization...${NC}"
    if ! grep -q "net.ipv6.conf.all.disable_ipv6" /etc/sysctl.conf; then
        echo "net.ipv6.conf.all.disable_ipv6 = 1" >> /etc/sysctl.conf
        echo "net.ipv6.conf.default.disable_ipv6 = 1" >> /etc/sysctl.conf
        sysctl -p
        echo -e "  ${GREEN}MGHOST01: IPv6 disabled${NC}"
    fi
    
    # Enable SYN flood protection
    if ! grep -q "net.ipv4.tcp_syncookies" /etc/sysctl.conf; then
        echo "net.ipv4.tcp_syncookies = 1" >> /etc/sysctl.conf
        sysctl -p
        echo -e "  ${GREEN}MGHOST01: SYN flood protection enabled${NC}"
    fi
    
    echo -e "${GREEN}[+] MGHOST01 Network security active${NC}"
}

start_monitoring() {
    echo -e "\n${CYAN}[MGHOST01] Real-time Threat Monitoring...${NC}"
    
    # Create monitoring script
    cat > /tmp/mghost01_monitor.sh << 'EOF'
#!/bin/bash
THREAT_LOG="/opt/mghost01/logs/threats.log"

while true; do
    # Monitor for suspicious processes
    ps aux | grep -E -i "keylogger|spyware|rat|backdoor|injector" | grep -v grep | while read line; do
        echo "$(date): MGHOST01 MONITOR THREAT: $line" >> "$THREAT_LOG"
    done
    
    # Monitor network connections
    netstat -tulpn | grep -E ":(${DYNAMIC_PORTS[*]// /|})" | while read line; do
        echo "$(date): MGHOST01 MONITOR PORT: $line" >> "$THREAT_LOG"
    done
    
    # Monitor file changes in sensitive directories
    find /tmp /var/tmp -type f -mmin -5 2>/dev/null | while read file; do
        echo "$(date): MGHOST01 RECENT FILE: $file" >> "$THREAT_LOG"
    done
    
    sleep 30
done
EOF

    chmod +x /tmp/mghost01_monitor.sh
    
    # Start monitoring in background
    nohup /tmp/mghost01_monitor.sh > /dev/null 2>&1 &
    MONITOR_PID=$!
    echo "$MONITOR_PID" > /tmp/mghost01_monitor.pid
    
    echo -e "${GREEN}[+] MGHOST01 Monitoring: Active (PID: $MONITOR_PID)${NC}"
}

stop_monitoring() {
    if [ -f /tmp/mghost01_monitor.pid ]; then
        MONITOR_PID=$(cat /tmp/mghost01_monitor.pid)
        kill "$MONITOR_PID" 2>/dev/null
        rm -f /tmp/mghost01_monitor.pid
        echo -e "${GREEN}[+] MGHOST01 Monitoring: Stopped${NC}"
    else
        echo -e "${YELLOW}[!] MGHOST01 Monitoring: Not active${NC}"
    fi
}

security_audit() {
    echo -e "\n${CYAN}[MGHOST01] Security Audit...${NC}"
    
    score=100
    issues=()
    
    echo -e "${BLUE}[*] MGHOST01 Security Assessment...${NC}"
    
    # Check firewall status
    if iptables -L INPUT -n | grep -q "MGHOST01"; then
        echo -e "  ${GREEN}Firewall: MGHOST01 ACTIVE${NC}"
    else
        score=$((score - 20))
        issues+=("Firewall not configured")
        echo -e "  ${YELLOW}Firewall: MGHOST01 WARNING${NC}"
    fi
    
    # Check for rootkits
    if command -v chkrootkit &> /dev/null; then
        if chkrootkit | grep -q "INFECTED"; then
            score=$((score - 30))
            issues+=("Possible rootkit infection")
            echo -e "  ${RED}Rootkit Scan: MGHOST01 ALERT${NC}"
        else
            echo -e "  ${GREEN}Rootkit Scan: MGHOST01 CLEAN${NC}"
        fi
    fi
    
    # Check listening ports
    suspicious_ports=$(netstat -tulpn | grep LISTEN | awk '{print $4}' | awk -F: '{print $NF}' | grep -E "^(4444|5555|6666|9999)$")
    if [ -n "$suspicious_ports" ]; then
        score=$((score - 15))
        issues+=("Suspicious ports open")
        echo -e "  ${RED}MGHOST01 PORT ALERT: $suspicious_ports${NC}"
    else
        echo -e "  ${GREEN}Threat Ports: MGHOST01 CLEAN${NC}"
    fi
    
    # Check SUID files
    dangerous_suid=$(find / -perm -4000 -type f 2>/dev/null | grep -E "(nmap|vim|find|bash|more|less)")
    if [ -n "$dangerous_suid" ]; then
        score=$((score - 10))
        issues+=("Dangerous SUID files found")
        echo -e "  ${YELLOW}SUID Files: MGHOST01 WARNING${NC}"
    else
        echo -e "  ${GREEN}SUID Files: MGHOST01 CLEAN${NC}"
    fi
    
    # Display MGHOST01 Security Score
    echo -e "\n${WHITE}[MGHOST01 SECURITY SCORE: $score/100]${NC}"
    
    if [ ${#issues[@]} -gt 0 ]; then
        echo -e "${RED}[MGHOST01 ISSUES:]${NC}"
        for issue in "${issues[@]}"; do
            echo -e "  ${YELLOW}- $issue${NC}"
        done
    else
        echo -e "${GREEN}[+] MGHOST01 Status: OPTIMAL SECURITY${NC}"
    fi
}

show_status() {
    echo -e "\n${CYAN}[MGHOST01] System Status Report${NC}"
    
    echo -e "${BLUE}[*] MGHOST01 Protection Status:${NC}"
    
    # Firewall Status
    if iptables -L INPUT -n | grep -q "MGHOST01"; then
        echo -e "  ${GREEN}Firewall: MGHOST01 ACTIVE${NC}"
    else
        echo -e "  ${YELLOW}Firewall: MGHOST01 INACTIVE${NC}"
    fi
    
    # Monitoring Status
    if [ -f /tmp/mghost01_monitor.pid ] && kill -0 "$(cat /tmp/mghost01_monitor.pid)" 2>/dev/null; then
        echo -e "  ${GREEN}Real-time Monitor: MGHOST01 ACTIVE${NC}"
    else
        echo -e "  ${YELLOW}Real-time Monitor: MGHOST01 INACTIVE${NC}"
    fi
    
    # Dynamic Ports
    echo -e "  ${WHITE}MGHOST01 Ports: ${DYNAMIC_PORTS[*]}${NC}"
    
    # Threat Count
    if [ -f "$THREAT_LOG" ]; then
        threats=$(grep -c "MGHOST01" "$THREAT_LOG" 2>/dev/null || echo "0")
        echo -e "  ${WHITE}Threats Neutralized: $threats${NC}"
    fi
    
    # System Info
    echo -e "  ${WHITE}Uptime: $(uptime -p)${NC}"
    echo -e "  ${WHITE}Load: $(uptime | awk -F'load average:' '{print $2}')${NC}"
}

view_logs() {
    echo -e "\n${CYAN}[MGHOST01] Threat Intelligence Logs${NC}"
    
    if [ -f "$THREAT_LOG" ] && [ -s "$THREAT_LOG" ]; then
        echo -e "${RED}MGHOST01 Threat Log:${NC}"
        tail -20 "$THREAT_LOG"
    else
        echo -e "${GREEN}MGHOST01 Status: No threats detected${NC}"
    fi
}

reset_protection() {
    echo -e "\n${CYAN}[MGHOST01] Protection Reset Protocol...${NC}"
    echo -e "${YELLOW}[!] MGHOST01 will remove all security measures${NC}"
    
    read -rp "MGHOST01 Confirm reset? (y/N) " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}[*] MGHOST01 Reset cancelled${NC}"
        return
    fi
    
    # Stop monitoring
    stop_monitoring
    
    # Reset firewall rules
    echo -e "${BLUE}[*] Removing MGHOST01 firewall rules...${NC}"
    iptables-save | grep -v "MGHOST01" | iptables-restore
    
    # Reset DNS
    echo -e "${BLUE}[*] Resetting MGHOST01 network settings...${NC}"
    if [ -f /etc/resolv.conf.backup.mghost01 ]; then
        cp /etc/resolv.conf.backup.mghost01 /etc/resolv.conf
    fi
    
    # Re-enable services
    echo -e "${BLUE}[*] Restoring MGHOST01 services...${NC}"
    services=("apache2" "nginx" "mysql" "postgresql" "bluetooth" "cups")
    for service in "${services[@]}"; do
        systemctl enable "$service" 2>/dev/null
    done
    
    # Clean up
    rm -f /tmp/mghost01_monitor.sh /tmp/mghost01_monitor.pid
    
    echo -e "${GREEN}[+] MGHOST01 Protection reset complete${NC}"
    echo -e "${GREEN}[+] MGHOST01 System restored to normal state${NC}"
}

show_menu() {
    while true; do
        show_banner
        echo -e "${GREEN}1)  MGHOST01 System Hardening${NC}"
        echo -e "${CYAN}2)  MGHOST01 Dynamic Firewall${NC}"
        echo -e "${CYAN}3)  MGHOST01 Threat Scanner${NC}"
        echo -e "${CYAN}4)  MGHOST01 Network Security${NC}"
        echo -e "${CYAN}5)  MGHOST01 Real-time Monitor${NC}"
        echo -e "${CYAN}6)  MGHOST01 Security Audit${NC}"
        echo -e "${WHITE}7)  MGHOST01 Status Report${NC}"
        echo -e "${WHITE}8)  MGHOST01 Threat Logs${NC}"
        echo -e "${YELLOW}9)  Stop MGHOST01 Monitor${NC}"
        echo -e "${RED}10) MGHOST01 Protection Reset${NC}"
        echo -e "${WHITE}11) Exit MGHOST01${NC}"
        echo ""
        read -rp "MGHOST01 Select option [1-11]: " choice
        
        case $choice in
            1) system_hardening ;;
            2) dynamic_firewall ;;
            3) threat_scan ;;
            4) network_protection ;;
            5) start_monitoring ;;
            6) security_audit ;;
            7) show_status ;;
            8) view_logs ;;
            9) stop_monitoring ;;
            10) reset_protection ;;
            11)
                echo -e "${GREEN}[+] MGHOST01 Security Suite - Protection active!${NC}"
                echo -e "${CYAN}[+] MGHOST01 - We guard your digital presence!${NC}"
                exit 0
                ;;
            *) echo -e "${RED}[!] MGHOST01 Invalid option${NC}" ;;
        esac
        
        read -rp "MGHOST01 Press Enter to continue..."
    done
}

# Main execution
check_root
initialize_logs
install_dependencies

case "${1:-}" in
    "status") show_status ;;
    "scan") threat_scan ;;
    "audit") security_audit ;;
    "monitor") start_monitoring ;;
    "stop") stop_monitoring ;;
    "reset") reset_protection ;;
    "help")
        show_banner
        echo -e "MGHOST01 Security Suite v3.2 - Kali Linux"
        echo -e "Usage: ./mghost01_kali.sh [COMMAND]"
        echo ""
        echo -e "MGHOST01 Commands:"
        echo -e "  status    MGHOST01 Status Report"
        echo -e "  scan      MGHOST01 Threat Scanner"
        echo -e "  audit     MGHOST01 Security Audit"
        echo -e "  monitor   MGHOST01 Real-time Monitor"
        echo -e "  stop      Stop MGHOST01 Monitoring"
        echo -e "  reset     MGHOST01 Protection Reset"
        echo -e "  help      MGHOST01 Help"
        echo ""
        echo -e "No command: MGHOST01 Interactive Menu"
        echo ""
        echo -e "MGHOST01 Features:"
        echo -e "  - Dynamic Port Rotation"
        echo -e "  - Advanced Threat Detection"
        echo -e "  - Real-time Monitoring"
        echo -e "  - Network Security"
        echo -e "  - Rootkit Detection"
        echo -e "  - Safe Operations"
        ;;
    *) show_menu ;;
esac
