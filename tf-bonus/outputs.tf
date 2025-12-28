output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = "http://${module.compute.alb_dns_name}"
}
