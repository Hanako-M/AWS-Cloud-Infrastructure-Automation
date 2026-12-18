variable "db_password" {
    description = "Database password passed from root"
    type        = string
    sensitive   = true
}

variable "s3_bucket" {
    description = "S3 bucket object passed from storage module"
    type        = any
}


variable "template-tag"{
  type=object
  description="for the locals template-tag"
}