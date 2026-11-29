variable "ssh_public_key" { type = string }
variable "admin_cidr" {
  type = string
  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && can(cidrnetmask(var.admin_cidr)) && can(regex("/32$", var.admin_cidr))
    error_message = "Public SSH requires a single administrator IPv4 /32."
  }
}

variable "deletion_protection" {
  description = "Keep protection enabled outside an approved retirement."
  type        = bool
  default     = true
}

variable "retire" {
  description = "Release only the backed-up rdev AX instance."
  type        = bool
  default     = false
}
