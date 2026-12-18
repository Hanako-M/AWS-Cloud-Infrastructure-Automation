variable "db_password" {
	description = "RDS database password"
	type        = string
	sensitive   = true
}
variable "instances"{
	type=map(object({
		 ami                = string
      	 instance_type      = string
   		 availability_zone  = string
		 user_data=optional(string)
	}))
}