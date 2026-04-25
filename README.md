# 🔐 SIEM Implementation using pfSense, Snort, Graylog & Grafana

![SIEM](https://img.shields.io/badge/SIEM-Implementation-blue)
![Platform](https://img.shields.io/badge/Platform-Ubuntu-orange)
![Logs](https://img.shields.io/badge/Logs-Real--Time-green)
![Status](https://img.shields.io/badge/Status-Production--Tested-success)

---

## 📌 Overview

This repository contains a **real-world SIEM implementation** built using firewall logs and IDS/IPS alerts.

Logs are collected from a firewall running Snort, processed through Graylog, stored in Elasticsearch, and visualized in Grafana dashboards for real-time monitoring and analysis.

---

## 🧱 Architecture

The following diagram represents the real-time flow of security logs from firewall to visualization.

```mermaid
flowchart LR
    A["pfSense + Snort IDS/IPS"] -->|Syslog Logs| B["Graylog Processing"]
    B -->|Indexed Data| C["Elasticsearch"]
    C -->|Queries| D["Grafana Dashboard"]

    classDef source fill:#111827,color:#fff
    classDef process fill:#1d4ed8,color:#fff
    classDef storage fill:#047857,color:#fff
    classDef viz fill:#b45309,color:#fff

    class A source
    class B process
    class C storage
    class D viz
```

---

## ⚙️ Tech Stack

* pfSense
* Snort
* Graylog
* Elasticsearch
* Grafana

---

## 🚀 Features

* Real-time firewall log monitoring
* IDS/IPS alert visualization
* Custom log parsing using Graylog pipeline
* Source IP and attack analysis
* Geo-location based attack tracking
* Grafana SIEM dashboards

---

## 🛠️ Deployment

### 🔹 Automated Setup

```bash
cd scripts
chmod +x install.sh
./install.sh

chmod +x post-setup.sh
./post-setup.sh
```

---

### 🔹 Manual Configuration

#### Graylog Input

* URL: `http://<server-ip>:9000`
* System → Inputs → Syslog UDP
* Port: `1514`

#### pfSense Logging

```
udp://<graylog-ip>:1514
```

#### Grafana

* URL: `http://<server-ip>:3000`
* Add Elasticsearch datasource
* Index: `graylog_*`

---

## 🔍 Log Parsing

Snort logs are parsed into structured fields using Graylog pipeline rules.

📄 File:

```
configs/snort-pipeline-rule.txt
```

Extracted fields:

* Alert message
* Classification
* Priority
* Source/Destination IP
* Ports & Protocol

---

## 📊 Dashboard Preview

![SIEM Dashboard](screenshots/grafana-dashboard.png)

---

## 📁 Project Structure

```
pfsense-graylog-siem/
├── scripts/
├── configs/
├── manual-setup/
├── screenshots/
└── README.md
```

---

## ⚠️ Notes

* Elasticsearch version is pinned for Graylog compatibility
* Default Ports:

  * Graylog → 9000
  * Grafana → 3000
  * Syslog → 1514 UDP

---

## 🔮 Future Improvements

* Migration to OpenSearch
* Alerting (Email / Slack integration)
* TLS/HTTPS setup
* Multi-node deployment

---

## 👤 Author

**Sayantan Bose**

---

⭐ If you found this useful, consider giving a star!
