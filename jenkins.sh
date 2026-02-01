#!/bin/bash

#resize disk from 20GB to 50GB
growpart /dev/nvme0n1 4

lvextend -L +10G /dev/RootVG/rootVol
lvextend -L +10G /dev/mapper/RootVG-varVol
lvextend -l +100%FREE /dev/mapper/RootVG-varTmpVol

xfs_growfs /
xfs_growfs /var/tmp
xfs_growfs /var


## install Jenkins and JAVA

# curl -o /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
# rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
# yum install fontconfig java-17-openjdk jenkins -y
# yum install jenkins -y
# ystemctl daemon-reload
# systemctl enable jenkins
# systemctl start jenkins

sudo curl -fsSL https://pkg.jenkins.io/redhat-stable/jenkins.repo \
| tee /etc/yum.repos.d/jenkins.repo

sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

sudo dnf install -y java-17-openjdk fontconfig

sudo dnf clean all
sudo dnf makecache

sudo dnf install -y jenkins

sudo systemctl daemon-reexec
sudo systemctl enable jenkins
sudo systemctl start jenkins

sudo systemctl status jenkins

# cat /var/lib/jenkins/secrets/initialAdminPassword