variable "cluster_name" {
  description = "EKS cluster name - used in resource naming and subnet tags for ALB discovery"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "availability_zones" {
  description = "List of availability zones (3 for production HA, 2 for dev)"
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs - used for ALB and NAT Gateway"
  type        = list(string)
  default     = []
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs - used for EKS nodes"
  type        = list(string)
  default     = []
}

variable "data_subnet_cidrs" {
  description = "Data subnet CIDRs - used for RDS, ElastiCache"
  type        = list(string)
  default     = []
}

variable "single_nat_gateway" {
  description = "Use single NAT GW (cost saving for dev) vs one per AZ (HA for prod)"
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs to CloudWatch"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
