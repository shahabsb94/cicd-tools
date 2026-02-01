#!/bin/bash

#resize disk from 20GB to 50GB
growpart /dev/nvme0n1 4

lvextend -L +10G /dev/mapper/RootVG-homeVol
lvextend -L +10G /dev/mapper/RootVG-varVol
lvextend -l +100%FREE /dev/mapper/RootVG-varTmpVol

xfs_growfs /home
xfs_growfs /var/tmp
xfs_growfs /var

yum install java-17-openjdk -y

yum install -y yum-utils
yum-config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
yum -y install terraform
dnf module disable nodejs -y
dnf module enable nodejs:20 -y
dnf install nodejs -y
yum install zip -y

# docker
yum install -y yum-utils
yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
yum install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y
systemctl start docker
systemctl enable docker
usermod -aG docker ec2-user

curl -O curl -O https://s3.us-west-2.amazonaws.com/amazon-eks/1.33.0/2025-05-01/bin/linux/amd64/kubectl
chmod +x ./kubectl
mv kubectl /usr/local/bin/kubectl

curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
chmod 700 get_helm.sh
./get_helm.sh

dnf install maven -y



# ✅ OPTION 1 — FREE SPACE by shrinking another LV (Recommended for your current server)

# 👉 Use this when:
# You already have 50 GB root disk and want /home ≈ 20 GB without adding a new disk

# Current situation (example)
# /home     = 11G   (you want ~20G)
# /var/tmp  = 12G   (mostly unused)


# So we will:
# 👉 Reduce /var/tmp
# 👉 Give that space to /home

# STEP 1 — Stop services using /var/tmp

# (usually Docker)

# sudo systemctl stop docker
# sudo systemctl stop containerd

# STEP 2 — Unmount /var/tmp
# sudo umount /var/tmp


# Verify:

# mount | grep var/tmp


# (no output = good)

# STEP 3 — Remove /var/tmp logical volume
# sudo lvremove /dev/mapper/RootVG-varTmpVol


# Type y

# 👉 This frees ~12GB

# STEP 4 — Recreate /var/tmp smaller (4GB)
# sudo lvcreate -L 4G -n varTmpVol RootVG
# sudo mkfs.xfs /dev/mapper/RootVG-varTmpVol

# STEP 5 — Mount /var/tmp back
# sudo mount /dev/mapper/RootVG-varTmpVol /var/tmp
# echo "/dev/mapper/RootVG-varTmpVol /var/tmp xfs defaults 0 0" | sudo tee -a /etc/fstab

# STEP 6 — Extend /home to ~20GB
# sudo lvextend -L +8G /dev/mapper/RootVG-homeVol
# sudo xfs_growfs /home

# STEP 7 — Start Docker again
# sudo systemctl start docker
# sudo systemctl start containerd

# ✅ RESULT
# /home     ≈ 19–20 GB
# /var/tmp  = 4 GB


# ✔ No new disk
# ✔ Safe
# ✔ Works immediately