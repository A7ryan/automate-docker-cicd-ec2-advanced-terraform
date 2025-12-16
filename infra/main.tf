provider "aws" {
  region = var.region
}

resource "aws_security_group" "docker_sg" {
  name = "docker-sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "docker_ec2" {
  ami             = var.ami
  instance_type   = "t2.micro" # its free tier no charges to occur
  security_groups = [aws_security_group.docker_sg.name]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y

              # Install Docker
              amazon-linux-extras install docker -y
              systemctl start docker
              systemctl enable docker
              usermod -aG docker ec2-user

              # Install Docker Compose v2
              curl -L https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64 \
                -o /usr/local/bin/docker-compose
              chmod +x /usr/local/bin/docker-compose

              # Create app directory
              mkdir -p /home/ec2-user/docker-app
              cd /home/ec2-user/docker-app

              # Create docker-compose.yaml
              cat << 'EOC' > docker-compose.yaml
              ${file("${path.module}/docker-compose.yaml")}
              EOC

              # Fix permissions
              chown -R ec2-user:ec2-user /home/ec2-user/docker-app

              # Run compose
              docker-compose up -d
              EOF

  tags = {
    Name = "terraform-docker-compose"
  }
}
