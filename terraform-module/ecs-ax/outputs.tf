output "instance_id" { value = try(alicloud_instance.node[0].id, null) }
output "public_ip" { value = try(alicloud_instance.node[0].public_ip, null) }
output "private_ip" { value = try(alicloud_instance.node[0].private_ip, null) }
