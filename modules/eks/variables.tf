# M1 skeleton — the real module lands in M4 (see README roadmap).
# Inputs are frozen here so envs/ and CI wiring exist from day one.

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
  validation {
    condition     = length(trimspace(var.cluster_name)) > 0
    error_message = "cluster_name must not be empty."
  }
}

variable "kubernetes_version" {
  description = "Desired Kubernetes control plane version."
  type        = string
  default     = "1.31"
}

variable "subnet_ids" {
  description = "Subnets for the EKS data plane (private subnets recommended)."
  type        = list(string)
  default     = []
}

variable "node_group_instance_types" {
  description = "EC2 instance types for the managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_group_min_size" {
  type    = number
  default = 2
}

variable "node_group_max_size" {
  type    = number
  default = 4
}

variable "node_group_desired_size" {
  type    = number
  default = 2
}