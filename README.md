# EKS Terraform Configuration

This Terraform configuration creates an Amazon EKS cluster with the following specifications:

## Infrastructure Components

- **EKS Cluster**: `test_eks_cluster` running Kubernetes version 1.30
- **VPC**: Custom VPC named `test_vpc` with public and private subnets
- **Node Group**: `node_group_1` with 2 t2.medium spot instances
- **Add-ons**: VPC-CNI, kube-proxy, and CoreDNS
- **Application**: Simple "Hello, Welcome to EKS" web page

## Prerequisites

1. **AWS CLI** configured with appropriate credentials
2. **Terraform** installed (version >= 1.0)
3. **kubectl** installed for cluster management
4. **EC2 Key Pair** named `eks-terraform` (or update the variable)

## File Structure

```
├── main.tf              # Main configuration and common tags
├── provider.tf          # Provider configurations
├── variables.tf         # Variable definitions
├── vpc.tf              # VPC, subnets, and networking
├── eks.tf              # EKS cluster and node group
├── k8s-deployment.tf   # Kubernetes resources
├── outputs.tf          # Output values
├── terraform.tfvars    # Variable values
└── README.md           # This file
```

## Deployment Steps

### 1. Initialize Terraform
```bash
terraform init
```

### 2. Review the Plan
```bash
terraform plan
```

### 3. Apply the Configuration
```bash
terraform apply
```

### 4. Configure kubectl
After successful deployment, configure kubectl to connect to your cluster:
```bash
aws eks update-kubeconfig --region us-east-1 --name test_eks_cluster
```

### 5. Verify the Deployment
Check if nodes are ready:
```bash
kubectl get nodes
```

Check the application:
```bash
kubectl get pods -n hello-app
kubectl get svc -n hello-app
```

## Accessing the Application

The application is deployed as a LoadBalancer service. After deployment, you can find the URL in the Terraform output:

```bash
terraform output application_url
```

Visit the URL to see the "Hello, Welcome to EKS" page.

## Key Features

- **Spot Instances**: Cost-effective t2.medium spot instances
- **High Availability**: Resources distributed across multiple AZs
- **Security**: Proper security groups and IAM roles
- **Monitoring**: EKS add-ons for networking and DNS
- **Scalability**: Auto-scaling node group configuration

## Customization

You can customize the deployment by modifying `terraform.tfvars`:

```hcl
aws_region         = "us-east-1"
cluster_name       = "test_eks_cluster"
vpc_name          = "test_vpc"
kubernetes_version = "1.30"
node_group_name   = "node_group_1"
key_pair_name     = "eks-terraform"
instance_type     = "t2.medium"
desired_capacity  = 2
max_capacity      = 3
min_capacity      = 1
```

## Important Notes

1. **Key Pair**: Ensure the EC2 key pair `eks-terraform.pem` exists in your AWS account
2. **Spot Instances**: Using spot instances for cost optimization
3. **Load Balancer**: The service creates an AWS ELB, which incurs additional costs
4. **Clean Up**: Don't forget to run `terraform destroy` when done to avoid charges

## Troubleshooting

### Common Issues

1. **Key Pair Not Found**: Ensure the key pair exists in the specified region
2. **Insufficient Permissions**: Verify AWS credentials have necessary permissions
3. **Resource Limits**: Check AWS service limits for your account
4. **Network Issues**: Ensure VPC and subnet configurations are correct

### Useful Commands

```bash
# Check cluster status
aws eks describe-cluster --name test_eks_cluster

# View cluster nodes
kubectl get nodes -o wide

# Check pod logs
kubectl logs -n hello-app deployment/hello-app

# Scale the deployment
kubectl scale deployment hello-app --replicas=3 -n hello-app
```

## Clean Up

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete all resources including the EKS cluster and VPC. Make sure to backup any important data before destroying.

## Cost Considerations

- EKS cluster: ~$0.10 per hour
- EC2 spot instances: Varies