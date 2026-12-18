#!/bin/bash
# 1. Update and install Apache + PHP
sudo yum update -y
sudo yum install -y httpd wget ruby

# Install PHP 8.2 (Standard for Amazon Linux 2023)
sudo yum install -y php php-cli php-common

# 2. Start Apache and make sure it starts on boot
sudo systemctl start httpd
sudo systemctl enable httpd

# 3. Create a temporary health check file so the ALB turns "Healthy"
echo "OK" > /var/www/html/health.html
# Also put a placeholder index so it doesn't 403
echo "Waiting for CodeDeploy..." > /var/www/html/index.php

# 4. Install CodeDeploy Agent
REGION=$(curl -s http://169.254.169.254/latest/meta-data/placement/region)
wget https://aws-codedeploy-us-west-2.s3.us-west-2.amazonaws.com/latest/install
chmod +x ./install
sudo ./install auto

# 5. Start the Agent
sudo systemctl start codedeploy-agent
sudo systemctl enable codedeploy-agent