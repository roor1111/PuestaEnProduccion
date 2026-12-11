terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.2-rc07"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "pm_api_url" {
  type = string
}
variable "pm_user" {
  type = string
}
variable "pm_password" {
  type      = string
  sensitive = true
}
variable "proxmox_node" {
  type = string
}
variable "template_id" {
  type    = number
  default = 500
}
variable "storage_name" {
  type = string
}
variable "network_bridge" {
  type = string
}
variable "gateway_ip" {
  type = string

  validation {
    condition     = can(cidrhost("${var.gateway_ip}/32", 0))
    error_message = "gateway_ip debe ser una dirección IPv4 válida."
  }
}
variable "ssh_public_key" {
  type = string
}
variable "k8s_username" {
  type    = string
  default = "roberto"
}
variable "k8s_password" {
  type      = string
  sensitive = true
}
variable "nodos" {
  type = map(object({
    vmid = optional(number)
    ip   = string
  }))

  validation {
    condition = length(var.nodos) == 3 && alltrue([
      for name in [
        "k8s-master-roberto",
        "k8s-worker1-roberto",
        "k8s-worker2-roberto",
      ] : contains(keys(var.nodos), name)
    ])
    error_message = "nodos debe definir k8s-master-roberto, k8s-worker1-roberto y k8s-worker2-roberto."
  }

  validation {
    condition     = alltrue([for node in values(var.nodos) : can(cidrnetmask(node.ip))])
    error_message = "Cada nodo debe tener una dirección IPv4 válida con prefijo CIDR, por ejemplo 172.16.90.154/24."
  }

  validation {
    condition = length(distinct([
      for node in values(var.nodos) : split("/", node.ip)[0]
    ])) == length(var.nodos)
    error_message = "Cada nodo debe tener una dirección IP distinta."
  }
}

provider "proxmox" {
  pm_api_url      = var.pm_api_url
  pm_user         = var.pm_user
  pm_password     = var.pm_password
  pm_tls_insecure = true
}

resource "proxmox_vm_qemu" "k8s_nodes" {
  for_each    = var.nodos
  name        = each.key
  vmid        = each.value.vmid
  target_node = var.proxmox_node
  clone_id    = var.template_id
  full_clone  = true
  agent       = 1
  os_type     = "cloud-init"
  memory      = 2048
  scsihw      = "virtio-scsi-pci"
  bootdisk    = "scsi0"

  cpu {
    cores = 2
  }

  disks {
    scsi {
      scsi0 {
        disk {
          size    = 20
          storage = var.storage_name
        }
      }
    }
    ide {
      ide2 {
        cloudinit {
          storage = var.storage_name
        }
      }
    }
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = var.network_bridge
  }

  ciuser     = var.k8s_username
  cipassword = var.k8s_password
  sshkeys    = file(pathexpand(var.ssh_public_key))
  ipconfig0  = "ip=${each.value.ip},gw=${var.gateway_ip}"
}

# Genera automáticamente el inventario para Ansible usando las IPs configuradas
resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content  = <<-EOT
    [master]
    k8s-master-roberto ansible_host=${split("/", var.nodos["k8s-master-roberto"].ip)[0]}

    [workers]
    k8s-worker1-roberto ansible_host=${split("/", var.nodos["k8s-worker1-roberto"].ip)[0]}
    k8s-worker2-roberto ansible_host=${split("/", var.nodos["k8s-worker2-roberto"].ip)[0]}

    [k8s_cluster:children]
    master
    workers

    [k8s_cluster:vars]
    ansible_user=${var.k8s_username}
    k8s_username=${var.k8s_username}
    ansible_become=yes
    ansible_ssh_private_key_file=${replace(pathexpand(var.ssh_public_key), ".pub", "")}
    ansible_ssh_common_args='-o StrictHostKeyChecking=no'
  EOT

  depends_on = [proxmox_vm_qemu.k8s_nodes]
}

output "ip_web_final" {
  value = "http://${split("/", var.nodos["k8s-master-roberto"].ip)[0]}:30080"
}