# Update Apt
echo "------------ Updating Apt ------------"
sudo apt-get update

# Install NGINX
echo "------------ Installing NGINX ------------"
sudo apt-get install -y nginx

# Start the NGINX service
echo "------------ Starting NGINX ------------"
sudo systemctl start nginx
sleep 5
if [ -e /var/run/nginx.pid ]; then echo "NGINX is running!"; fi
sleep 5

# Download Ops Agent
echo "------------ Downloading Ops Agent ------------"
curl -sSO https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.sh

# Install Ops Agent
echo "------------ Installing Ops Agent ------------"
sudo bash add-google-cloud-ops-agent-repo.sh --also-install

# Sleeping
echo "------------ Sleeping for 10 seconds ------------ "
sleep 10

#Configure NGINX to export to Cloud Ops agent
echo "------------ Configure NGINX for Ops Agent ------------"
sudo tee /etc/nginx/conf.d/status.conf > /dev/null << EOF
server {
    listen 80;
    server_name 127.0.0.1;
    location /nginx_status {
        stub_status on;
        access_log off;
        allow 127.0.0.1;
        deny all;
    }
    location / {
       root /dev/null;
    }
}
EOF

# Restart NGINX for new config to take effect
echo "------------ Restarting NGINX ------------ "
sudo service nginx reload
sleep 15

# Display NGINX status after reload
echo "------------ NGINX Connection Status:"
curl http://127.0.0.1:80/nginx_status

# Configures Ops Agent to collect telemetry from the app and restart Ops Agent.
echo "------------ Configuring Ops Agent to collect from NGINX ------------"
set -e

# Create a back up of the existing file so existing configurations are not lost.
echo "------------ Backing up existing config ------------"
echo "Copying /etc/google-cloud-ops-agent/config.yaml to /etc/google-cloud-ops-agent/config.yaml.bak"
sudo cp /etc/google-cloud-ops-agent/config.yaml /etc/google-cloud-ops-agent/config.yaml.bak

# Configure the Ops Agent.
echo "------------ Configuring the Ops Agent for NGINX telemetry ------------"
sudo tee /etc/google-cloud-ops-agent/config.yaml > /dev/null << EOF
metrics:
  receivers:
    nginx:
      type: nginx
      stub_status_url: http://127.0.0.1:80/nginx_status
  service:
    pipelines:
      nginx:
        receivers:
          - nginx
logging:
  receivers:
    nginx_access:
      type: nginx_access
    nginx_error:
      type: nginx_error
  service:
    pipelines:
      nginx:
        receivers:
          - nginx_access
          - nginx_error
EOF

# Restart Ops Agent for new config to take effect
echo "------------ Restarting Ops Agent ------------"
sudo service google-cloud-ops-agent restart
sleep 60

echo "------------ Script complete! ------------"