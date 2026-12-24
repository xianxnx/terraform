variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type= string
}

variable "rianSG_tag" {
  default = {Name = "rianSG_tag"}
}