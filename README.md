# LightWatch Azure DevOps Capstone
Streetlight fault reporting app on an Azure Linux VM.

## Architecture
GitHub Actions: test -> package -> OIDC -> Blob Storage -> VM
User -> SSH tunnel -> VM (Nginx, Prometheus, Grafana)

## Infrastructure
Terraform: network, security group, public IP, Linux VM.
Storage account and federated credential: Azure CLI.

## Releases
V1 1.0.0: report and resolve faults.
V2 2.0.0: priority and repair deadline. Old records still work.
Earlier releases were manual; merges to main now deploy automatically.

## Rollback
A failed health check restores the previous release.

## Monitoring
Grafana dashboard and "Website down" alert.
SLI: successful probes / total probes. SLO: 99% over 24 hours.
Error budget: 1%.

## Security
SSH from one approved IP, no keys in Git.
Limitation: GitHub and the VM share one managed identity.

## Teardown
terraform destroy, then delete the storage account and federated credential.
