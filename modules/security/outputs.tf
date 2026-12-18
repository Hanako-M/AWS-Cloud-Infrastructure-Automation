output "db_secret"{
    value=aws_secretsmanager_secret_version.Htest_db_pass_ver.secret_string
    sensitive=true #it won't be shown the plan
}