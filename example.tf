
module "c7n" {
  source          = "../"
  resource_prefix = "my-project-${terraform.workspace}"
  tags = {
    "Test" = "Test"
  }
}

output "c7n_role_id" {
  value = module.c7n.c7n_role_id
}

output "c7n_role_arn" {
  value = module.c7n.c7n_role_arn
}

output "bucket_id" {
  value = module.c7n.bucket_id
}

output "sqs_url" {
  value = module.c7n.sqs_url
}
