variable "region" {
  default = "us-east-1"
}

variable "ami" { 
  # NOTE: FOR US-EAST-1 REGION ONLY
  default = "ami-0156001f0548e90b1"
  description = "Amazon Linux 2 AMI ID"
}
