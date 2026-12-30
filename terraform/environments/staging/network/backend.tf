terraform {
  backend "s3" {
    bucket       = "heh-tfstate-staging-gguillery"
    key          = "network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
