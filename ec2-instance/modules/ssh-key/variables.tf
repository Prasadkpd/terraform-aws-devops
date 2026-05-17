variable "key_name" {
  description = "Name of the AWS key pair."
  type        = string
}

variable "private_key_path" {
  description = "Absolute path where the PEM private key is written."
  type        = string
}

variable "rsa_bits" {
  description = "RSA key size in bits."
  type        = number
  default     = 4096

  validation {
    condition     = var.rsa_bits >= 2048
    error_message = "rsa_bits must be at least 2048."
  }
}

variable "tags" {
  description = "Tags applied to the AWS key pair."
  type        = map(string)
  default     = {}
}
