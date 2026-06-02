#!/bin/bash
# ==============================================================================
# Script de Instalación - Alta Disponibilidad con IP Virtual (VIP)
# Grupo 3 - Arquitectura de Computadoras (ACE-0623)
# Requiere privilegios de superusuario (sudo)
# ==============================================================================

GRN="\e[32m"
BLU="\e[34m"
RST="\e[0m"

echo -e "${BLU}=================================================${RST}"
echo -e "${GRN} Instalador Automatizado de Servidor HA (VIP) ${RST}"
echo -e "${BLU}=================================================${RST}"

# 1. Parámetros de configuración
read -p "1. ¿Este nodo será el MAESTRO (M) o el RESPALDO (R)?: " ROLE_INPUT
read -p "2. ¿Cuál es la interfaz de red local? (ej. enp0s3, eth0): " INTERFACE
read -p "3. ¿Cuál será la IP Virtual Permanente (VIP)? (ej. 192.168.1.100): " VIP_ADDRESS

if [[ "$ROLE_INPUT" == "M" || "$ROLE_INPUT" == "m" ]]; then
    STATE="MASTER"
    PRIORITY=150
    echo -e "[OK] Configuracion definida como MAESTRO (Prioridad $PRIORITY)"
else
    STATE="BACKUP"
    PRIORITY=100
    echo -e "[OK] Configuracion definida como RESPALDO (Prioridad $PRIORITY)"
fi

# 2. Instalación de paquetes
echo -e "\n${GRN}[+] Actualizando repositorios e instalando paquetes...${RST}"
apt update -y
apt install -y nginx keepalived ufw rsync

# 3. Generación de configuración Keepalived
echo -e "${GRN}[+] Generando /etc/keepalived/keepalived.conf...${RST}"

cat <<EOF > /etc/keepalived/keepalived.conf
vrrp_script chk_nginx {
    script "/usr/bin/pgrep nginx"
    interval 2
    weight -60
}

vrrp_instance VI_1 {
    state $STATE
    interface $INTERFACE
    virtual_router_id 51
    priority $PRIORITY
    advert_int 1
    authentication {
        auth_type PASS
        auth_pass root123
    }
    virtual_ipaddress {
        $VIP_ADDRESS
    }
    track_script {
        chk_nginx
    }
}
EOF

# 4. Configuración del firewall (UFW)
echo -e "${GRN}[+] Aplicando reglas de seguridad del firewall...${RST}"
ufw default deny incoming
ufw default allow outgoing
ufw allow 80/tcp
ufw allow 443/tcp
ufw limit 22/tcp
ufw allow 112
echo "y" | ufw enable

# 5. Reinicio y habilitación de servicios
echo -e "${GRN}[+] Reiniciando y habilitando servicios...${RST}"
systemctl restart nginx
systemctl restart keepalived
systemctl enable nginx
systemctl enable keepalived

echo -e "\n${BLU}=================================================${RST}"
echo -e "${GRN}Instalación finalizada correctamente.${RST}"
echo -e "Ejecute 'ip addr show $INTERFACE' para verificar el estado de la VIP."
echo -e "${BLU}=================================================${RST}"
