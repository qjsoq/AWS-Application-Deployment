module "vms" {
  source = "./modules/vms"
  vms = local.config.vms
  public_ssh = local.config.public_ssh_key
}