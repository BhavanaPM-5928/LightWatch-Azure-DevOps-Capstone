# LightWatch Azure DevOps Capstone
Streetlight fault reporting app hosted on an Azure Linux VM.

## Architecture
User -> SSH tunnel -> Azure VM (Nginx, Prometheus, Grafana)
GitHub -> Actions (test, package) -> manual deploy -> VM

## Infrastructure
Terraform: network, security group, public IP, Linux VM.

## CI and deployment
Unit tests, syntax check, smoke test, ZIP and SHA-256 checksum.
Deployment is manual (scp). OIDC and Blob Storage deployment are not implemented.

## Releases
V1 1.0.0. V2 2.0.0 (commit 05b5912): priority and repair deadline.

## Rollback
Repoint /opt/lightwatch/current to the previous release folder.

## Monitoring
Blackbox and Node Exporter, Grafana dashboard, "Website down" alert.
SLO: 99% successful probes.

## Incident (planned Nginx stop)
Failed: not yet recorded
Fix: started Nginx. Prevention: alerting and service checks.

## Cost and teardown
Run terraform destroy after the demo and approval.

## SLI, SLO and error budget
SLI: successful probes / total probes. SLO: 99% over 24 hours.
Error budget: 1% (about 57 of 5,760 probes at 15s intervals).

## Security
SSH allowed only from one approved IP. App and Grafana are accessed through an SSH tunnel.
No keys or Terraform state in Git.

## Not implemented
OIDC, Blob Storage and automatic deployment.
