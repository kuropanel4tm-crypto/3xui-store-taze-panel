<h1 align="center">
  <br>
  KuroPanel Premium VPN System
  <br>
</h1>

<h4 align="center">A high-performance Telegram Bot & Web Panel for managing Marzban & 3X-UI VPN Servers.</h4>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#installation">Installation</a> •
  <a href="#security">Security</a>
</p>

## ✨ Features

- **Automated Sales** - Fully functional Telegram Mini App with modern UI.
- **Multi-Panel Support** - Seamlessly connects to Marzban and 3X-UI.
- **Glassmorphism Admin UI** - 5 stunning themes (Dark, Light, Neon, Hacker, Midnight).
- **Manual Payment Gateway** - Approve/Reject payments easily via the Admin Panel.
- **Live Server Stats** - Real-time CPU, RAM, and Server Load tracking animations.
- **Multilingual** - English, Russian, Turkish, and Turkmen built-in.

## 🚀 Installation

You can install KuroPanel on any Debian or Ubuntu server using a single automated script.

> **Security Note:** The setup script requires an installation password to prevent unauthorized executions. The password is `admin12345..`

```bash
wget -O setup.sh https://raw.githubusercontent.com/kuropanel4tm-crypto/KuroPanel/main/setup.sh && sudo bash setup.sh
```

### Steps During Installation:
1. When prompted, enter the installation password: `admin12345..`
2. You will then be asked to set up your **Admin Panel Username** and **Password**. 
3. The script will install all dependencies, set up a secure SQLite database, and configure a background service (`vpnbot`).

## 🛡 Security (Cloudflare 2FA)

To maximize security and hide your Admin Panel from unauthorized access, it is highly recommended to protect port `12321` using **Cloudflare Zero Trust**:
1. Add your server's domain to Cloudflare.
2. Go to **Zero Trust > Access > Applications**.
3. Create a policy for your admin path (e.g., `admin.yourdomain.com`).
4. Enforce Email OTP or PIN code (2FA) verification.

---
*Created for kuropanel4tm-crypto*
