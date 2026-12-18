output "elb_dns_name"{
    value=aws_lb.Htest_alb.dns_name
}

output "app_subnet_id"{
    value= values(aws_subnet.Htest_app_subnet)[*].id
}

output "public_subnet_id"{
    value= values(aws_subnet.Htest_public_subnet)[*].id
}


output "security_groupec2"{
    value=aws_security_group.htest_ec2SG.id
}

output "db_gpsubnet_name"{
   value= aws_db_subnet_group.Htest_db_subnet_group.name

}
output "target_group_arn"{
 value=aws_lb_target_group.test-haggar.arn
}