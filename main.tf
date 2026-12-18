provider "aws" {
  region = "us-west-2"
}

module "networking" {
  source = "./modules/networking"
  vpc_cidr               = "10.0.0.0/16"
  public_subnet_cidrs    = {
    "us-west-2a" = "10.0.7.0/24"
    "us-west-2b" = "10.0.6.0/24"
  }
  private_app_subnet_cidrs = {
    "us-west-2a" = "10.0.2.0/24"
    "us-west-2b" = "10.0.3.0/24"
  }#in multiple availabilty zones
  private_db_subnet_cidrs = ["10.0.4.0/24", "10.0.5.0/24"]
  template-tag=local.template-tag
  ##instance_ids = module.compute.instance_ids===> reference 3la ellist wana 3ayza el values nafsaha
  # instance_ids = [for key_instance , i in module.compute : module.compute[key_instance].instance_id]
  
  ##lesson1: MODULE.COMPUTE IS A MAP OF MODULES SO I ITERATE OVER THIS MAP AND GET THE KEY WHICH IS THE INSTANCE NAME 
  ##AND OUTPUT THE INSTANCE ID WHICH IS ALREADY OUTPUT IN EVERY INSTANCE CREATED

  ##lesson2:to get the key and the index in a map in foreach 
}

#module.compute is now a MAP OF MODULES NOT A SINGLE MODULE 
#since for-eaching on it 
module "compute"{
    source = "./modules/compute"
    subnet_id=module.networking.app_subnet_id[0]
    ami                = "ami-07c5ecd8498c59db5" # Replace with your actual AMI ID
    instance_type      = "t2.micro"
    availability_zone  = "us-west-2a"
    security_group_ids = [module.networking.security_groupec2]
    user_data = file("modules/compute/userdata.sh") 
    template-tag=local.template-tag
    target_group_arn = module.networking.target_group_arn
}


#module "storage"{
 # source = "./modules/storage"
  
#}

resource "aws_s3_bucket" "import-bucket" {
    bucket="htest-tf-import-practice"
}

#db instanve rds
resource "aws_db_instance" "Htest_db" {
  allocated_storage    = 10
  db_name              = "Hdb_test"
  engine               = "postgres"
  engine_version       = "18.3"
  instance_class       = "db.t3.micro"
  username             = "foo"
  password             = "foobarbaz"
  apply_immediately    = true 
  db_subnet_group_name = module.networking.db_gpsubnet_name
  skip_final_snapshot =true
}

# 1. The CodeDeploy Application
resource "aws_codedeploy_app" "web_app" {
  name             = "Htest-web-app"
  compute_platform = "Server"
}

# 2. The Deployment Group
resource "aws_codedeploy_deployment_group" "web_dg" {
  app_name              = aws_codedeploy_app.web_app.name
  deployment_group_name = "Htest-deployment-group"
  service_role_arn      = aws_iam_role.codedeploy_service_role.arn

  # Link to your existing ASG
  autoscaling_groups = ["Htest-asg"]

  # Configuration for Load Balancer testing
  load_balancer_info {
    target_group_info {
       name= "test-haggar" #module.networking.target_group_arn # The name of your ALB Target Group
    }
  }

  deployment_config_name = "CodeDeployDefault.OneAtATime"

  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE"]
  }
}

resource "aws_iam_role" "codedeploy_service_role" {
  name = "Htest-codedeploy-service-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "codedeploy.amazonaws.com" }
    }]
  })
}
# Attach the standard AWS managed policy for CodeDeploy
resource "aws_iam_role_policy_attachment" "AWSCodeDeployRole" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole"
  role       = aws_iam_role.codedeploy_service_role.name
}