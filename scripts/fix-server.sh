#!/bin/bash
set -e

# Install Docker
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

ARCH=$(dpkg --print-architecture)
CODENAME=$(lsb_release -cs)
echo "deb [arch=$ARCH signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $CODENAME stable" > /etc/apt/sources.list.d/docker.list

apt-get update -qq
apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-compose-plugin fail2ban

# Start services
systemctl enable --now docker
usermod -aG docker ubuntu

# Wait for Docker
timeout 30 sh -c 'until docker info >/dev/null 2>&1; do sleep 2; done'

# Install CloudWatch Agent
wget -q https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb -O /tmp/cwagent.deb
dpkg -i -E /tmp/cwagent.deb

# CloudWatch config
mkdir -p /opt/aws/amazon-cloudwatch-agent/etc
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << 'CWEOF'
{
  "metrics": {
    "metrics_collected": {
      "mem": { "measurement": ["mem_used_percent"] },
      "disk": { "measurement": ["disk_used_percent"], "resources": ["/"] }
    }
  }
}
CWEOF

/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

# Build and start sample app
mkdir -p /opt/app
cat > /opt/app/Dockerfile << 'DKEOF'
FROM nginx:1.27-alpine
COPY index.html /usr/share/nginx/html/index.html
DKEOF

cat > /opt/app/index.html << 'HTMLEOF'
<!DOCTYPE html>
<html>
<head><title>AWS Project 1</title></head>
<body>
  <h1>AWS Project 1</h1>
  <p>Instance: ubuntu.company.internal</p>
  <p>Built by: Terraform + cloud-init</p>
</body>
</html>
HTMLEOF

cat > /opt/app/docker-compose.yml << 'DCEOF'
services:
  app:
    build: .
    container_name: sample-app
    restart: unless-stopped
    ports:
      - "80:80"
DCEOF

cd /opt/app && docker compose up -d --build

# Verify
echo "=== VERIFICATION ==="
docker ps
curl -sf http://localhost:80 && echo -e "\nApp: OK" || echo -e "\nApp: FAILED"
systemctl is-active docker
systemctl is-active fail2ban
systemctl is-active amazon-cloudwatch-agent
echo "=== DONE ==="
