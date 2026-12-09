variable "name" {
  description = "VM name, e.g. vm-access-01."
  type        = string
}

variable "rebuild" {
  description = "Bump to recreate the VM, keeping everything else as it is."
  type        = number
  default     = 0
}

variable "node_name" {
  description = "Proxmox node."
  type        = string
}

variable "template_vm_id" {
  description = "VMID of the template to clone."
  type        = number
}

variable "template_node_name" {
  description = "Proxmox node that holds the template. Null for the VM's own node. A different one makes the provider clone there and migrate the VM to `node_name`."
  type        = string
  default     = null
}

variable "datastore_id" {
  description = "Datastore for the disk and the cloud-init drive."
  type        = string
}

variable "data_datastore_id" {
  description = "Datastore for the data disks. The system disk's (datastore_id) when null."
  type        = string
  default     = null
}

variable "vnet" {
  description = "Bridge the VM attaches to — its zone."
  type        = string
}

variable "mtu" {
  description = "The NIC's MTU, which the guest takes as its maximum when the VM starts. A vSwitch carries 1400 at most, so no guest may be wider than that."
  type        = number

  validation {
    condition     = var.mtu >= 576 && var.mtu <= 1400
    error_message = "mtu: between 576 and 1400, what a vSwitch carries."
  }
}

variable "ipv4_address" {
  description = "Static address in CIDR notation, inside the zone, e.g. 10.10.0.10/24."
  type        = string
}

variable "ipv4_gateway" {
  description = "Gateway: the host, on the zone's .1."
  type        = string
}

variable "dns_servers" {
  description = "Resolvers written by cloud-init."
  type        = list(string)
}

variable "cores" {
  description = "vCPUs."
  type        = number
  default     = 1
}

variable "memory_mb" {
  description = "Memory in MB."
  type        = number
  default     = 1024
}

variable "disk_size_gb" {
  description = "Root disk size. It can grow from the template's, never shrink."
  type        = number
  default     = 8
}

variable "data_disks_gb" {
  description = "Sizes of blank data disks, attached as scsi1 onwards in list order. None by default. Only append: removing or reordering an entry moves the disks after it onto other interfaces."
  type        = list(number)
  default     = []

  validation {
    condition     = alltrue([for s in var.data_disks_gb : s >= 1 && floor(s) == s])
    error_message = "Every data disk size is a whole number of GB, at least 1."
  }
}

variable "username" {
  description = "Admin user created by cloud-init; SSH keys only, no password."
  type        = string
}

variable "ssh_public_keys" {
  description = "Public keys authorised for username."
  type        = list(string)
}

variable "tags" {
  description = "Proxmox tags."
  type        = list(string)
  default     = []
}

variable "cpu_units" {
  description = "Proxmox CPU weight (cpuunits) under contention on the host. 100 is Proxmox's default; the CI VMs take less so a build only uses what the cluster leaves (infrastructure#362)."
  type        = number
  default     = 100

  validation {
    condition     = var.cpu_units >= 1 && var.cpu_units <= 10000
    error_message = "cpu_units is between 1 and 10000."
  }
}

variable "cpu_affinity" {
  description = "Host threads the VM may run on, in Proxmox's list syntax (e.g. 4-7,12-15). Null leaves it unpinned. The CI VMs share four of pve-2's physical cores so the cluster keeps the other four (infrastructure#364). Only root@pam may set it, not the API token: change it by hand on the node first, with `qm set <vmid> --affinity <list>`, then merge, so the plan shows nothing to change (infrastructure#366)."
  type        = string
  default     = null

  validation {
    condition     = var.cpu_affinity == null || can(regex("^[0-9]+(-[0-9]+)?(,[0-9]+(-[0-9]+)?)*$", var.cpu_affinity))
    error_message = "cpu_affinity is a list of host threads and ranges, e.g. 4-7,12-15."
  }
}

variable "cpu_type" {
  description = "QEMU CPU model. Rocky 10 (RHEL 10) needs x86-64-v3; Debian runs on x86-64-v2-AES."
  type        = string
  default     = "x86-64-v2-AES"
}
