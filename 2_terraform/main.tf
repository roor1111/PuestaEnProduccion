terraform {
     required_providers {
        proxmox = {
            source  = "bpg/proxmox"
            version = "~> 0.112"
        }
     }
}


provider "proxmox" {
  endpoint = "https://172.16.90.200:8006/"
  api_token = var.proxmox_api_token
  insecure = true
}
variable "proxmox_api_token" {
  type      = string
  sensitive = true
}

locals {
  vms = {
    bbdd = {
      vm_id    = 104
      ip       = "172.16.90.151/24"
      name     = "BBDDRoberto"
      hostname = "servidorBBDDRoberto"
      packages = ["python-pip"]
      service  = ""
      update   = true
    }

    web2 = {
      vm_id    = 105
      ip       = "172.16.90.152/24"
      name     = "WEB2Roberto"
      hostname = "servidorWebRoberto"
      packages = ["nginx"]
      service  = "nginx"
      update   = true
    }

    web3 = {
      vm_id    = 106 
      ip       = "172.16.90.153/24"
      name     = "WEB3Roberto"
      hostname = "servidorWeb2Roberto"
      packages = ["apache2"]
      service  = "apache2"
      update   = true
    }
  }
}

resource "proxmox_virtual_environment_vm" "ubuntu" {
  for_each = local.vms

  name      = each.key
  vm_id     = each.value.vm_id
  node_name = "pve"

  clone {
    vm_id = 500
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 1024
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    ip_config {
      ipv4 {
        address = each.value.ip
        gateway = "172.16.90.2"
      }
    }

    user_account {
      username = "ubuntu"

      keys = [
        trimspace(file(pathexpand("~/.ssh/id_rsa.pub")))
      ]
    }
  }

  started = true
}