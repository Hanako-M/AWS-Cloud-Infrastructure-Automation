resource "aws_iam_role" "Htest_IAM_role"{
    name="ec2_iam_role"
    assume_role_policy=jsonencode({
        Version="2012-10-17"
        Statement={
            Effect="Allow"
            Principal={
                Service="ec2.amazonaws.com"
                }
                Action="sts:AssumeRole"
        }
    })
}

#IAM POLICY
resource "aws_iam_policy" "Htest_IAM_policy" {
  name        = "allow_ec2_s3_policy"
  path        = "/"
  description = "allow the ec2 instance to upload in the s3 bucket"

  policy=jsonencode({
   Version="2012-10-17"
   Statement={
    Effect="Allow"
    Action=[
        "s3:getobject",
        "s3:putobject",
        "s3:listbucket"
    ]
    Resource=var.s3_bucket.arn
   }
   
  })
}

##ATTACH THE POLICY
resource "aws_iam_role_policy_attachment" "Htest_attach_policy"{
    role = aws_iam_role.Htest_IAM_role.name
    policy_arn=aws_iam_policy.Htest_IAM_policy.arn
}

#EC2 can;t use a role directly it needs an ###INSTANCE PROFILE###
resource "aws_iam_instance_profile" "Htest_ec2_inst_profile"{
    name_prefix ="Htest_instance_profile"
    role=aws_iam_role.Htest_IAM_role.name
}

resource "aws_secretsmanager_secret" "Htest_DB_pass"{
     name        = "htest-db-password" # A descriptive name for your secret
     description = "RDS database password for Htest_db"

}
#manage the secretsmanager secret metadata
resource "aws_secretsmanager_secret_version" "Htest_db_pass_ver"{
     secret_id     = aws_secretsmanager_secret.Htest_DB_pass.id
     secret_string = var.db_password #in variables file .gitignored 
}