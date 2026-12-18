instances = {
    Htest_web1 = {
      ami                = "ami-0a15226b1f7f23580"
      instance_type      = "t2.micro"
      availability_zone  = "us-west-2a"
    }
    Htest_web2 = {
      ami                = "ami-0a15226b1f7f23580"
      instance_type      = "t2.micro"
      availability_zone  = "us-west-2b"
    }
}

# vpc_cidr            = "10.0.0.0/16"
# public_subnet_cidr  = "10.0.1.0/24"
# private_subnet_cidr = "10.0.2.0/24"