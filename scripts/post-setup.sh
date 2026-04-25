#!/bin/bash

echo "===== WAITING FOR GRAYLOG TO START ====="
sleep 30

GRAYLOG_USER="admin"
GRAYLOG_PASS="Admin@123"

echo "===== CREATING GRAYLOG SYSLOG INPUT ====="

curl -u $GRAYLOG_USER:$GRAYLOG_PASS \
  -H "Content-Type: application/json" \
  -H "X-Requested-By: cli" \
  -X POST http://127.0.0.1:9000/api/system/inputs \
  -d '{
    "title": "Syslog UDP",
    "type": "org.graylog2.inputs.syslog.udp.SyslogUDPInput",
    "global": true,
    "configuration": {
      "bind_address": "0.0.0.0",
      "port": 1514,
      "recv_buffer_size": 262144,
      "number_worker_threads": 2
    }
  }'

echo "===== CONFIGURING GRAFANA DATASOURCE ====="

sudo mkdir -p /etc/grafana/provisioning/datasources

sudo tee /etc/grafana/provisioning/datasources/graylog.yaml > /dev/null <<EOF
apiVersion: 1

datasources:
  - name: Elasticsearch
    type: elasticsearch
    access: proxy
    url: http://localhost:9200
    database: "graylog_*"
    jsonData:
      esVersion: 70
      timeField: "@timestamp"
EOF

sudo systemctl restart grafana-server

echo "===== VALIDATION ====="

echo "Checking ports..."
sudo ss -tulnp | grep -E '1514|9000|3000|9200'

echo "Checking Graylog inputs..."
curl -u admin:Admin@123 http://127.0.0.1:9000/api/system/inputs

echo "===== SETUP COMPLETE ====="
echo "Graylog: http://<server-ip>:9000"
echo "Grafana: http://<server-ip>:3000"