variable "cluster_name" {
  type    = string
  default = "tf-demo"
}

variable "kubernetes_version" {
  type    = string
  default = "1.34.9"
}

variable "control_plane_flavor" {
  type    = string
  default = "eo2a.large"
}

variable "control_plane_size" {
  type    = number
  default = 1
}

variable "allowed_cidrs" {
  type    = list(string)
  default = null
}

variable "static_pool_flavor" {
  type    = string
  default = "eo2a.large"
}

variable "static_pool_size" {
  type    = number
  default = 2
}

variable "autoscale_pool_flavor" {
  type    = string
  default = "eo2a.large"
}

variable "autoscale_pool_size_min" {
  type    = number
  default = 1
}

variable "autoscale_pool_size_max" {
  type    = number
  default = 3
}

variable "volume_size_gib" {
  description = "Root volume size in GiB for nodes in both pools. Null (the default) creates no additional volume, nodes use the flavor's local disk."
  type        = number
  default     = null
}

variable "volume_type" {
  description = "Root volume type for nodes in both pools. Requires volume_size_gib. Null (the default) uses the default volume type."
  type        = string
  default     = null
}
