#!/bin/bash

# ==========================================
# 3XUIStore VPN Bot - Auto Setup Script
# Works on: Debian, Ubuntu (local or server)
# ==========================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${CYAN}${BOLD}"
echo "========================================"
echo "   3XUIStore VPN Bot - Setup v2.0"
echo "   Debian / Ubuntu / Server"
echo "========================================"
echo -e "${NC}"

# Security Check: Installation Password
read -s -p "Enter Installation Password: " INSTALL_PASS
echo ""
if [ "$INSTALL_PASS" != "admin12345.." ]; then
    echo -e "${RED}Incorrect installation password! Access Denied.${NC}"
    exit 1
fi
echo -e "${GREEN}Password verified. Starting installation...${NC}\n"

# Check root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Please run as root: sudo bash setup.sh${NC}"
    exit 1
fi

BOT_DIR="/root/bot"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# If running from a different directory, copy files
if [ "$SCRIPT_DIR" != "$BOT_DIR" ]; then
    echo -e "${BLUE}[1/7] Copying files to $BOT_DIR...${NC}"
    mkdir -p "$BOT_DIR"
    cp -a "$SCRIPT_DIR"/* "$BOT_DIR"/ 2>/dev/null || true
    cp -a "$SCRIPT_DIR"/.env* "$BOT_DIR"/ 2>/dev/null || true
fi

cd "$BOT_DIR"

echo -e "${BLUE}[2/7] Updating system packages...${NC}"
apt update -y && apt install -y python3 python3-pip python3-venv curl wget

echo -e "${BLUE}[3/7] Creating Python virtual environment...${NC}"
python3 -m venv venv
source venv/bin/activate

echo -e "${BLUE}[4/7] Installing Python packages...${NC}"
pip install --upgrade pip
pip install -r requirements.txt

echo -e "${BLUE}[5/7] Setting up .env file...${NC}"
if [ ! -f "$BOT_DIR/.env" ]; then
    cp "$BOT_DIR/.env.example" "$BOT_DIR/.env" 2>/dev/null || true
    echo -e "${YELLOW}Created .env from template.${NC}"
fi

echo -e "\n${CYAN}${BOLD}--- Admin Panel Credentials ---${NC}"
read -p "Enter Admin Username (default: admin): " SET_USER
SET_USER=${SET_USER:-admin}

read -p "Enter Admin Password (default: admin12345): " SET_PASS
SET_PASS=${SET_PASS:-admin12345}

# Update .env with new credentials
sed -i "s/ADMIN_USERNAME=.*/ADMIN_USERNAME=$SET_USER/" "$BOT_DIR/.env"
sed -i "s/ADMIN_PASSWORD=.*/ADMIN_PASSWORD=$SET_PASS/" "$BOT_DIR/.env"

echo -e "${GREEN}Credentials saved!${NC}\n"

echo -e "${BLUE}[6/7] Creating systemd service...${NC}"
cat > /etc/systemd/system/vpnbot.service << 'EOF'
[Unit]
Description=3XUIStore VPN Bot + Web Panel
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/root/bot
ExecStart=/root/bot/venv/bin/python -m bot.main
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable vpnbot

echo -e "${BLUE}[7/7] Opening firewall port 12321...${NC}"
# Try ufw first, then iptables
if command -v ufw &> /dev/null; then
    ufw allow 12321/tcp 2>/dev/null || true
fi
iptables -I INPUT -p tcp --dport 12321 -j ACCEPT 2>/dev/null || true

echo ""
echo -e "${GREEN}${BOLD}========================================"
echo "   Setup Complete! / Kurulum Tamam!"
echo "========================================${NC}"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo ""
echo -e "1. Edit .env file:"
echo -e "   ${GREEN}nano $BOT_DIR/.env${NC}"
echo ""
echo -e "2. Start the bot + web panel:"
echo -e "   ${GREEN}systemctl start vpnbot${NC}"
echo ""
echo -e "3. Check status:"
echo -e "   ${GREEN}systemctl status vpnbot${NC}"
echo ""
echo -e "4. Access Web Panel:"
LOCAL_IP=$(hostname -I | awk '{print $1}')
echo -e "   ${GREEN}http://$LOCAL_IP:12321/admin123/${NC}"
echo -e "   Login: ${CYAN}$SET_USER${NC} / ${CYAN}$SET_PASS${NC}"
echo ""
echo -e "5. View logs:"
echo -e "   ${GREEN}journalctl -u vpnbot -f${NC}"
echo ""
echo -e "${CYAN}Tip: The web panel runs independently of the bot.${NC}"
echo -e "${CYAN}Even without a bot token, the panel will be accessible!${NC}"
echo ""
