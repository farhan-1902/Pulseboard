# ⚡ PulseBoard

A real-time server health monitoring dashboard built with Ruby on Rails. Devices register themselves, continuously POST system metrics, and the dashboard updates live via WebSocket — no page refresh required.

Built as a demonstration of Ruby on Rails core concepts including ActiveRecord, Action Cable, Turbo Streams, and RESTful API design.

---

## Features

- **Device Registration** — Register servers with a name and hostname. A unique API key is auto-generated per device for authenticated metric ingestion.
- **Metric Ingestion API** — Devices POST CPU, memory, and disk usage to a REST endpoint authenticated via `X-Api-Key` header.
- **Auto Alerting** — Alerts are automatically triggered when metrics cross defined thresholds (CPU > 85%, Memory > 85%, Disk > 90%).
- **Live Dashboard** — Device cards update in real time via Turbo Streams over WebSocket without any page reload.
- **Device Detail View** — Shows the latest metric readings, full alert history, and last 20 snapshots per device.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Ruby on Rails 7.2 |
| Database | SQLite (development) |
| Real-time | Action Cable + Hotwire Turbo Streams |
| Authentication | API key via request headers |
| Background Simulation | Custom Rake task |

---

## Architecture

```
Device (server/agent)
    │
    │  POST /api/v1/metrics
    │  X-Api-Key: <device_api_key>
    ▼
Api::V1::MetricsController
    │
    ├── Authenticates device via API key
    ├── Creates MetricSnapshot (ActiveRecord)
    ├── Checks thresholds → creates Alert if breached
    └── Broadcasts update via Turbo Streams
            │
            ▼
    Action Cable WebSocket
            │
            ▼
    Dashboard updates device card in place
```

### Data Models

**Device** — represents a registered server. Holds name, hostname, auto-generated API key, and current status.

**MetricSnapshot** — a point-in-time reading of CPU, memory, and disk usage. One device has many snapshots over time.

**Alert** — created automatically when a metric crosses its threshold. Records the metric type, value, threshold, and timestamp.

```
Device
  ├── has_many :metric_snapshots
  └── has_many :alerts
```

---

## Getting Started

### Prerequisites
- Ruby 3.3.0+
- Rails 7.2+
- SQLite3

### Setup

```bash
# Clone the repo
git clone https://github.com/yourusername/pulseboard.git
cd pulseboard

# Install dependencies
bundle install

# Set up the database
rails db:create db:migrate

# Seed with sample devices and metrics
rails db:seed

# Start the server
rails server
```

Visit `http://localhost:3000`

---

## API Reference

### POST /api/v1/metrics

Ingest a metric snapshot for a registered device.

**Headers**
```
Content-Type: application/json
X-Api-Key: <your_device_api_key>
```

**Body**
```json
{
  "cpu_percent": 72.4,
  "memory_percent": 58.1,
  "disk_percent": 45.0
}
```

**Response**
```json
{
  "status": "ok",
  "snapshot_id": 42
}
```

**Alert Thresholds**
| Metric | Threshold |
|---|---|
| CPU | > 85% |
| Memory | > 85% |
| Disk | > 90% |

---

## Simulating Live Metrics

Run the built-in simulator to POST metrics for all registered devices every 5 seconds:

```bash
rails simulate:run
```

Keep the dashboard open at `http://localhost:3000` — device cards update live as metrics arrive.

---

## Project Structure

```
app/
├── controllers/
│   ├── devices_controller.rb        # Dashboard, device registration
│   └── api/v1/metrics_controller.rb # Metric ingestion API
├── models/
│   ├── device.rb                    # Associations, status logic, API key generation
│   ├── metric_snapshot.rb           # Validations, Turbo Stream broadcast
│   └── alert.rb                     # Alert records
└── views/
    └── devices/
        ├── index.html.erb           # Dashboard (Turbo Stream subscriber)
        ├── show.html.erb            # Device detail, metric history, alerts
        ├── new.html.erb             # Device registration form
        └── _device.html.erb        # Device card partial (Turbo Frame)
lib/
└── tasks/
    └── simulate.rake                # Live metric simulator
```

---

## Key Rails Concepts Demonstrated

- **ActiveRecord** associations (`has_many`, `belongs_to`), validations, callbacks (`before_validation`, `after_create_commit`)
- **RESTful routing** with API namespace (`Api::V1`)
- **Action Cable** WebSocket server
- **Hotwire Turbo Streams** for live DOM updates without JavaScript
- **MVC architecture** with partials and layouts
- **Database migrations** and seed scripts