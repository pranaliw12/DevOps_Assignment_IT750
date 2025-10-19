#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "Running Terraform to provision infra..."
cd terraform
terraform init -input=false
terraform apply -auto-approve -input=false

echo "Capturing outputs..."
CONTROLLER_IP=$(terraform output -raw controller_public_ip)
MANAGER_IP=$(terraform output -raw manager_public_ip)
WORKER_A_IP=$(terraform output -raw worker_a_public_ip)
WORKER_B_IP=$(terraform output -raw worker_b_public_ip)
PEM_PATH=$(terraform output -raw private_key_path)

echo "Controller: ${CONTROLLER_IP}"
echo "Manager: ${MANAGER_IP}"
echo "WorkerA: ${WORKER_A_IP}"
echo "WorkerB: ${WORKER_B_IP}"
echo "PEM saved at: ${PEM_PATH}"

cd ../ansible
cat inventory.template   | sed "s|{{MANAGER_IP}}|${MANAGER_IP}|g"   | sed "s|{{WORKER_A_IP}}|${WORKER_A_IP}|g"   | sed "s|{{WORKER_B_IP}}|${WORKER_B_IP}|g"   > inventory

echo "Inventory created: ansible/inventory"

echo "Waiting 60s for instances to come up..."
sleep 60

echo "Installing Docker on all nodes..."
ansible-playbook -i inventory playbook-install-docker.yml -u ubuntu --private-key="${PEM_PATH}"

echo "Initializing Docker Swarm and joining workers..."
ansible-playbook -i inventory playbook-init-swarm.yml -u ubuntu --private-key="${PEM_PATH}"

echo "Deploying stack (Docker Swarm)..."
ansible-playbook -i inventory playbook-deploy-stack.yml -u ubuntu --private-key="${PEM_PATH}"

echo "Bootstrap complete."
echo "Open http://${MANAGER_IP} in browser to view the app (routing via manager public IP port 80)."
