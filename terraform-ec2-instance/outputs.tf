output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.demo.id
}

output "public_ip" {
  description = "Public IPv4 address (if assigned)."
  value       = aws_instance.demo.public_ip
}

output "availability_zone" {
  description = "Availability zone of the instance."
  value       = aws_instance.demo.availability_zone
}
