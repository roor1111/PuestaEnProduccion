#!/usr/bin/env bash
set -Eeuo pipefail

# Resuelve las rutas desde la ubicación del propio script, no desde el directorio actual.
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TERRAFORM_DIR="$PROJECT_DIR/terraform"
ANSIBLE_DIR="$PROJECT_DIR/ansible"
TFVARS_FILE="${1:-$TERRAFORM_DIR/terraform.tfvars}"

# Acepta como máximo una ruta alternativa al archivo de variables de Terraform.
if [[ $# -gt 1 ]]; then
  echo "Uso: $0 [ruta/a/terraform.tfvars]" >&2
  exit 2
fi

# Comprueba las herramientas necesarias antes de empezar a crear recursos.
for command_name in terraform ansible-playbook; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Error: no se encuentra '$command_name'. Instálalo antes de continuar." >&2
    exit 1
  fi
done

# Evita iniciar el despliegue si falta la configuración con credenciales y red.
if [[ ! -f "$TFVARS_FILE" ]]; then
  echo "Error: no existe el archivo de variables '$TFVARS_FILE'." >&2
  echo "Copia terraform/terraform.tfvars.example a terraform/terraform.tfvars y configúralo." >&2
  exit 1
fi
TFVARS_FILE="$(cd -- "$(dirname -- "$TFVARS_FILE")" && pwd)/$(basename -- "$TFVARS_FILE")"

# No permite iniciar Terraform mientras queden valores de ejemplo sin sustituir.
if grep -q 'REEMPLAZAR_' "$TFVARS_FILE"; then
  echo "Error: '$TFVARS_FILE' todavía contiene valores REEMPLAZAR_." >&2
  echo "Sustituye todos los marcadores por valores reales antes de continuar." >&2
  exit 1
fi

# Inicializa los proveedores y crea las máquinas virtuales en Proxmox.
terraform -chdir="$TERRAFORM_DIR" init -input=false
terraform -chdir="$TERRAFORM_DIR" validate
terraform -chdir="$TERRAFORM_DIR" apply \
  -input=false \
  -auto-approve \
  -var-file="$TFVARS_FILE"

# Espera SSH, instala Kubernetes, inicializa el clúster y despliega la web.
ansible-playbook -i "$ANSIBLE_DIR/inventory.ini" "$ANSIBLE_DIR/00-esperar-nodos.yml"
ansible-playbook -i "$ANSIBLE_DIR/inventory.ini" "$ANSIBLE_DIR/01-instalar-k8s.yml"
ansible-playbook -i "$ANSIBLE_DIR/inventory.ini" "$ANSIBLE_DIR/02-iniciar-cluster.yml"
ansible-playbook -i "$ANSIBLE_DIR/inventory.ini" "$ANSIBLE_DIR/03-desplegar-web.yml"

# Muestra la URL de acceso publicada por Terraform.
echo "Despliegue completado: $(terraform -chdir="$TERRAFORM_DIR" output -raw ip_web_final)"
