# Amazon EKS with Terraform

Two independent example roots provision EKS 1.35. Neither connects to a live account in CI. Start with [dev](environments/dev/main.tf) for two Spot workers or compare [production](environments/production/main.tf) for three on-demand workers. Production is an example capacity profile, not an audited production deployment.

```mermaid
flowchart LR
  Internet --> LB[Optional load balancer] --> Pods[NGINX replicas]
  Pods --- Nodes[Managed nodes in two private subnets]
  Nodes --> NAT[Per-AZ NAT] --> Internet
  Nodes --> EKS[Private EKS endpoint] --> KMS[Secrets encryption]
```

[Network](modules/vpc/main.tf) creates a VPC and four subnets. [IAM](modules/iam/main.tf) separates cluster and worker roles. [EKS](modules/eks/main.tf) enables control plane logs, KMS rotation and private API access. [Workers](modules/node-groups/main.tf) use AL2023 and three similar instance families. No node SSH key is configured. Node count bounds alone do not install an autoscaler.

## Validate without AWS

Use Terraform 1.12.2 and Trivy. Provider downloads require internet. The test provider is mocked.

```bash
terraform fmt -check -recursive
for root in environments/dev environments/production workload; do
  terraform -chdir="$root" init -backend=false -lockfile=readonly
  terraform -chdir="$root" validate
  if [ -d "$root/tests" ]; then terraform -chdir="$root" test; fi
done
trivy config --severity HIGH,CRITICAL --exit-code 1 .
```

## Sandbox runbook

1. These are new roots with new state addresses. Never apply them against an existing lab without first planning a state migration and reviewing replacements. Use separate accounts or isolated networks for each example. The sample CIDRs overlap.
2. For shared state copy the selected root's backend.tf.example to backend.tf, set a private versioned S3 bucket and its region, and grant scoped state and lockfile access. Keep the per-environment keys distinct. Run terraform init with backend enabled. Never commit state or credentials.
3. Verify your account, EKS version availability, quotas and IAM permissions including KMS grants. Review terraform plan in the selected root. The cluster, EC2, NAT, EBS, CloudWatch, KMS, addresses and any load balancer can incur charges.
4. For the [optional workload](workload/main.tf), configure kubeconfig from a host with private connectivity and cluster permissions. Check the context and a compatible load balancer controller before planning in workload with an explicit context variable. The NGINX page contains illustrative text.
5. Check rollout and service endpoints in hello-app. For Pending pods check node capacity and scheduling events. For missing endpoints compare selectors, readiness and target ports.
6. Review destroy plans. Retire the workload first, verify load balancer removal, then retire the infrastructure. Check residual logs, addresses, volumes and scheduled KMS deletion.

[Version lifecycle](https://docs.aws.amazon.com/eks/latest/userguide/kubernetes-versions.html) · [S3 locking](https://developer.hashicorp.com/terraform/language/backend/s3) · [Professional migration](https://portfoliosubratasikdar.vercel.app/recruiter/?project=eks-migration)
