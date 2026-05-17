output "key_pair_name" {
  description = "AWS key pair name."
  value       = aws_key_pair.this.key_name
}

output "key_pair_arn" {
  description = "ARN of the AWS key pair."
  value       = aws_key_pair.this.arn
}

output "private_key_path" {
  description = "Filesystem path of the generated private key."
  value       = local_file.private_key.filename
}
