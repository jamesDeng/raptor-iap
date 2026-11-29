resource "alicloud_slb_load_balancer" "proxy" {
  count              = var.retire ? 0 : 1
  load_balancer_name = "raptor-rdev-kong"
  address_type       = "internet"
  # Internet CLB is not subnet-bound; ACK CCM registers the owned VPC worker.
  master_zone_id       = "ap-southeast-1a"
  slave_zone_id        = "ap-southeast-1b"
  instance_charge_type = "PayByCLCU"
  internet_charge_type = "PayByTraffic"
  payment_type         = "PayAsYouGo"
  delete_protection    = var.deletion_protection ? "on" : "off"
  tags = {
    Project     = "raptor-iap"
    Environment = "rdev.ali"
    Owner       = "kong-ingress"
  }
  lifecycle {
    # PayByCLCU reports its bandwidth ceiling; CCM adds the reuse marker.
    ignore_changes = [bandwidth, tags["kubernetes.reused.by.user"]]
  }
}
# ACK CCM owns the listener and backend groups. Do not declare them here.
resource "alicloud_alidns_record" "public" {
  for_each    = !var.retire && var.publish_dns ? toset(["raptor.rdev", "api.rdev", "admin.rdev"]) : toset([])
  domain_name = "raptor-iap.top"
  rr          = each.key
  type        = "A"
  value       = alicloud_slb_load_balancer.proxy[0].address
  ttl         = 600
}

moved {
  from = alicloud_slb_load_balancer.proxy
  to   = alicloud_slb_load_balancer.proxy[0]
}
