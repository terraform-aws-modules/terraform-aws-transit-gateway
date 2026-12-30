# Keep the plans offline and compatible with Terraform 1.6.
provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

variables {
  name      = "example"
  share_tgw = false
}

run "ipv4_route_on_ipv6_enabled_attachment" {
  command = plan

  variables {
    create_tgw = false
    vpc_attachments = {
      app = {
        tgw_id               = "tgw-0123456789abcdef0"
        vpc_id               = "vpc-0123456789abcdef0"
        subnet_ids           = ["subnet-0123456789abcdef0"]
        ipv6_support         = true
        vpc_route_table_ids  = ["rtb-0123456789abcdef0"]
        tgw_destination_cidr = "0.0.0.0/0"
      }
    }
  }

  assert {
    condition = (
      aws_route.this["rtb-0123456789abcdef0"].destination_cidr_block == "0.0.0.0/0" &&
      aws_route.this["rtb-0123456789abcdef0"].destination_ipv6_cidr_block == null
    )
    error_message = "An IPv4 route should set only destination_cidr_block even when the attachment supports IPv6."
  }
}

run "ipv6_default_route" {
  command = plan

  variables {
    vpc_attachments = {
      app = {
        vpc_id               = "vpc-0123456789abcdef0"
        subnet_ids           = ["subnet-0123456789abcdef0"]
        ipv6_support         = true
        vpc_route_table_ids  = ["rtb-0123456789abcdef0"]
        tgw_destination_cidr = "::/0"
      }
    }
  }

  assert {
    condition = (
      aws_route.this["rtb-0123456789abcdef0"].destination_ipv6_cidr_block == "::/0" &&
      aws_route.this["rtb-0123456789abcdef0"].destination_cidr_block == null
    )
    error_message = "An IPv6 route should set only destination_ipv6_cidr_block."
  }
}
