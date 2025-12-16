output "application_url" {
  value = "http://${aws_instance.docker_ec2.public_ip}"
}
