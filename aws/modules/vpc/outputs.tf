output "vpc_id" {
  value = aws_vpc.this.id
}

output "subnet_ids" {
  description = "Tier => list of subnet IDs."
  value = {
    for t in local.tiers : t => [for k, s in aws_subnet.this : s.id if local.subnets[k].tier == t]
  }
}
