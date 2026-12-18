#The ROOT main.tf calls the module multiple times using for_each
#Each module call creates ONE instance
#The compute module itself is simple - it just creates one instance

#the root main creates: module.compute["Htest_web1"] and
#module.compute["Htest_web2"] 


# resource "aws_instance" "Htest_instance" {
#   #for_each = var.instances n--> no for each bec it gets called multiple times already in the main file

#             ami=var.ami
#             instance_type = var.instance_type
#             subnet_id=var.subnet_id
#             vpc_security_group_ids=var.security_group_ids
#             user_data = var.user_data
#             iam_instance_profile = "SSM-EC2-core"
#             tags=var.template-tag
#         }


resource "aws_launch_template" "launch_template" {
  name_prefix             = "Htest-launch-template"
  image_id                = var.ami
  instance_type           = var.instance_type
  user_data               =filebase64("${path.module}/userdata.sh")
  vpc_security_group_ids  =var.security_group_ids
  update_default_version  = true
  iam_instance_profile {
     name = "SSM-EC2-core"
   }
  tag_specifications {
    resource_type = "instance"
    tags =var.template-tag
  }
}


resource "aws_autoscaling_group" "Htest-asg" {
  name                 = "Htest-asg" 
  launch_template{
    id      = aws_launch_template.launch_template.id
  }
  min_size             = 2
  desired_capacity     = 2
  max_size             = 2
  # enabled_metrics      = var.enabled_metrics
  vpc_zone_identifier = [var.subnet_id] 
  target_group_arns    = [var.target_group_arn]
  lifecycle {
    create_before_destroy = true
  }
}
  