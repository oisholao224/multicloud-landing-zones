# multicloud-landing-zones

[![ci](https://github.com/oisholao224/multicloud-landing-zones/actions/workflows/ci.yml/badge.svg)](https://github.com/oisholao224/multicloud-landing-zones/actions/workflows/ci.yml)
![AWS](https://img.shields.io/badge/AWS-FF9900) ![Azure](https://img.shields.io/badge/Azure-0078D4) ![GCP](https://img.shields.io/badge/GCP-4285F4) ![OCI](https://img.shields.io/badge/OCI-F80000)

This is **one landing-zone pattern implemented natively on AWS, Azure and OCI**, with GCP in its [own repo](https://github.com/oisholao224/gcp-terragrunt-landing-zone). The same security outcomes are expressed in each provider's own primitives, and every environment is configured by a single `values.yaml`.

> These are clean-room reference implementations of landing zones and guardrails I've built for regulated and multi-tenant environments across several employers. All IDs, accounts and CIDRs are fictional.

## The same controls, four clouds

| Control | AWS | Azure | GCP | OCI |
|---|---|---|---|---|
| Isolation boundary | Account | Subscription + resource groups | Project | Compartment hierarchy |
| Network | 3-tier VPC across 3 AZs, isolated data tier | Hub-and-spoke VNets, hub-only peering | Custom VPC, private GKE ranges | VCN with public/private subnets |
| Private egress | NAT GW per AZ + S3 gateway endpoint | Hub firewall subnet | Cloud NAT + Private Google Access | NAT GW + Service Gateway |
| Default deny | Locked default SG | NSG `deny-internet-inbound` | Private nodes, authorized networks | Security lists, no public IP on private VNICs |
| Audit logging | Multi-region CloudTrail, KMS, log validation | NSG diagnostics to Log Analytics | Cloud Audit Logs | Audit service |
| Threat detection | GuardDuty + Security Hub (CIS, FSBP) | Defender for Cloud plans | Security Command Center | Cloud Guard (Oracle recipes) |
| Posture / policy | AWS Config recorder | Azure Policy: allowed locations, required tags, MCSB | Binary Authorization, org policy | IAM policies per group |
| Encryption keys | KMS with rotation | Platform-managed or CMK | CMEK-ready | Vault + HSM key |
| Privileged access | IAM password policy | Policy + RBAC | **PAM just-in-time** | Least-privilege groups |
| Cost guardrail | Tags via `default_tags` | **Subscription budget** at 80/100/110% | Labels via `default_labels` | Freeform tags |

## Layout

```
aws/
  modules/vpc                 3-tier VPC, NAT per AZ, flow logs, S3 endpoint
  modules/security-baseline   CloudTrail+KMS, GuardDuty, Security Hub, Config, password policy, EBS/S3 defaults
  envs/prod/values.yaml       ← the only file that defines AWS prod
azure/
  modules/hub-spoke           hub VNet, spokes, peering, NSGs, Log Analytics
  modules/governance          Azure Policy, Defender for Cloud, consumption budget
  envs/prod/values.yaml
oci/
  modules/network             compartments, VCN, IGW/NAT/SGW, route tables, security lists
  modules/security            Cloud Guard, Vault + HSM key, IAM groups and policies
  envs/prod/values.yaml
scripts/
  init-backend.sh             builds -backend-config from values.yaml (S3 / azurerm / OCI S3-compat)
  validate-all.sh             fmt + validate every environment, no credentials needed
```

## Usage

```bash
scripts/init-backend.sh aws/envs/prod
terraform -chdir=aws/envs/prod plan
```

Adding an environment means copying `envs/prod` to `envs/dev` and editing `values.yaml` (for example, `single_nat_gateway: true` to save cost in AWS dev).

## Verification

- `scripts/validate-all.sh` passes for all three clouds, and CI adds tflint and Checkov.
- The AWS VPC module was planned offline against prod values: 37 resources, with nine /20 subnets carved deterministically from the /16 using `cidrsubnet`.

---
Author: **OpeYemi Ishola** · [Portfolio](https://oisholao224.github.io)
