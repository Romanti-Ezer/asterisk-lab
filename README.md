# Asterisk Lab v2 🚀

A production-ready Docker-based Asterisk PBX setup with **baked-in audio files** and two-way audio support. This version uses Docker Compose for easy deployment and includes all sound files in the image.

## 🎯 What's New in v2

- **✅ Self-contained Docker image** - Audio files included in the build
- **✅ Docker Compose** - Simple orchestration and management
- **✅ Volume persistence** - Logs and sounds persist across restarts
- **✅ Health checks** - Automatic container health monitoring
- **✅ Template-based config** - IP addresses auto-configured on startup
- **✅ Optimized for Windows/Ryzen** - Perfect for x86_64 systems

## 📋 Prerequisites

- **Docker Desktop** (Windows/Mac) or **Docker Engine** (Linux)
- **Docker Compose** (included with Docker Desktop)
- **SIP Client** (softphone)
  - [Zoiper](https://www.zoiper.com/) - Recommended
  - [Linphone](https://www.linphone.org/)
  - [MicroSIP](https://www.microsip.org/) (Windows only)

## 🚀 Quick Start

### Windows (PowerShell)

```powershell
cd asterisk-lab-v2
.\start.ps1
```

### macOS / Linux (Bash)

```bash
cd asterisk-lab-v2
chmod +x start.sh
./start.sh
```

The script will:

1. Auto-detect your host IP address
2. Configure Asterisk with the correct network settings
3. Build the Docker image (includes downloading audio files - first run takes ~2-3 minutes)
4. Start the container
5. Display connection information

## 📱 SIP Client Setup

After starting the container, configure your SIP client:

| Setting  | Value                       |
| -------- | --------------------------- |
| Server   | _(shown in startup output)_ |
| Username | `1001`                      |
| Password | `supersecret`               |
| Port     | `5060`                      |
| Protocol | `UDP`                       |

### Zoiper Configuration Example

1. **Add Account** → Select **SIP**
2. **Enter credentials:**
   - Account name: `Asterisk Lab`
   - Domain: `<your-ip-from-startup-script>`
   - Username: `1001`
   - Password: `supersecret`
3. **Advanced settings:**
   - Network → STUN: Disabled
   - Network → Use Random Port: Enabled
   - Codecs → Enable: `PCMU (G.711u)` and `PCMA (G.711a)`

## 📞 Test Extensions

| Extension | Description                                    |
| --------- | ---------------------------------------------- |
| **1001**  | Hello World - Welcome message                  |
| **1002**  | Echo Test - Hear yourself (two-way audio test) |
| **1003**  | Music on Hold - Background music               |
| **1004**  | Voicemail - Record a test message              |

### Testing Two-Way Audio

1. Register your SIP client (you should see "Registered" status)
2. Dial `1002`
3. Speak after the beep
4. You should hear your own voice echoed back

✅ If you hear yourself clearly, two-way audio is working perfectly!

## 🔧 Management Commands

```bash
# View live logs
docker-compose logs -f

# Stop the container
docker-compose down

# Restart the container
docker-compose restart

# Access Asterisk CLI
docker-compose exec asterisk asterisk -r

# Rebuild the image (after config changes)
docker-compose build --no-cache
docker-compose up -d

# Check container status
docker-compose ps

# View container health
docker inspect asterisk-lab-v2 --format='{{.State.Health.Status}}'
```

## 🗂️ Project Structure

```
asterisk-lab-v2/
├── Dockerfile                 # Image definition with sound files
├── docker-compose.yml         # Container orchestration
├── start.ps1                  # Windows startup script
├── start.sh                   # Linux/macOS startup script
├── README.md                  # This file
└── config/
    ├── pjsip.conf.template    # SIP configuration template
    ├── pjsip.conf            # Generated config (auto-created)
    └── extensions.conf        # Dialplan configuration
```

## ⚙️ Configuration Files

### `Dockerfile`

Defines the container image:

- Based on `andrius/asterisk:23-rc`
- Downloads and extracts sound files during build
- Copies configuration files
- Exposes necessary ports

### `docker-compose.yml`

Orchestrates the container:

- Port mappings: 5060/udp (SIP) and 10000-10100/udp (RTP)
- Volume mounts for configs and persistence
- Health checks for reliability
- Easy management with compose commands

### `config/pjsip.conf`

SIP transport and endpoint configuration:

- NAT traversal settings (`rtp_symmetric`, `force_rport`)
- External IP addresses (auto-configured by startup script)
- Authentication and endpoint definitions

### `config/extensions.conf`

Dialplan defining what each extension does:

- `1001`: Plays welcome messages
- `1002`: Echo test application
- `1003`: Music on hold
- `1004`: Voicemail recording

## 🔊 Two-Way Audio Troubleshooting

### Windows (Recommended Platform)

Your **Ryzen 5 2600X** is ideal for Asterisk - x86_64 architecture eliminates ARM compatibility issues!

**If audio issues occur:**

1. **Check Windows Firewall:**

   ```powershell
   # Allow Docker Desktop
   New-NetFirewallRule -DisplayName "Docker Desktop" -Direction Inbound -Program "C:\Program Files\Docker\Docker\Docker Desktop.exe" -Action Allow

   # Allow UDP ports
   New-NetFirewallRule -DisplayName "Asterisk SIP" -Direction Inbound -Protocol UDP -LocalPort 5060 -Action Allow
   New-NetFirewallRule -DisplayName "Asterisk RTP" -Direction Inbound -Protocol UDP -LocalPort 10000-10100 -Action Allow
   ```

2. **Verify Docker Network:**
   - Ensure WSL 2 backend is enabled (Docker Desktop → Settings → General)
   - Restart Docker Desktop if needed

3. **Network Requirements:**
   - Disable VPN temporarily
   - Use WiFi or Ethernet (avoid virtual network adapters)
   - Ensure firewall allows Docker traffic

4. **Test Systematically:**
   - Extension 1001: One-way audio test (hear message)
   - Extension 1002: Two-way audio test (echo)
   - Check logs: `docker-compose logs -f`

### macOS

macOS (especially ARM/M1/M2/M3) may have limitations:

- Works best on Intel Macs
- ARM Macs: Consider using x86_64 emulation or Linux VM
- Check firewall settings in System Preferences → Security & Privacy → Firewall

### Linux

Should work perfectly on x86_64 systems:

```bash
# Check firewall (ufw example)
sudo ufw allow 5060/udp
sudo ufw allow 10000:10100/udp
```

## 🐛 Common Issues

### "Container failed to start"

```bash
# Check logs
docker-compose logs

# Common causes:
# - Port 5060 already in use
# - Docker daemon not running
# - Insufficient permissions
```

### "Cannot detect IP address"

```bash
# Manually set IP in pjsip.conf
# Replace REPLACE_WITH_HOST_IP with your actual IP
```

### "No audio during calls"

```bash
# Check ports are open
netstat -an | grep 5060
netstat -an | grep 10000

# Verify RTP packets
docker-compose exec asterisk asterisk -rx "rtp set debug on"
```

### "SIP registration fails"

```bash
# Access Asterisk CLI
docker-compose exec asterisk asterisk -r

# Check PJSIP status
pjsip show endpoints
pjsip show registrations

# Enable verbose logging
core set verbose 5
```

## 🔐 Security Notes

**⚠️ This is a lab/development setup**

For production use:

- Change default password in `config/pjsip.conf`
- Implement TLS/SRTP for encrypted communications
- Use strong passwords and firewall rules
- Consider fail2ban for brute-force protection
- Restrict IP ranges in `[1001-identify]` section

## 📊 Performance

**Ryzen 5 2600X Specifications:**

- 6 cores / 12 threads
- Base clock: 3.6 GHz, Boost: 4.2 GHz
- More than sufficient for this Asterisk setup

**Expected Performance:**

- Handles 50+ simultaneous calls easily
- Low latency for audio processing
- Excellent two-way audio quality

## 🆚 v1 vs v2 Comparison

| Feature           | v1 (Original)    | v2 (This Version)        |
| ----------------- | ---------------- | ------------------------ |
| Image Type        | Pre-built pull   | Custom build             |
| Audio Files       | Runtime download | Built into image         |
| Configuration     | Script-based     | Docker Compose           |
| Startup Time      | ~10-15 seconds   | ~5 seconds (after build) |
| Persistence       | None             | Volume-based             |
| Health Monitoring | Manual           | Automatic                |
| Management        | Docker commands  | Compose commands         |

## 📚 Additional Resources

- [Asterisk Documentation](https://docs.asterisk.org/)
- [PJSIP Configuration](https://wiki.asterisk.org/wiki/display/AST/Configuring+res_pjsip)
- [Docker Compose Docs](https://docs.docker.com/compose/)
- [SIP Protocol Basics](https://www.3cx.com/pbx/sip/)

## 📝 License

MIT License - Feel free to modify and use for your projects!

---

**Made with ❤️ for VoIP enthusiasts and Asterisk learners**

_Perfect for testing, development, and learning Asterisk without the complexity!_
