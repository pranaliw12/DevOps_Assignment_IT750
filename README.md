# DevOps Assignment - IT750

This repository contains a complete solution for the DevOps assignment:
Design and Provision of a Multi-Server Django–PostgreSQL Application on AWS using Terraform and Ansible,
and Automation of Container Orchestration and CI/CD Deployment using Docker Swarm and GitHub Actions.

## Branch
Please create and use the branch: **IT750**

## Structure
- `terraform/` - Terraform HCL to create 4 EC2 instances (controller, manager, worker-a, worker-b), EIPs and key pair.
- `ansible/` - Inventory template and playbooks to install Docker, initialize Docker Swarm and deploy the stack.
- `docker/` - `docker-compose.yml` and `db-init/` SQL to create the `login` table.
- `django_app/` - Minimal Django app implementing login/register/home/logout against the `login` table.
- `scripts/bootstrap.sh` - Orchestrates terraform -> ansible -> deploy.
- `ci/github-actions-deploy.yml` - GitHub Actions workflow to copy repo to Controller and run bootstrap.
- `selenium/` - Selenium test script (update MANAGER_IP before running).

## Important notes (NO CREDENTIALS INCLUDED)
- **No AWS credentials are stored in this repo.** Fill your credentials locally or in your CI secrets.
- GitHub Actions requires these repository secrets:
  - `SSH_PRIVATE_KEY` - private key matching the Terraform-generated key (or the controller's SSH key)
  - `CONTROLLER_HOST` - controller public IP
  - `SSH_USER` - typically `ubuntu`

## Running later (high-level)
1. Ensure tools installed locally: `terraform`, `ansible`, `ssh`, `jq`.
2. Export AWS credentials in your shell:
   ```bash
   export AWS_ACCESS_KEY_ID=...
   export AWS_SECRET_ACCESS_KEY=...
   export AWS_DEFAULT_REGION=us-east-1
   ```
3. From repo root run:
   ```bash
   bash scripts/bootstrap.sh
   ```
4. After bootstrap, open `http://<MANAGER_IP>` and register a user (e.g., `IT750` / `2022PE0000`) and then login.

## Notes for submission
- When your instructor shares the GitHub repo, push this content to branch `IT750`.
- This submission intentionally **does not** include any credentials (Option B).

