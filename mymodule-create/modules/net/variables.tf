variable "rianVPC_tag" {
  default = {Name = "rianVPC_tag"}
}

variable "rianIGW_tag" {
  default = {Name = "rianIGW_tag"}
}

variable "PubSN_cidr" {
  default = "10.0.1.0/24"
}

variable "PubSN_tag" {
  default = {Name = "PubSN_tag"}
}
variable "rianPubRT_tag" {
  default = {Name = "rianPubRT_tag"}
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}