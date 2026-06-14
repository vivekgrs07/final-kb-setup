#!/bin/bash

KUBERNETES_VERSION=v1.32
CRIO_VERSION=v1.32

cat <<EOF | tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/$KUBERNETES_VERSION/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/$KUBERNETES_VERSION/rpm/repodata/repomd.xml.key
EOF

cat <<EOF | tee /etc/yum.repos.d/cri-o.repo
[cri-o]
name=CRI-O
baseurl=https://download.opensuse.org/repositories/isv:/cri-o:/stable:/$CRIO_VERSION/rpm/
enabled=1
gpgcheck=1
gpgkey=https://download.opensuse.org/repositories/isv:/cri-o:/stable:/$CRIO_VERSION/rpm/repodata/repomd.xml.key
EOF


dnf install -y container-selinux
dnf install -y cri-o kubelet kubeadm kubectl

systemctl enable --now crio.service
systemctl enable --now kubelet


swapoff -a 
sed -i '/swap/s/^/#/' /etc/fstab

modprobe br_netfilter
sysctl -w net.ipv4.ip_forward=1

#custom entry as per need:

ip="192.168.1.28"

 

kubeadm init --apiserver-advertise-address=$ip  --ignore-preflight-errors=all

