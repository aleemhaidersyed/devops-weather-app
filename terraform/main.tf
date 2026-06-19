# 1. Look up the active Availability Zones in our region dynamically
data "aws_availability_zones" "available" {
  state = "available"
}

# 2. Deploy a Secure, Multi-AZ VPC using the official AWS Module
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "weather-vpc"
  cidr = var.vpc_cidr

  # Split our network across the first 3 active datacenters (AZs)
  azs             = slice(data.aws_availability_zones.available.names, 0, 3)
  
  # Allocate private and public IP subnets
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  # Enable NAT Gateway so private servers can download updates, 
  # but external hackers cannot connect directly to them.
  enable_nat_gateway   = true
  single_nat_gateway   = true # Keeps costs low for training (only 1 NAT gateway instead of 3)
  enable_dns_hostnames = true

  # Tag subnets so AWS Kubernetes knows where to build load balancers
  public_subnet_tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    "kubernetes.io/role/elb"                      = "1"
  }

  private_subnet_tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    "kubernetes.io/role/internal-elb"             = "1"
  }
}

# 3. Deploy the AWS EKS Kubernetes Cluster
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 19.0"

  cluster_name    = var.cluster_name
  cluster_version = "1.28"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # Enable IAM Roles for Service Accounts (IRSA) for pod-level AWS security
  enable_irsa = true

  # Build EKS Worker Nodes (The servers that run our Docker containers)
  eks_managed_node_groups = {
    weather_nodes = {
      min_size     = 1
      max_size     = 3
      desired_size = 2 # Deploys 2 servers

      instance_types = ["t3.medium"] # Standard size for EKS system pods
      capacity_type  = "ON_DEMAND"
    }
  }
}