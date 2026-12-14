output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Map of availability zone -> public subnet ID."
  value       = { for az, s in aws_subnet.public : az => s.id }
}

output "private_subnet_ids" {
  description = "Map of availability zone -> private subnet ID."
  value       = { for az, s in aws_subnet.private : az => s.id }
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway, if enabled."
  value       = var.enable_nat_gateway ? aws_nat_gateway.this[0].id : null
}