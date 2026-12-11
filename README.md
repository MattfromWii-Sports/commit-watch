# CommitWatch: A GitHub-Triggered CI/CD Deployment Tracker

A Python CLI tool for IP address and domain name investigation, backed by a fully automated CI/CD pipeline. Pushing to GitHub triggers Jenkins via a webhook, which runs security checks, unit tests, and other steps. The result of the CI/CD pipeline is published to a Webex room.

---

## Overview

CommitWatch integrates GitHub webhooks with a Jenkins pipeline hosted on an AWS EC2 instance. Every commit or pull request automatically runs the pipeline. Developers receive real-time pass/fail notifications in Webex Teams without any manual intervention.

---

## Features

### IP & Domain Investigation (Python CLI)

- **IP Lookup** — geolocation, ISP, and ASN via [ip-api.com](http://ip-api.com)
- **Abuse Check** — abuse confidence score and report history via [AbuseIPDB](https://www.abuseipdb.com)
- **Port & CVE Scan** — passive open port and known CVE lookup via [Shodan InternetDB](https://internetdb.shodan.io)
- **Latency Check** — reachability and average ping latency
- **Domain Lookup** — WHOIS registrar and registrant data via `python-whois`
- **Domain Reputation** — malicious/suspicious verdict via [VirusTotal](https://www.virustotal.com)
- **Report Download** — saves results to a timestamped `.txt` file in your Downloads folder
- **API Key Persistence** — prompts for missing API keys on first run and saves them to `app/.env`

### CI/CD Pipeline

- GitHub webhook triggers Jenkins on every push or pull request
- Automated security scanning, unit testing, and Docker image release
- Build status notifications posted to Webex Teams after every run

---

## System Architecture

```
Developer
   │
   ▼ Push / Pull Request
GitHub Repository
   │
   ▼ GitHub Webhook
Jenkins (AWS EC2 Instance)
   │
   ├── Checkout and Information
   ├── Virtual Environment Setup
   ├── Security and Vulnerability Checks (Bandit)
   ├── Unit and Integration Tests (pytest)
   ├── Docker Image Release → Docker Hub  [main branch only]
   │
   ▼ Post-build
Webex Teams (Build Status Notification)
```

---

## Project Structure

```
commit-watch/
├── app/
│   ├── ip-lookup.py        # Main CLI application
│   ├── requirements.txt    # Python dependencies
│   ├── .env                # API keys (not committed)
│   └── .env.example        # Template for required keys
├── tests/
│   ├── test_ip_lookup.py   # Unit and integration tests
│   ├── commit_test.py      # Pipeline validation tests
│   └── test_dummy.py
├── Dockerfile
└── Jenkinsfile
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
- An **IPv4** (e.g. `8.8.8.8`)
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

Tests mock all external API calls so no live network requests are made. Test coverage includes:

- IP and domain validation
- Geolocation, AbuseIPDB, VirusTotal, Shodan, and latency functions
- Output formatting
- File download output

---

The published image is available on Docker Hub: [`matthewdocker26/commit-watch`](https://hub.docker.com/r/matthewdocker26/commit-watch)

---

## CI/CD Pipeline (Jenkins)

The `Jenkinsfile` defines a multi-branch pipeline that runs on every push and pull request.

| Stage | Description |
|---|---|
| **Checkout and Information** | Clones the repository; logs branch, commit hash, and author |
| **Setup and Install Dependencies** | Creates a Python virtual environment, installs `requirements.txt`, and writes `app/.env` from Jenkins credentials |
| **Security and Vulnerability Checks** | Runs `bandit` static analysis against `app/` to catch known Python security flaws |
| **Unit and Integration Tests** | Runs the full `pytest` suite |
| **Docker Image Release** | Builds and pushes to Docker Hub — only on `main` or PRs targeting `main` |
| **Reporting and Notification** | Posts a build summary (status, branch, commit, author, build link) to a Webex Teams room |

---

## Branch Strategy

| Branch | Purpose |
|---|---|
| `main` | Stable, production-ready code. Docker image is published from here. |
| `stage` | Pre-production staging. Changes from `dev` are tested here before merging to `main`. |
| `dev` | Active development. New features and fixes are integrated here first. |

Pull requests are used for all merges, enabling peer review before changes advance between branches.
