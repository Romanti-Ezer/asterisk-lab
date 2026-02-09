# Asterisk Lab 🚀

Docker-based Asterisk PBX for testing VoIP with two-way audio support. Sound files are baked into the image for quick deployment.

## Prerequisites

- **Docker Desktop** (Windows/Mac) or **Docker Engine** (Linux)
- **Docker Compose** (included with Docker Desktop)
- **SIP Client** (softphone)
  - [Zoiper](https://www.zoiper.com/) - Recommended
  - [Linphone](https://www.linphone.org/)
  - [MicroSIP](https://www.microsip.org/) (Windows only)

## 🚀 Quick Start

##Docker Desktop (Windows/Mac) or Docker Engine (Linux)

- SIP Client: [Zoiper](https://www.zoiper.com/), [Linphone](https://www.linphone.org/), or [MicroSIP](https://www.microsip.org/)

## Quick Start

**Windows:**

```powershell
.\start.ps1
```

**macOS/Linux:**

```bash
chmod +x start.sh && ./start.sh
```

The script detects your IP, configures Asterisk, builds the image (~2-3 min first run), and starts the container.

## SIP Client Configuration |

| Protocol | `UDP` |

### Zoiper Configuration Example

1. **Add Account** → Select **SIP**
2. **Enter credentials:**
   - Account name: `Asterisk Lab`
     Use the IP shown in startup output:

| Setting  | Value              |
| -------- | ------------------ |
| Server   | (shown in startup) |
| Username | `1001`             |
| Password | `supersecret`      |
| Port     | `5060`             |
| Protocol | UDP                |

| Enable codecs: PCMU (G.711u) and PC |
| ----------------------------------- | ------------------- |
| **1001**                            | Hello World message |
| **1002**                            | Echo test (two-way) |
| **1003**                            | Music on hold       |
| **1004**                            | Voicemail           |

Dial **1002** to test two-way audio - you should hear yourself.

## Docker

# Access Asterisk CLI

docker-compose exec asterisk asterisk -r

# Rebuild the image (after config changes)

docker-compose build --no-cache
docker-compose up -d

# Check container status

docker-compose ps
ogs
docker-compose logs -f

# Stop

docker-compose down

# Restart

docker-compose restart

# Asterisk CLI

docker-compose exec asterisk asterisk -r

# Rebuild after config changes

docker-compose build --no-cache && docker-compose up -d

````

## Troubleshooting

**No audio:**
- Check firewall allows UDP ports 5060 and 10000-10100
- Disable VPN temporarily
- View logs: `docker-compose logs -f`

**Can't register:**
- Verify IP address shown in startup
- Check SIP client codec settings (enable G.711u/a)
- Access Asterisk CLI and run: `pjsip show endpoints`

**Windows firewall:**
```powershell
New-NetFirewallRule -DisplayName "Asterisk SIP" -Direction Inbound -Protocol UDP -LocalPort 5060 -Action Allow
New-NetFirewallRule -DisplayName "Asterisk RTP" -Direction Inbound -Protocol UDP -LocalPort 10000-10100 -Action Allow
````

## License

MIT
