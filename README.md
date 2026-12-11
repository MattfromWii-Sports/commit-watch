# commit-watch

A Python CLI tool for IP address and domain name investigation. Given an IP or domain, it queries multiple threat intelligence APIs to produce a geolocation, abuse reputation, open port, and WHOIS report. A Jenkins CI/CD pipeline runs security checks, unit tests, and publishes a Docker image on every commit.

---

## Features

- **IP Lookup** — geolocation, ISP, and ASN via [ip-api.com](http://ip-api.com)
- **Abuse Check** — abuse confidence score and report history via [AbuseIPDB](https://www.abuseipdb.com)
- **Port & CVE Scan** — passive open port and known CVE lookup via [Shodan InternetDB](https://internetdb.shodan.io)
- **Latency Check** — reachability and average ping latency
- **Domain Lookup** — WHOIS registrar and registrant data via `python-whois`
- **Domain Reputation** — malicious/suspicious verdict via [VirusTotal](https://www.virustotal.com)
- **Report Download** — saves results to a timestamped `.txt` file in your Downloads folder
- **API Key Persistence** — prompts for missing API keys on first run and saves them to `app/.env`

---

## Project Structure

```
commit-watch/
├── app/
│   ├── ip-lookup.py        # Main application
│   ├── .env                # API keys (git-ignored)
│   └── .env.example        # Key template
├── tests/
│   └── test_ip_lookup.py   # Unit and integration tests
├── Dockerfile
├── Jenkinsfile
├── .bandit                 # Bandit security scanner config
└── requirements.txt
```

---

## Requirements

- Python 3.11+
- pip dependencies (see `app/requirements.txt`):
  - `requests`
  - `python-dotenv`
  - `python-whois`
  - `pytest` (testing)
  - `bandit` (security scanning)

---

## Setup

**1. Clone the repository**

```bash
git clone <repo-url>
cd commit-watch
```

**2. Create a virtual environment and install dependencies**

```bash
python -m venv .venv
# Windows
.venv\Scripts\activate
# macOS/Linux
source .venv/bin/activate

pip install -r app/requirements.txt
```

**3. Configure API keys**

Copy the example env file and fill in your keys:

```bash
cp app/.env.example app/.env
```

```env
ABUSEIPDB_API_KEY=your_abuseipdb_key_here
VIRUSTOTAL_API_KEY=your_virustotal_key_here
```

If keys are missing when the app runs, it will prompt you to enter them and save them to `app/.env` automatically.

| Key | Where to get it |
|---|---|
| `ABUSEIPDB_API_KEY` | [abuseipdb.com/account/api](https://www.abuseipdb.com/account/api) |
| `VIRUSTOTAL_API_KEY` | [virustotal.com/gui/my-apikey](https://www.virustotal.com/gui/my-apikey) |

---

## Usage

```bash
cd app
python ip-lookup.py
```

At the prompt, enter:
- An **IPv4 or IPv6 address** (e.g. `8.8.8.8`, `2001:4860:4860::8888`)
- A **domain name** (e.g. `google.com`)
- Leave blank to look up **your own public IP**
- Enter `q` or `quit` to exit

For IP lookups, you will also be prompted for specific ports to check (comma-separated), or press Enter to skip.

After each lookup, you can choose to download the results as a `.txt` file to your Downloads folder.

---

## Running Tests

```bash
python -m pytest tests/ -v
```

Tests mock all external API calls so no live network requests are made. 40+ unit and integration tests cover:

- IP and domain validation
- Geolocation, AbuseIPDB, VirusTotal, Shodan, and latency functions
- Output formatting
- File download output

---

## Docker

**Build the image**

```bash
docker build -t commit-watch .
```

**Run with API keys**

```bash
docker run -it \
  -e ABUSEIPDB_API_KEY=your_key \
  -e VIRUSTOTAL_API_KEY=your_key \
  commit-watch
```

The published image is available on Docker Hub: [`matthewdocker26/commit-watch`](https://hub.docker.com/r/matthewdocker26/commit-watch)

---

## CI/CD Pipeline (Jenkins)

The `Jenkinsfile` defines a pipeline that runs on every push and pull request.

| Stage | Description |
|---|---|
| **Checkout and Information** | Prints branch, commit, and author |
| **Setup and Install Dependencies** | Creates a virtualenv, installs dependencies, and writes `app/.env` from Jenkins credentials |
| **Security and Vulnerability Checks** | Runs `bandit` static analysis against `app/` |
| **Unit and Integration Tests** | Runs the full `pytest` suite |
| **Docker Image Release** | Builds and pushes to Docker Hub — only on `main` or PRs targeting `main` |

Build notifications (pass/fail, branch, commit, author, build link) are sent to a **Webex** room after every run.

### Jenkins Credentials Required

| Credential ID | Description |
|---|---|
| `abuseipdb-api-key` | AbuseIPDB API key |
| `virustotal-api-key` | VirusTotal API key |
| `DOCKERHUB_CREDS` | Docker Hub username and password |
| `webex-bot-token` | Webex bot token |
| `webex-room-id` | Webex room ID to post notifications to |

---

## Security

Static analysis is handled by [Bandit](https://bandit.readthedocs.io). The `.bandit` config skips two rules that are not applicable:

- `B404` — `subprocess` import (used with `shell=False`)
- `B603` — `subprocess` call without `shell=True` (intentional)

The `tests/` directory and `.venv/` are excluded from scanning.
