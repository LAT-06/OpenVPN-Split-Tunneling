variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
}

variable "my_ip" {
  description = "Allowed IP for SSH"
  type        = string
}
