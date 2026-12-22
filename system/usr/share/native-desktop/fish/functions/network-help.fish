function network-help --description "Display networking tools reference"
  set_color cyan
  echo "=== LINUX NETWORKING TOOLS QUICK REFERENCE ==="
  set_color normal
  echo

  set_color red
  echo "LOCAL LISTENING PORTS:"
  set_color normal
  echo "  ss -tuln                               # Modern way (socket statistics)"
  echo "  ss -tulpn                              # Include process names"
  echo "  ss -s                                  # Summary of socket usage"
  echo "  ss -tun                                # Show established TCP/UDP connections"
  echo "  netstat -tuln                          # Legacy way"
  echo "  netstat -r                             # Show routing table"
  echo "  netstat -i                             # Show network interfaces"
  echo "  lsof -i -P -n | grep LISTEN            # Shows process names too"
  echo
  set_color yellow
  echo "Use when: Checking if service started, finding port conflicts, security auditing"
  set_color normal
  echo

  set_color red
  echo "PORT SCANNING:"
  set_color normal
  echo "  nmap 192.0.2.1                       # Basic port scan"
  echo "  nmap -p- 192.0.2.1                   # Full port range scan (all 65535 ports)"
  echo "  nmap -sV 192.0.2.1                   # Service version detection"
  echo "  nmap -sn 192.0.2.0/24                # Host discovery (ping sweep)"
  echo "  nmap 192.0.2.*                         # Every address in a /24"
  echo
  set_color yellow
  echo "Use when: Discovering services, security assessment, network mapping, finding specific IPs"
  set_color normal
  echo

  set_color green
  echo "DNS LOOKUPS:"
  set_color normal
  echo "  dig google.com                         # Detailed DNS info, best for troubleshooting"
  echo "  drill google.com                       # Alternative to dig, similar output"
  echo "  nslookup google.com                    # Simple lookup, interactive mode available"
  echo
  set_color yellow
  echo "Use when: DNS troubleshooting, checking propagation, reverse lookups"
  set_color normal
  echo

  set_color green
  echo "PACKET CAPTURE:"
  set_color normal
  echo "  tcpdump -i eth0                        # Live packet capture"
  echo "  tcpdump -i eth0 host 1.1.1.1           # Filter by host"
  echo "  tcpdump -i eth0 port 80                # Filter by port"
  echo "  tcpdump -w capture.pcap                # Save to file"
  echo
  set_color yellow
  echo "Use when: Network debugging, security monitoring, protocol analysis"
  set_color normal
  echo

  set_color blue
  echo "ROUTING & CONNECTIVITY:"
  set_color normal
  echo "  traceroute google.com                  # Show path to destination"
  echo "  ip r s                                 # Show routing table (ip route show)"
  echo "  ping google.com                        # Basic connectivity test"
  echo "  ping -c 4 8.8.8.8                      # Limited ping count"
  echo
  set_color yellow
  echo "Use when: Troubleshooting connectivity, finding routing issues"
  set_color normal
  echo

  set_color blue
  echo "BANDWIDTH MONITORING:"
  set_color normal
  echo "  iftop                                  # Real-time bandwidth by connection"
  echo "  iftop -i eth0                          # Specify interface"
  echo "  sudo bandwhich                         # Per-process network usage (modern)"
  echo "  sudo bandwhich -i eth0                 # Specify interface"
  echo
  set_color yellow
  echo "Use when: Finding bandwidth hogs, monitoring network performance"
  set_color normal
  echo

  set_color magenta
  echo "INTERFACE MANAGEMENT:"
  set_color normal
  echo "  ip a s                                 # Show interfaces (ip addr show)"
  echo "  ip link show                           # Show link status"
  echo "  ip addr add 192.0.2.100/24 dev eth0  # Add IP address"
  echo "  ip addr del 192.0.2.100/24 dev eth0  # Remove IP address"
  echo "  ip link set eth0 up                    # Bring interface up"
  echo "  ip link set eth0 down                  # Bring interface down"
  echo "  ethtool eth0                           # Show interface hardware info"
  echo "  ethtool -i eth0                        # Show driver info"
  echo "  ethtool -S eth0                        # Show interface statistics"
  echo
  set_color yellow
  echo "Use when: Interface configuration, checking link status, hardware troubleshooting"
  set_color normal
  echo

  set_color magenta
  echo "ARP TABLE (IP/MAC ADDRESS MAPPING):"
  set_color normal
  echo "  arp -a                                # Show all cached IP/MAC mappings"
  echo "  arp 192.0.2.1                       # Show MAC address for specific IP"
  echo "  arp -d 192.0.2.5                    # Delete entry (force fresh lookup)"
  echo "  ip neigh                              # Modern way to show neighbor table"
  echo "  ip neigh show                         # Same as above"
  echo "  ip neigh del 192.0.2.5 dev eth0     # Delete neighbor entry"
  echo
  set_color yellow
  echo "Use when: Local network troubleshooting, finding device MAC addresses, security checks"
  set_color normal
  echo

  set_color magenta
  echo "NETWORK UTILITIES:"
  set_color normal
  echo "  nc -zv host 22-80                      # Port scan with netcat"
  echo "  nc -l 8080                             # Listen on port (simple server)"
  echo "  telnet smtp.gmail.com 587              # Test specific port connectivity"
  echo
  set_color yellow
  echo "Use when: Quick port testing, file transfers, simple network services"
  set_color normal
  echo

  set_color cyan
  echo "NETWORK-TUI & PERSISTENT ROUTING:"
  set_color normal
  echo "  network-tui                            # Terminal UI: Wi-Fi, connections, devices, routes"
  echo "  network-tui status                     # Active connections"
  echo "  network-tui status --wifi              # Current Wi-Fi network name"
  echo "  network-tui up/down \"connection\"       # Activate/deactivate connection"
  echo "  iwctl station wlan0 get-networks       # List WiFi networks (iwd)"
  echo "  svctrl status network-daemon           # Daemon status (logs: svctrl logs network-daemon)"
  echo "  # Persistent routes: edit the connection in network-tui (e)"
  echo
  set_color yellow
  echo "Use when: Managing connections, WiFi setup, adding persistent routes"
  set_color normal
  echo

  set_color red
  echo "FIREWALL MANAGEMENT:"
  set_color normal
  echo "  firewall-cmd --state                           # Check if firewall is running"
  echo "  firewall-cmd --list-all                        # Show all firewall rules"
  echo "  firewall-cmd --list-ports                      # Show open ports"
  echo "  firewall-cmd --add-port=80/tcp --permanent     # Open port 80"
  echo "  firewall-cmd --remove-port=80/tcp --permanent  # Close port 80"
  echo "  firewall-cmd --reload                          # Reload firewall rules"
  echo "  firewall-cmd --add-service=ssh --permanent     # Allow SSH service"
  echo
  set_color yellow
  echo "Use when: Managing firewall rules, opening/closing ports, security configuration"
  set_color normal
  echo

  set_color red
  echo "NETWORK SERVICES:"
  set_color normal
  echo "  svctrl status network-daemon            # Check the network daemon"
  echo "  systemctl status sshd                   # Check SSH daemon"
  echo "  systemctl start/stop firewalld          # Start/stop firewall"
  echo
  set_color yellow
  echo "Use when: Managing network services, troubleshooting service issues"
  set_color normal
  echo

  set_color red
  echo "SYSTEM INFO:"
  set_color normal
  echo "  hostnamectl                            # Show/set hostname"
  echo "  hostnamectl set-hostname name          # Change hostname"
  echo
  set_color yellow
  echo "Use when: System identification, hostname management"
  set_color normal
  echo

  set_color green
  echo "WIFI MONITORING:"
  set_color normal
  echo "  sudo wavemon                           # WiFi signal strength monitor"
  echo "  iwconfig                               # WiFi interface configuration"
  echo
  set_color yellow
  echo "Use when: WiFi troubleshooting, signal strength issues"
  set_color normal
  echo
end


#curl, wget?