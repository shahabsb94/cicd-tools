module "jenkins" {
  source = "terraform-aws-modules/ec2-instance/aws"

  name = "jenkins"

  instance_type          = "t3.small"
  vpc_security_group_ids = ["sg-0975a9799f3b8eb50"]   #replace your SG
  subnet_id              = "subnet-0bbd42a72a4a6f79d" #replace your Subnet
  ami                    = "ami-0220d79f3f480ecf5"
  create_security_group  = false
  user_data              = file("jenkins.sh")
  tags = {
    Name = "jenkins"
  }

  # Define the root volume size and type
  root_block_device = {
    size                  = 50
    type                  = "gp3"
    delete_on_termination = true
  }
}

module "jenkins_agent" {
  source = "terraform-aws-modules/ec2-instance/aws"

  name = "jenkins-agent"

  instance_type          = "t3.small"
  vpc_security_group_ids = ["sg-0975a9799f3b8eb50"]   #replace your SG
  subnet_id              = "subnet-0bbd42a72a4a6f79d" #replace your Subnet
  ami                    = "ami-0220d79f3f480ecf5"
  create_security_group  = false
  user_data              = file("jenkins-agent.sh")
  tags = {
    Name = "jenkins-agent"
  }

  root_block_device = {
    size                  = 50
    type                  = "gp3"
    delete_on_termination = true
  }
}

module "records" {
  source  = "terraform-aws-modules/route53/aws//modules/records"
  version = "~> 2.0"

  zone_name = var.zone_name

  records = [
    {
      name = "jenkins"
      type = "A"
      ttl  = 1
      records = [
        module.jenkins.public_ip
      ]
      allow_overwrite = true
    },
    {
      name = "jenkins-agent"
      type = "A"
      ttl  = 1
      records = [
        module.jenkins_agent.private_ip
      ]
      allow_overwrite = true
    }
  ]

}