output "instance_ip" {
  description = "The public ip for ssh access"
  value = {
    for vm in aws_instance.vmka:
        vm.tags.Name => vm.public_ip
  }
}