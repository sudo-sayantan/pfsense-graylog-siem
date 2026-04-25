#!/bin/bash
set -e

echo "===== SYSTEM UPDATE ====="
sudo apt update && sudo apt upgrade -y

echo "===== INSTALL DEPENDENCIES ====="
sudo apt install -y openjdk-17-jre-headless apt-transport-https uuid-runtime pwgen curl gnupg

# ===== ELASTICSEARCH =====
echo "===== INSTALL ELASTICSEARCH ====="

curl -fsSL https://artifacts.elastic.co/GPG-KEY-elasticsearch | \
  sudo gpg --dearmor -o /usr/share/keyrings/elasticsearch-keyring.gpg

echo "deb [signed-by=/usr/share/keyrings/elasticsearch-keyring.gpg] \
https://artifacts.elastic.co/packages/7.x/apt stable main" | \
sudo tee /etc/apt/sources.list.d/elastic-7.x.list

sudo apt update
sudo apt install -y elasticsearch=7.10.2

# Configure Elasticsearch
sudo sed -i 's/#cluster.name:.*/cluster.name: graylog/' /etc/elasticsearch/elasticsearch.yml
sudo sed -i 's/#network.host:.*/network.host: 127.0.0.1/' /etc/elasticsearch/elasticsearch.yml
sudo sed -i 's/#http.port:.*/http.port: 9200/' /etc/elasticsearch/elasticsearch.yml

# JVM tuning
echo "-Xms1g" | sudo tee /etc/elasticsearch/jvm.options.d/custom.options
echo "-Xmx1g" | sudo tee -a /etc/elasticsearch/jvm.options.d/custom.options

sudo systemctl daemon-reexec
sudo systemctl enable elasticsearch
sudo systemctl start elasticsearch

sleep 10
curl -s http://127.0.0.1:9200 || echo "Elasticsearch not ready"

# ===== MONGODB =====
echo "===== INSTALL MONGODB ====="

curl -fsSL https://pgp.mongodb.com/server-6.0.asc | \
  sudo gpg --dearmor -o /usr/share/keyrings/mongodb-keyring.gpg

echo "deb [signed-by=/usr/share/keyrings/mongodb-keyring.gpg] \
https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/6.0 multiverse" | \
sudo tee /etc/apt/sources.list.d/mongodb-org-6.0.list

sudo apt update
sudo apt install -y mongodb-org

sudo systemctl enable mongod
sudo systemctl start mongod

# ===== GRAYLOG =====
echo "===== INSTALL GRAYLOG ====="

wget https://packages.graylog2.org/repo/packages/graylog-5.2-repository_latest.deb
sudo dpkg -i graylog-5.2-repository_latest.deb

sudo apt update
sudo apt install -y graylog-server

# ===== CONFIGURE GRAYLOG =====
echo "===== CONFIGURE GRAYLOG ====="

SECRET=$(pwgen -N 1 -s 96)
PASSWORD="Admin@123"
HASH=$(echo -n $PASSWORD | sha256sum | awk '{print $1}')

sudo sed -i "s/^password_secret =.*/password_secret = $SECRET/" /etc/graylog/server/server.conf
sudo sed -i "s/^root_password_sha2 =.*/root_password_sha2 = $HASH/" /etc/graylog/server/server.conf
sudo sed -i "s|^#http_bind_address =.*|http_bind_address = 0.0.0.0:9000|" /etc/graylog/server/server.conf
sudo sed -i "s|^elasticsearch_hosts =.*|elasticsearch_hosts = http://127.0.0.1:9200|" /etc/graylog/server/server.conf

sudo systemctl daemon-reload
sudo systemctl enable graylog-server
sudo systemctl start graylog-server

# ===== GRAFANA =====
echo "===== INSTALL GRAFANA ====="

curl -fsSL https://packages.grafana.com/gpg.key | \
  sudo gpg --dearmor -o /usr/share/keyrings/grafana.gpg

echo "deb [signed-by=/usr/share/keyrings/grafana.gpg] \
https://packages.grafana.com/oss/deb stable main" | \
sudo tee /etc/apt/sources.list.d/grafana.list

sudo apt update
sudo apt install -y grafana

sudo systemctl enable grafana-server
sudo systemctl start grafana-server

# ===== FIREWALL =====
echo "===== CONFIGURE FIREWALL ====="

sudo ufw allow OpenSSH
sudo ufw allow 9000/tcp
sudo ufw allow 1514/udp
sudo ufw allow 3000/tcp
sudo ufw --force enable

echo "===== INSTALLATION COMPLETE ====="
echo "Graylog: http://<server-ip>:9000"
echo "Grafana: http://<server-ip>:3000"
echo "Username: admin"
echo "Password: $PASSWORD"