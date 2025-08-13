provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source              = "./modules/vpc"
  project_name        = var.project_name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  aws_region          = var.aws_region
}

module "alb" {
  source       = "./modules/alb"
  project_name = var.project_name
  vpc_id       = module.vpc.vpc_id
  subnets      = module.vpc.public_subnet_ids
  app_port     = var.app_port
}

module "ecs_cluster" {
  source       = "./modules/ecs-cluster"
  project_name = var.project_name
  vpc_id       = module.vpc.vpc_id
}

module "ecr" {
  source       = "./modules/ecr"
  project_name = var.project_name
}

module "ec2_loki" {
  source        = "./modules/ec2-loki"
  project_name  = var.project_name
  subnet_id     = module.vpc.public_subnet_ids[0]
  vpc_id        = module.vpc.vpc_id
  admin_cidr    = var.admin_cidr
  ssh_public_key = var.ssh_public_key
  ecs_tasks_sg  = module.ecs_cluster.ecs_tasks_sg_id
}

module "ecs_service" {
  source            = "./modules/ecs-service"
  project_name      = var.project_name
  cluster_id        = module.ecs_cluster.cluster_id
  alb_tg_arn        = module.alb.target_group_arn
  subnets           = module.vpc.public_subnet_ids
  ecs_tasks_sg      = module.ecs_cluster.ecs_tasks_sg_id
  execution_role_arn = module.ecs_cluster.execution_role_arn
  task_role_arn     = module.ecs_cluster.task_role_arn
  ecr_repo_url      = module.ecr.repo_url
  loki_private_ip   = module.ec2_loki.private_ip
  app_port          = var.app_port
  desired_count     = var.desired_count
  aws_region        = var.aws_region
}
