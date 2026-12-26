# Amazon EKS with Terraform · Networking, Spot workers and NGINX

This lab provisions an EKS cluster, a managed Spot node group and a two-replica NGINX deployment. Follow a request through the stack, then inspect what happens if Spot capacity disappears.

```mermaid
flowchart LR
  U[HTTP client] --> LB[LoadBalancer Service on port 80]
  LB --> P[NGINX pods in hello-app]
  P --- W[Spot workers in private subnets]
  W --> NAT[NAT gateways] --> IGW[Internet gateway]
  CP[EKS control plane] --- W
```

| Read | Design choice |
| --- | --- |
| [Network](vpc.tf) | Two public and two private subnets with separate NAT gateways for outbound access. NAT gateways add cost even when the application is idle. |
| [Cluster](eks.tf) | Separate IAM roles, managed workers and VPC CNI, CoreDNS and kube-proxy add-ons. A single Spot instance type limits capacity options. |
| [Providers](provider.tf) | Kubernetes authentication depends on the cluster endpoint and token. Keep the cluster reachable until workload cleanup finishes. |
| [Workload](k8s-deployment.tf) | A ConfigMap supplies HTML to NGINX. A LoadBalancer Service routes traffic to the pods. |
| [Outputs](outputs.tf) | Cluster, subnet and node group identifiers for verification. |

## Review without deploying

Install Terraform and run from the repository root. Initialization downloads providers. These commands do not provision AWS resources.

```bash
terraform fmt -check -diff
terraform init -backend=false
terraform validate
```

## Before planning a sandbox deployment

- Review [inputs](variables.tf) and [example values](terraform.tfvars). The sample specifies Kubernetes 1.30 and t2.medium. Choose an available EKS version and compatible Spot capacity for the target region. The HTML page contains static example text. Use the EKS API to check actual versions.
- Review public API access and node SSH settings. Restrict access to trusted networks and remove unnecessary remote access. The key pair input expects an EC2 key pair name.
- The desired node count is two with bounds of one to three. Bounds alone do not install a cluster autoscaler. For an interruption-sensitive workload, evaluate diversified capacity and an on-demand baseline.
- Use an isolated AWS account, protected state and a reviewed plan. Budget for the control plane, EC2, NAT gateways, load balancer and storage. Do not commit credentials, plans or state.

## Check a running lab

After verifying the intended AWS identity and Kubernetes context, inspect the rollout and routing.

```bash
kubectl config current-context
kubectl get nodes -o wide
kubectl -n hello-app rollout status deployment/hello-app --timeout=90s
kubectl -n hello-app get pods -o wide
kubectl -n hello-app get svc hello-app-service
kubectl -n hello-app get endpointslices -l kubernetes.io/service-name=hello-app-service
```

If pods remain Pending, inspect scheduling events and node group capacity. If pods are Ready but HTTP requests fail, check Service endpoints before investigating load balancer health and network rules.

## Cleanup

Review `terraform plan -destroy` against the correct workspace. When retiring the sandbox, remove the workload and load balancer before the cluster and VPC. Confirm that load balancers, NAT gateways and chargeable addresses are gone.

[Professional EKS migration case study](https://portfoliosubratasikdar.vercel.app/recruiter/?project=eks-migration) · [GitOps demo](https://github.com/subrata055/Production-Grade_GitOps-Driven_Microservices)
