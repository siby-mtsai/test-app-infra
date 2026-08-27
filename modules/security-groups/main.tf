# -----------------------------------------------------------------------------
# ALB security group - allows inbound HTTP/HTTPS from the internet
# -----------------------------------------------------------------------------
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for the public Application Load Balancer"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-alb-sg"
  })
}

# -----------------------------------------------------------------------------
# Client service security group - allows traffic only from the ALB
# -----------------------------------------------------------------------------
resource "aws_security_group" "client_service" {
  name        = "${var.project_name}-client-service-sg"
  description = "Security group for the client ECS Fargate service"
  vpc_id      = var.vpc_id

  ingress {
    description     = "From ALB"
    from_port       = var.client_container_port
    to_port         = var.client_container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-client-service-sg"
  })
}

# -----------------------------------------------------------------------------
# Server service security group - allows traffic only from the client service
# (internal, private-subnet service)
# -----------------------------------------------------------------------------
resource "aws_security_group" "server_service" {
  name        = "${var.project_name}-server-service-sg"
  description = "Security group for the server ECS Fargate service"
  vpc_id      = var.vpc_id

  ingress {
    description     = "From client service"
    from_port       = var.server_container_port
    to_port         = var.server_container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.client_service.id]
  }

  ingress {
    description     = "From ALB (public API routes)"
    from_port       = var.server_container_port
    to_port         = var.server_container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-server-service-sg"
  })
}
