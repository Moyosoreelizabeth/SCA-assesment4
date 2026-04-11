#!/bin/bash

# Exit immediately if a command fails
set -e

echo "Starting provisioning..."

#############################################
#  UPDATE SYSTEM PACKAGES
#############################################
echo "Updating system packages..."
sudo apt update -y
sudo apt upgrade -y

#############################################
#  INSTALL DOCKER
#############################################
if command -v docker &> /dev/null; then
echo "Installing Docker..."
else
# Install required packages
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common

# Add Docker’s official GPG key
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \ | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Add Docker repository
sudo add-apt-repository \
   echo \
      "deb [arch=$(dpkg --print-architecture) \
      signed-by=/etc/apt/keyrings/docker.gpg] \
      https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" \
      | tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker Engine + Compose plugin
sudo apt update -y
sudo apt install -y docker-ce docker-ce-cli \
containerd.io docker-compose-plugin

# Start and enable Docker
sudo systemctl start docker
sudo systemctl enable docker

# Allow ubuntu user to run Docker without sudo
sudo usermod -aG docker ubuntu


# INSTALL AWS CLI
if command -v aws &> /dev/null; then
    echo "AWS CLI is already installed. Skipping."
else
    apt-get install -y unzip
    curl -fsSL \
      "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
      -o "/tmp/awscliv2.zip"
    unzip -qo /tmp/awscliv2.zip -d /tmp
    /tmp/aws/install
    rm -rf /tmp/awscliv2.zip /tmp/aws
fi
 
# Verify the IAM Role is working
if aws sts ge.,t-caller-identity &> /dev/null; then
    echo "IAM Role detected. AWS CLI is authenticated."
else
    echo "WARNING: No IAM Role detected!"
fi

#############################################
#  MOUNT EBS VOLUME
#############################################
echo "Mounting EBS volume..."
EBS_DEVICE="/dev/nvme1n1"
MOUNT_POINT="/mnt/mysql-data"
mkdir -p "$MOUNT_POINT"

# Check if already mounted
if mount | grep -q "$MOUNT_POINT"; then
    echo "Already mounted. Skipping."
else
    if [ ! -b "$EBS_DEVICE" ]; then
        echo "Device not found. Is EBS volume attached?"
    else
        # Check if already formatted
        if ! blkid "$EBS_DEVICE" &> /dev/null; then
            echo "No filesystem found. Formatting..."
            mkfs -t ext4 "$EBS_DEVICE"
    fi

    # Mount the volume
    sudo mount "$EBS_DEVICE" "$MOUNT_POINT"

    # Add to fstab for automatic mount on reboot
        if ! grep -q "$MOUNT_POINT" /etc/fstab; then
            UUID=$(blkid -s UUID -o value "$EBS_DEVICE")
            echo "UUID=$UUID  $MOUNT_POINT  ext4  defaults,nofail  0  2" \
                >> /etc/fstab
fi

#########################################
#  SET PERMISSIONS
#############################################
echo "Setting permissions for Docker..."

# Give ubuntu user ownership
sudo chown -R ubuntu:ubuntu /mnt/mysql-data

# Set proper permissions
sudo chmod -R 755 /mnt/mysql-data

#############################################
#  FINAL MESSAGE
#############################################
echo "Provisioning complete!"
echo "You can now deploy your WordPress Docker containers."
