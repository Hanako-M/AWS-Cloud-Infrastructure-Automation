terraform{
    required_providers{
        aws={
          source = "hashicorp/aws"
          version= "~>6.55"
        }
    }

    backend "s3"{
        bucket="htest-statefilebucket"
        key="terraform.tfstate"
        region="us-west-2"
    }
}
