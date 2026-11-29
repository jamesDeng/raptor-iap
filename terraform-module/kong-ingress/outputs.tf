output "load_balancer_id" { value = try(alicloud_slb_load_balancer.proxy[0].id, null) }
output "public_address" { value = try(alicloud_slb_load_balancer.proxy[0].address, null) }
