resource "aws_security_group" "this" {
  #checkov:skip=CKV_AWS_260:A public web load balancer must accept HTTP on port 80 (redirected to HTTPS once a certificate is set).
  #checkov:skip=CKV_AWS_382:Outbound to any address is needed for image pulls, package installs and AWS APIs.
  name        = "${var.name_prefix}-alb-sg"
  description = "Allow public traffic to the application load balancer"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-alb-sg"
  })
}
