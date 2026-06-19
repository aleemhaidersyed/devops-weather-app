variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "The AWS datacenter region where our infrastructure will be built"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "The range of IP addresses allocated to our private virtual network"
}

variable "cluster_name" {
  type        = string
  default     = "weather-eks-cluster"
  description = "The name of our AWS EKS Kubernetes cluster"
}