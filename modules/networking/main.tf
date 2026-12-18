#vpc
resource "aws_vpc" "Htest_vpc"{
    cidr_block=var.vpc_cidr
    tags=var.template-tag
}

#IG
resource "aws_internet_gateway" "Htest_gw" {
  vpc_id = aws_vpc.Htest_vpc.id
  tags=var.template-tag
}

#IG_attachments
#resource "aws_internet_gateway_attachment" "Htest_IGattach" {
 # internet_gateway_id = aws_internet_gateway.Htest_gw.id
  ##vpc_id              = aws_vpc.Htest_vpc.id
#}

#public subnet

resource "aws_subnet" "Htest_public_subnet" {
  for_each = var.public_subnet_cidrs

  vpc_id               = aws_vpc.Htest_vpc.id
  cidr_block           = each.value
  availability_zone    = each.key
  map_public_ip_on_launch = true #public subnet
  tags = var.template-tag
}

#private app subnet
#map of resources
resource "aws_subnet" "Htest_app_subnet" {
  for_each = var.private_app_subnet_cidrs

  vpc_id            = aws_vpc.Htest_vpc.id
  cidr_block        = each.value
  availability_zone = each.key
  tags=var.template-tag
}

#private DB subnet
resource "aws_subnet" "Htest_db_subnet1" {
  vpc_id     = aws_vpc.Htest_vpc.id
  cidr_block = var.private_db_subnet_cidrs[0]
  tags=var.template-tag
   availability_zone  = "us-west-2a"
}
#needs to be in two availabilty zones
#private DB subnet
resource "aws_subnet" "Htest_db_subnet2" {
  vpc_id     = aws_vpc.Htest_vpc.id
  cidr_block = var.private_db_subnet_cidrs[1]
  tags=var.template-tag
   availability_zone  = "us-west-2b"
}

resource "aws_db_subnet_group" "Htest_db_subnet_group" {
  name        = "htest_db_subnet_group"
  subnet_ids  = [
    aws_subnet.Htest_db_subnet1.id,
    aws_subnet.Htest_db_subnet2.id # IDs of your private subnets
    #database requires high availability must be in atleast two az but I have only one subnet for the db
  ]
  description = "My private DB subnet group for Htest_db"

  tags=var.template-tag
}

#to connect the aroute table with the subnet
resource "aws_route_table_association" "private_assoc_test" {
subnet_id = aws_subnet.Htest_db_subnet1.id
route_table_id = aws_route_table.Htest_private_routetable.id
}

#NAT gateway
resource "aws_eip" "Htest_EIP" {
  domain = "vpc"
 
}
#nat gateway needs an eip (public ip)
resource "aws_nat_gateway" "Htest_NATGT" {
  allocation_id = aws_eip.Htest_EIP.id #public ip is automatically associated here
  subnet_id     = values(aws_subnet.Htest_public_subnet)[0].id
  tags=var.template-tag
  depends_on =[
    aws_internet_gateway.Htest_gw,
    aws_eip.Htest_EIP
  ]
    
  
}

resource "aws_route_table_association" "Htest_private_association" {
  # This will loop through all your private subnets and link them to the map
  for_each       = aws_subnet.Htest_app_subnet
  subnet_id      = each.value.id
  route_table_id = aws_route_table.Htest_private_routetable.id
}
# subnet id ,fixed it measn the subnet the NAT is in not what it connects to

#route tables

resource "aws_route_table" "Htest_public_routetable" {
  vpc_id = aws_vpc.Htest_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.Htest_gw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  for_each = aws_subnet.Htest_public_subnet

  subnet_id      = each.value.id
  route_table_id = aws_route_table.Htest_public_routetable.id
}

resource "aws_route_table" "Htest_private_routetable" {
  vpc_id = aws_vpc.Htest_vpc.id
  tags=var.template-tag
}
resource "aws_route" "Htest_private_route" {
  route_table_id         = aws_route_table.Htest_private_routetable.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.Htest_NATGT.id
  #access internet byy nat gateway
}

resource "aws_security_group" "htest_albSG" {
  name        = "albSG"
  description = "Allow http/s inbound traffic and traffic to EC2 group"
  vpc_id      = aws_vpc.Htest_vpc.id

  ingress{
    description="HTTP"
    from_port=80
    to_port=80
    protocol ="tcp"
    cidr_blocks=["0.0.0.0/0"]
  }

###############
  egress{
    from_port=0
    to_port=0
    protocol="-1"
    cidr_blocks=["0.0.0.0/0"]
  }
}


resource "aws_security_group" "htest_ec2SG" {
  name        = "ec2SG"
  description = "Allow trafic only from the alb"
  vpc_id      = aws_vpc.Htest_vpc.id
  tags=var.template-tag
    # Allow HTTP traffic from the ALB
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups = [aws_security_group.htest_albSG.id]
  }

  # Allow SSH from your IP (for debugging if needed)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["147.161.137.3/32"] # <<-- IMPORTANT: Replace with your public IP!
    description = "Allow SSH from my IP"
  }


  egress{
    from_port=0
    to_port=0
    protocol="-1"
    cidr_blocks=["0.0.0.0/0"]
  }
}



resource "aws_security_group" "htest_rdsSG" {
  name        = "rdsSG"
  description = "Allow PostgreSQL only from the EC2"
  vpc_id      = aws_vpc.Htest_vpc.id
  tags=var.template-tag
  ingress{
    description="PostgreSQL only from the EC2"
    from_port=5432
    to_port=5432
    protocol ="tcp"
    security_groups=[aws_security_group.htest_ec2SG.id]
    }

  egress{
    from_port=0
    to_port=0
    protocol="-1"
    cidr_blocks=["0.0.0.0/0"]
  }
}

resource "aws_lb_target_group" "test-haggar"{
 
  health_check {
    enabled             = true
    interval            = 10
    path                = "/index.php" 
    protocol            = "HTTP"
    timeout             = 5
    healthy_threshold   = 5
    unhealthy_threshold = 2 # Common to set this as well
    port                = "traffic-port" # Use "traffic-port" to check the same port the TG forwards to (5000)
  }

  name="test-haggar"
  vpc_id=aws_vpc.Htest_vpc.id
  target_type="instance"
  protocol="HTTP"
  port=80
  tags=var.template-tag
  
}
resource "aws_lb" "Htest_alb" {
  name               = "Htest-alb"
  internal           = false
  load_balancer_type = "application"
  subnets            = [for subnet in values(aws_subnet.Htest_public_subnet) : subnet.id]
  security_groups    = [aws_security_group.htest_albSG.id]
  tags=var.template-tag
}
#create a listener

resource "aws_lb_listener" "Htest_lb_listener"{
  load_balancer_arn=aws_lb.Htest_alb.arn 
  port=80
  protocol="HTTP"
default_action {
type = "forward"
target_group_arn = aws_lb_target_group.test-haggar.arn
}
}
# #attach ec2 instances        
# resource "aws_lb_target_group_attachment" "Htest_attach_ec2"{
#         count=length(var.instance_ids)

#         target_group_arn=aws_lb_target_group.test-haggar.arn
#         target_id        = var.instance_ids[count.index]
#         port             = 80
# }
        


