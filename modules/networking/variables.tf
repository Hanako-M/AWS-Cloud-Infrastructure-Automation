variable "vpc_cidr" {
    type=string
}

variable "public_subnet_cidrs"{
    type= map(string)
}

variable "private_app_subnet_cidrs" {
  type = map(string)
}

variable "private_db_subnet_cidrs" {
  type = list(string)
}

# variable "instance_ids" {
#   type        = list(string)
#   description = "List of EC2 instance IDs to attach"
# }


variable "template-tag"{
  type=map(string)
  description="for the locals template-tag"
}

