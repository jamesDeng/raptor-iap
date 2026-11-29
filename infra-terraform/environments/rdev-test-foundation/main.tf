terraform {
  required_version = "= 1.13.3"
  required_providers { alicloud = { source = "aliyun/alicloud", version = "= 1.293.0" } }
  backend "oss" {}
}
provider "alicloud" { region = "ap-southeast-1" }
data "alicloud_account" "current" {}
resource "terraform_data" "account_guard" {
  lifecycle {
    precondition {
      condition     = data.alicloud_account.current.id == var.account_id
      error_message = "Wrong POC account."
    }
  }
}
locals { tags = { Project = "raptor-iap", env = "rdev.ali", Owner = "test-env" } }
resource "alicloud_vswitch" "proxy_b" {
  vpc_id       = var.vpc_id
  zone_id      = "ap-southeast-1b"
  cidr_block   = "10.70.4.0/24"
  vswitch_name = "raptor-rdev-pgcat-b"
  tags         = local.tags
  depends_on   = [terraform_data.account_guard]
}
resource "alicloud_oss_bucket" "config" {
  bucket        = var.config_bucket
  force_destroy = false
  server_side_encryption_rule { sse_algorithm = "AES256" }
  versioning { status = "Enabled" }
  # Never expire PgCat bootstrap credentials/configuration; evidence only.
  lifecycle_rule {
    id      = "traffic-evidence-expiry"
    prefix  = "traffic-evidence/"
    enabled = true
    expiration { days = 7 }
    noncurrent_version_expiration { days = 1 }
  }
  tags = local.tags
  lifecycle { prevent_destroy = true }
  depends_on = [terraform_data.account_guard]
}
resource "alicloud_oss_bucket_acl" "config" {
  bucket = alicloud_oss_bucket.config.bucket
  acl    = "private"
}
output "proxy_zone_b_vswitch" { value = alicloud_vswitch.proxy_b.id }
