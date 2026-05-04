output "bastion_public_ip" {
  description = "SSH into this IP to access the cluster"
  value       = aws_instance.bastion.public_ip
}

output "control_plane_private_ip" {
  description = "Private IP of Kubernetes Control Plane"
  value       = aws_instance.k8s_control_plane.private_ip
}

output "worker_1_private_ip" {
  value = aws_instance.worker_1.private_ip
}

output "worker_2_private_ip" {
  value = aws_instance.worker_2.private_ip
}

output "load_balancer_dns" {
  description = "Public URL of your Load Balancer"
  value       = aws_lb.main.dns_name
}