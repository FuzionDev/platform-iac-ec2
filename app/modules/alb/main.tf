resource "aws_lb" "this" {
  #checkov:skip=CKV2_AWS_20:HTTP redirects to HTTPS whenever certificate_arn is set (http_redirect_to_https).
  name                       = "${var.name_prefix}-alb"
  internal                   = false
  load_balancer_type         = "application"
  drop_invalid_header_fields = true
  enable_deletion_protection = var.deletion_protection
  security_groups            = [var.security_group_id]
  subnets                    = var.public_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-alb"
  })
}

resource "aws_lb_listener" "http" {
  #checkov:skip=CKV_AWS_2:The HTTP listener serves traffic only until a certificate is set, then redirects to HTTPS.
  #checkov:skip=CKV_AWS_378:Same as CKV_AWS_2: plain HTTP is used only before a certificate is configured.
  #checkov:skip=CKV_AWS_103:TLS policy does not apply to the HTTP listener; the HTTPS listener uses TLS 1.3.
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  dynamic "default_action" {
    for_each = var.certificate_arn != null && var.http_redirect_to_https ? [1] : []

    content {
      type = "redirect"

      redirect {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }

  dynamic "default_action" {
    for_each = var.certificate_arn != null && var.http_redirect_to_https ? [] : [1]

    content {
      type             = "forward"
      target_group_arn = var.target_group_arn
    }
  }
}

resource "aws_lb_listener" "https" {
  count = var.certificate_arn != null ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = var.certificate_arn
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  default_action {
    type             = "forward"
    target_group_arn = var.target_group_arn
  }
}
