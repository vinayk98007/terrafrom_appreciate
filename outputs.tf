output "vpc_id" {
  value = module.vpc.vpc_id
}

output "alb_dns" {
  value = module.alb.alb_dns_name
}

output "ecs_cluster_id" {
  value = module.ecs_cluster.cluster_id
}

output "loki_ec2_public_ip" {
  value = module.ec2_loki.public_ip
}
