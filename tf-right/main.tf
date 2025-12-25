module "network" {
  source       = "./modules/network"
  vpc_cidr     = var.vpc_cidr
  project_name = var.project_name
  subnet_count = var.subnet_count
}

module "compute" {
  source         = "./modules/compute"
  vpc_id         = module.network.vpc_id
  subnet_ids     = module.network.public_subnet_ids
  project_name   = var.project_name
  instance_count = var.instance_count
  ami_id         = var.ami_id
  instance_type  = var.instance_type
  app_port       = var.app_port
}
