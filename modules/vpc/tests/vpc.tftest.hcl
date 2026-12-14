# Runs with `terraform test` against a mocked AWS provider: no account or credentials needed.
mock_provider "aws" {}

variables {
  name = "test"
  cidr = "10.20.0.0/16"
  azs  = ["eu-central-1a", "eu-central-1b", "eu-central-1c"]
}

run "subnets_are_laid_out_per_az" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 3 && length(aws_subnet.private) == 3
    error_message = "expected one public and one private subnet per AZ"
  }
  assert {
    condition     = aws_subnet.private[0].cidr_block == "10.20.16.0/20" && aws_subnet.public[0].cidr_block == "10.20.0.0/24"
    error_message = "unexpected subnet CIDRs"
  }
  assert {
    condition     = alltrue([for s in aws_subnet.public : s.map_public_ip_on_launch == false])
    error_message = "public subnets must not auto-assign public IPs"
  }
}

run "single_nat_by_default" {
  command = plan

  assert {
    condition     = length(aws_nat_gateway.this) == 1 && length(aws_route.private_nat) == 3
    error_message = "single mode should create 1 NAT shared by 3 private route tables"
  }
}

run "per_az_nat" {
  command = plan
  variables {
    nat_gateway_mode = "per_az"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 3
    error_message = "per_az mode should create one NAT per AZ"
  }
}

run "no_nat" {
  command = plan
  variables {
    nat_gateway_mode = "none"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0 && length(aws_route.private_nat) == 0
    error_message = "none mode must not create NATs or default routes"
  }
}

run "flow_logs_on_by_default" {
  command = plan

  assert {
    condition     = length(aws_flow_log.this) == 1 && aws_cloudwatch_log_group.flow_logs[0].retention_in_days == 30
    error_message = "flow logs should be enabled with 30-day retention"
  }
}

run "rejects_bad_az_count" {
  command = plan
  variables {
    azs = ["eu-central-1a"]
  }
  expect_failures = [var.azs]
}
