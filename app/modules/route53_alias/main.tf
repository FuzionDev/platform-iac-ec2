resource "aws_route53_record" "this" {
  count = var.route53.enabled ? 1 : 0

  zone_id = var.route53.hosted_zone_id
  name    = var.route53.record_name
  type    = "A"

  alias {
    name                   = var.alias_name
    zone_id                = var.alias_zone_id
    evaluate_target_health = var.route53.evaluate_target_health
  }
}
