module "network" {
  source       = "./modules/network"
  vpc_cidr     = var.vpc_cidr
  project_name = var.project_name
  subnet_count = var.subnet_count
}

module "compute" {
  source               = "./modules/compute"
  vpc_id               = module.network.vpc_id
  subnet_ids           = module.network.public_subnet_ids
  project_name         = var.project_name
  ami_id               = var.ami_id
  instance_type        = var.instance_type
  app_port             = var.app_port
  asg_min_size         = var.asg_min_size
  asg_max_size         = var.asg_max_size
  asg_desired_capacity = var.asg_desired_capacity
  alarm_email          = var.alarm_email
}
