# Ingress Load Balancer Security Group (Accepts HTTPS 443 from internet)
resource "aws_security_group" "ingress_lb_sg" {
  name        = "ingress-lb-sg"
  description = "Allow HTTPS inbound from public internet"
  vpc_id      = aws_vpc.zero_trust_vpc.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["10.0.10.0/24"]
  }
}

# API Pod Security Group (Accepts 8080 ONLY from Load Balancer)
resource "aws_security_group" "api_compute_sg" {
  name        = "api-compute-sg"
  description = "Allow port 8080 strictly from ingress LB"
  vpc_id      = aws_vpc.zero_trust_vpc.id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.ingress_lb_sg.id]
  }
}

# Database Security Group (Accepts PostgreSQL 5432 ONLY from API Compute SG)
resource "aws_security_group" "isolated_db_sg" {
  name        = "isolated-db-sg"
  description = "Allow PostgreSQL 5432 strictly from API pods"
  vpc_id      = aws_vpc.zero_trust_vpc.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.api_compute_sg.id]
  }
}