variable "project" {
  description = "Project name used for Name prefixes and tagging."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project))
    error_message = "project must be lowercase alphanumeric with hyphens, e.g. aws-devsecops."
  }
}

variable "environment" {
  description = "Deployment environment (dev, prod, ...)."
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid IPv4 CIDR, e.g. 10.0.0.0/16."
  }
}

variable "public_subnet_cidrs" {
  description = "Map of availability zone -> CIDR for public subnets. Empty map disables the public tier."
  type        = map(string)
  default     = {}
  validation {
    condition     = alltrue([for cidr in values(var.public_subnet_cidrs) : can(cidrhost(cidr, 0))])
    error_message = "All public_subnet_cidrs values must be valid IPv4 CIDRs."
  }
}

variable "private_subnet_cidrs" {
  description = "Map of availability zone -> CIDR for private subnets. Empty map disables the private tier."
  type        = map(string)
  default     = {}
  validation {
    condition     = alltrue([for cidr in values(var.private_subnet_cidrs) : can(cidrhost(cidr, 0))])
    error_message = "All private_subnet_cidrs values must be valid IPv4 CIDRs."
  }
}

variable "public_subnet_map_public_ip_on_launch" {
  description = "Auto-assign public IPs in public subnets. Keep false unless you need it."
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Create a single NAT gateway in the first public subnet (by AZ name)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags merged onto all resources."
  type        = map(string)
  default     = {}
}