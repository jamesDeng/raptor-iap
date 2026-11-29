output "cluster_id" {
  value = try(alicloud_cs_managed_kubernetes.cluster[0].id, null)
}
output "database_id" {
  value = try(alicloud_db_instance.platform[0].id, null)
}
output "database_endpoint" {
  value = try(alicloud_db_instance.platform[0].connection_string, null)
}
output "vpc_id" {
  value = alicloud_vpc.env.id
}

output "rrsa_metadata" { value = try(alicloud_cs_managed_kubernetes.cluster[0].rrsa_metadata, null) }
