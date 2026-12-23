variable "security_group_name" {
  description = "My SG name"
  type = string
  default = "allow_80"
}

variable "web_port" {
    description = "My Web Server Port"
    type = number 
    default = 80
  
}