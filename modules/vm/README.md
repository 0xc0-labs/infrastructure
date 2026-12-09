# vm

A VM cloned from a Packer template (`packer/`: `debian-13-base`,
`rocky-10-base` or one built on them),
configured by cloud-init through the Proxmox API only — user, SSH keys,
static address, DNS. No SSH from the provider to the node, and no snippets.

- The NIC has the Proxmox firewall **on**: zone rules only apply to a guest
  whose NIC has it.
- The guest agent is on: the templates are baked with it, and the provider
  waits for it when the VM is created.
- Proxmox assigns the VM's VMID; nobody picks one.
- `prevent_destroy` on every VM: a deliberate rebuild lifts it in the same PR.

Everything inside the guest after first boot is Ansible's job.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.12 |
| <a name="requirement_proxmox"></a> [proxmox](#requirement\_proxmox) | 0.114.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_proxmox"></a> [proxmox](#provider\_proxmox) | 0.114.0 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [proxmox_virtual_environment_vm.main](https://registry.terraform.io/providers/bpg/proxmox/0.114.0/docs/resources/virtual_environment_vm) | resource |
| [terraform_data.rebuild](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cores"></a> [cores](#input\_cores) | vCPUs. | `number` | `1` | no |
| <a name="input_cpu_affinity"></a> [cpu\_affinity](#input\_cpu\_affinity) | Host threads the VM may run on, in Proxmox's list syntax (e.g. 4-7,12-15). Null leaves it unpinned. The CI VMs share four of pve-2's physical cores so the cluster keeps the other four (infrastructure#364). Only root@pam may set it, not the API token: change it by hand on the node first, with `qm set <vmid> --affinity <list>`, then merge, so the plan shows nothing to change (infrastructure#366). | `string` | `null` | no |
| <a name="input_cpu_type"></a> [cpu\_type](#input\_cpu\_type) | QEMU CPU model. Rocky 10 (RHEL 10) needs x86-64-v3; Debian runs on x86-64-v2-AES. | `string` | `"x86-64-v2-AES"` | no |
| <a name="input_cpu_units"></a> [cpu\_units](#input\_cpu\_units) | Proxmox CPU weight (cpuunits) under contention on the host. 100 is Proxmox's default; the CI VMs take less so a build only uses what the cluster leaves (infrastructure#362). | `number` | `100` | no |
| <a name="input_data_datastore_id"></a> [data\_datastore\_id](#input\_data\_datastore\_id) | Datastore for the data disks. The system disk's (datastore\_id) when null. | `string` | `null` | no |
| <a name="input_data_disks_gb"></a> [data\_disks\_gb](#input\_data\_disks\_gb) | Sizes of blank data disks, attached as scsi1 onwards in list order. None by default. Only append: removing or reordering an entry moves the disks after it onto other interfaces. | `list(number)` | `[]` | no |
| <a name="input_datastore_id"></a> [datastore\_id](#input\_datastore\_id) | Datastore for the disk and the cloud-init drive. | `string` | n/a | yes |
| <a name="input_disk_size_gb"></a> [disk\_size\_gb](#input\_disk\_size\_gb) | Root disk size. It can grow from the template's, never shrink. | `number` | `8` | no |
| <a name="input_dns_servers"></a> [dns\_servers](#input\_dns\_servers) | Resolvers written by cloud-init. | `list(string)` | n/a | yes |
| <a name="input_ipv4_address"></a> [ipv4\_address](#input\_ipv4\_address) | Static address in CIDR notation, inside the zone, e.g. 10.10.0.10/24. | `string` | n/a | yes |
| <a name="input_ipv4_gateway"></a> [ipv4\_gateway](#input\_ipv4\_gateway) | Gateway: the host, on the zone's .1. | `string` | n/a | yes |
| <a name="input_memory_mb"></a> [memory\_mb](#input\_memory\_mb) | Memory in MB. | `number` | `1024` | no |
| <a name="input_mtu"></a> [mtu](#input\_mtu) | The NIC's MTU, which the guest takes as its maximum when the VM starts. A vSwitch carries 1400 at most, so no guest may be wider than that. | `number` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | VM name, e.g. vm-access-01. | `string` | n/a | yes |
| <a name="input_node_name"></a> [node\_name](#input\_node\_name) | Proxmox node. | `string` | n/a | yes |
| <a name="input_rebuild"></a> [rebuild](#input\_rebuild) | Bump to recreate the VM, keeping everything else as it is. | `number` | `0` | no |
| <a name="input_ssh_public_keys"></a> [ssh\_public\_keys](#input\_ssh\_public\_keys) | Public keys authorised for username. | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Proxmox tags. | `list(string)` | `[]` | no |
| <a name="input_template_node_name"></a> [template\_node\_name](#input\_template\_node\_name) | Proxmox node that holds the template. Null for the VM's own node. A different one makes the provider clone there and migrate the VM to `node_name`. | `string` | `null` | no |
| <a name="input_template_vm_id"></a> [template\_vm\_id](#input\_template\_vm\_id) | VMID of the template to clone. | `number` | n/a | yes |
| <a name="input_username"></a> [username](#input\_username) | Admin user created by cloud-init; SSH keys only, no password. | `string` | n/a | yes |
| <a name="input_vnet"></a> [vnet](#input\_vnet) | Bridge the VM attaches to — its zone. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_ipv4_address"></a> [ipv4\_address](#output\_ipv4\_address) | Static address, without the prefix length. |
| <a name="output_mac_address"></a> [mac\_address](#output\_mac\_address) | MAC of the NIC. New on every creation, so it tells a recreated VM from the old one. |
| <a name="output_vm_id"></a> [vm\_id](#output\_vm\_id) | VMID. |
<!-- END_TF_DOCS -->
