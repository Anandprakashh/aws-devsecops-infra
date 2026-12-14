vpc_cidr = "10.0.0.0/16"

public_subnet_cidrs = {
  "eu-west-2a" = "10.0.0.0/20"
  "eu-west-2b" = "10.0.16.0/20"
}

private_subnet_cidrs = {
  "eu-west-2a" = "10.0.128.0/20"
  "eu-west-2b" = "10.0.144.0/20"
}

enable_nat_gateway = false # keep dev £0; flip on per experiment
