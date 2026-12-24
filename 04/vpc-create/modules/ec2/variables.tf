
variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "mySG_tag" {
  type = map(string)
  default = {
    Name = "mySG"
  }
}

variable "myEC2_tag" {
  default = {Name = "myEC2"}
}