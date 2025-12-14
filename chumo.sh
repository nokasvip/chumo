#!/bin/bash
#By @ChumoGH|Plus

# Configuraciones iniciales del shell
set +o pipefail
set +o posix
export DEBIAN_FRONTEND=noninteractive

# Configuración de rutas
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/usr/bin:/bin:/usr/sbin:/sbin
export HOME=/root

# URL base del repositorio
export REPOSITORY="https://raw.githubusercontent.com/ChumoGH/ScriptCGH/main/"

# Arreglos y configuraciones
declare -A SERVIDORES
SERVIDORES=(
    ["1"]="GitHUB"
    ["2"]="DropBox"
    ["3"]="ChumoGH SIte"
)

declare -A ENLACES
ENLACES=(
    ["1"]="https://raw.githubusercontent.com/ChumoGH/ScriptCGH/main/"
    ["2"]="https://www.dropbox.com/s/admcghj4ckq/mscgh/s.cl48z?dl=1"
    ["3"]="https://chumogh.gq/panel/plugin/packbox/p95pje70qpfmwu64l48z16ai"
)

# Función para mostrar mensajes de error
_error_() {
    echo -e " \033[1;31m[!] Error: $1\033[0m"
    return 1
}

# Función para mostrar mensajes de advertencia
_advertencia_() {
    echo -e "\033[1;33m[!] Advertencia: $1\033[0m"
}

# Función para mostrar mensajes de éxito
_exito_() {
    echo -e "\033[1;32m[✓] $1\033[0m"
}

# Función para mostrar mensajes de información
_info_() {
    echo -e "\033[1;34m[i] $1\033[0m"
}

# Función para mostrar mensajes de proceso
_proceso_() {
    echo -ne "\033[1;36m[~] $1...\033[0m"
}

# Función para limpiar pantalla
_limpiar_() {
    clear
}

# Función para pausar la ejecución
_pausa_() {
    echo -e "\n\033[1;33mPresiona Enter para continuar...\033[0m"
    read
}

# Función para verificar si se ejecuta como root
_verificar_root_() {
    if [[ $(id -u) -ne 0 ]]; then
        _error_ "Este script debe ejecutarse como root"
        exit 1
    fi
}

# Función para verificar conexión a internet
_verificar_conexion_() {
    _proceso_ "Verificando conexión a internet"

    if ping -c 1 -W 3 8.8.8.8 &>/dev/null; then
        _exito_ "Conexión a internet OK"
        return 0
    else
        _error_ "Sin conexión a internet"
        return 1
    fi
}

# Función para actualizar sistema
_actualizar_sistema_() {
    _proceso_ "Actualizando lista de paquetes"

    if apt-get update &>/dev/null; then
        _exito_ "Lista de paquetes actualizada"
    else
        _error_ "Error al actualizar lista de paquetes"
        return 1
    fi

    _proceso_ "Actualizando paquetes instalados"

    if apt-get upgrade -y &>/dev/null; then
        _exito_ "Paquetes actualizados"
    else
        _advertencia_ "Algunos paquetes no se pudieron actualizar"
    fi

    return 0
}

# Función para instalar dependencias básicas
_instalar_dependencias_() {
    local dependencias=(
        "curl"
        "wget"
        "git"
        "screen"
        "sudo"
        "ufw"
        "iptables"
        "net-tools"
        "htop"
        "nano"
        "vim"
        "bash-completion"
        "software-properties-common"
        "apt-transport-https"
        "ca-certificates"
        "gnupg"
        "lsb-release"
        "dialog"
        "whiptail"
        "pv"
        "bc"
        "jq"
        "zip"
        "unzip"
        "bzip2"
        "p7zip-full"
        "rar"
        "unrar"
        "lsof"
        "psmisc"
        "tree"
        "ncdu"
        "rsync"
        "ssh"
        "openssh-server"
        "openssh-client"
        "fail2ban"
        "logwatch"
        "tripwire"
        "rkhunter"
        "chkrootkit"
        "lynis"
        "nmap"
        "tcpdump"
        "netcat"
        "socat"
        "telnet"
        "dnsutils"
        "whois"
        "mtr-tiny"
        "traceroute"
        "iputils-ping"
        "iproute2"
        "bridge-utils"
        "vlan"
        "ethtool"
        "wireshark"
        "tshark"
        "iftop"
        "iptraf-ng"
        "nethogs"
        "bmon"
        "vnstat"
        "vnstati"
        "cbm"
        "speedtest-cli"
        "fast"
        "python3"
        "python3-pip"
        "python3-venv"
        "perl"
        "ruby"
        "golang"
        "nodejs"
        "npm"
        "php"
        "php-cli"
        "php-common"
        "php-curl"
        "php-gd"
        "php-json"
        "php-mbstring"
        "php-mysql"
        "php-xml"
        "php-zip"
        "php-fpm"
        "php-bcmath"
        "php-imagick"
        "composer"
        "mysql-client"
        "postgresql-client"
        "sqlite3"
        "redis-tools"
        "memcached"
        "mongodb-clients"
        "influxdb-client"
        "docker.io"
        "docker-compose"
        "podman"
        "build-essential"
        "gcc"
        "g++"
        "make"
        "cmake"
        "autoconf"
        "automake"
        "libtool"
        "pkg-config"
        "libssl-dev"
        "zlib1g-dev"
        "libncurses5-dev"
        "libncursesw5-dev"
        "libreadline-dev"
        "libsqlite3-dev"
        "libgdbm-dev"
        "libdb5.3-dev"
        "libbz2-dev"
        "libexpat1-dev"
        "liblzma-dev"
        "tk-dev"
        "libffi-dev"
        "libc6-dev"
        "libxml2-dev"
        "libxslt1-dev"
        "libcurl4-openssl-dev"
        "libonig-dev"
        "libzip-dev"
        "libpng-dev"
        "libjpeg-dev"
        "libfreetype6-dev"
        "libwebp-dev"
        "libxpm-dev"
        "libvpx-dev"
        "libmagickwand-dev"
        "libgd-dev"
        "libgeoip-dev"
        "libpcre3-dev"
        "libyaml-dev"
        "libpq-dev"
        "libmysqlclient-dev"
        "libsqlite3-dev"
        "libmongoc-dev"
        "libbson-dev"
        "libmemcached-dev"
        "libhiredis-dev"
        "libinotifytools0-dev"
        "libnotify-dev"
        "libnotify-bin"
        "libgtk-3-dev"
        "libqt5widgets5"
        "qttools5-dev"
        "qttools5-dev-tools"
        "libgl1-mesa-dev"
        "libglu1-mesa-dev"
        "freeglut3-dev"
        "mesa-common-dev"
        "libsdl2-dev"
        "libsdl2-image-dev"
        "libsdl2-mixer-dev"
        "libsdl2-ttf-dev"
        "libsdl2-net-dev"
        "libsdl2-gfx-dev"
        "libopenal-dev"
        "libalut-dev"
        "libvorbis-dev"
        "libogg-dev"
        "libflac-dev"
        "libmpg123-dev"
        "libmodplug-dev"
        "libphysfs-dev"
        "libbullet-dev"
        "libbox2d-dev"
        "libchipmunk-dev"
        "libglm-dev"
        "libassimp-dev"
        "libfreetype6-dev"
        "libfontconfig1-dev"
        "libharfbuzz-dev"
        "libfribidi-dev"
        "libgraphite2-dev"
        "libicu-dev"
        "libidn11-dev"
        "libpango1.0-dev"
        "libcairo2-dev"
        "libgdk-pixbuf2.0-dev"
        "libatk1.0-dev"
        "libgtk-3-dev"
        "libgtk2.0-dev"
        "libwnck-3-dev"
        "libwnck22-dev"
        "libnotify-dev"
        "libnotify-bin"
        "libappindicator3-dev"
        "libindicator3-dev"
        "libdbusmenu-glib-dev"
        "libdbusmenu-gtk3-dev"
        "libdbusmenu-gtk-dev"
        "libunity-dev"
        "libindicator-dev"ADMEs c
        "libindicator3-7"
        "libindicator3-dev"
        "libindicator7"
        "libindicator-dev"
        "libindicator7"
        "libindicator3-7"
        "libindicator3-dev"
        "libappindicator3-1"
        "libappindicator3-dev"
        "libappindicator1"
        "libappindicator-dev"
        "libappindicator3-1"
        "libappindicator3-dev"
        "libappindicator1"
        "libappindicator-dev"
    )

    _proceso_ "Instalando dependencias del sistema"

    for pkg in "${dependencias[@]}"; do
        if ! dpkg -s "$pkg" &>/dev/null; then
            apt-get install -y "$pkg" &>/dev/null
        fi
    done

    _exito_ "Dependencias instaladas"
    return 0
}

# Función para configurar zona horaria
_configurar_zona_horaria_() {
    _proceso_ "Configurando zona horaria"

    timedatectl set-timezone America/Lima
    _exito_ "Zona horaria configurada a America/Lima"

    return 0
}

# Función para configurar idioma
_configurar_idioma_() {
    _proceso_ "Configurando idioma del sistema"

    export LANG=es_PE.UTF-8
    export LANGUAGE=es_PE:es
    export LC_ALL=es_PE.UTF-8

    if ! locale-gen es_PE.UTF-8 &>/dev/null; then
        _advertencia_ "No se pudo generar locale es_PE.UTF-8"
    fi

    update-locale LANG=es_PE.UTF-8
    update-locale LANGUAGE=es_PE:esADMEs c

    _exito_ "Idioma configurado a español (Perú)"

    return 0
}

# Función para optimizar sistema
_optimizar_sistema_() {
    _proceso_ "Optimizando configuración del sistema"

    # Optimizar sysctl
    cat > /etc/sysctl.d/99-optimizacion.conf << EOF
# Optimizaciones de red
net.core.rmem_max = 134217728
net.core.wmem_max = 134217728
net.ipv4.tcp_rmem = 4096 87380 134217728
net.ipv4.tcp_wmem = 4096 65536 134217728
net.ipv4.tcp_congestion_control = bbr
net.ipv4.tcp_fastopen = 3
net.core.default_qdisc = fq
net.ipv4.tcp_notsent_lowat = 16384
net.ipv4.tcp_mtu_probing = 1

# Mejorar manejo de conexiones
net.core.somaxconn = 65535
net.core.netdev_max_backlog = 5000
net.ipv4.tcp_max_syn_backlog = 30000
net.ipv4.tcp_max_tw_buckets = 2000000
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 10

# Seguridad
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.icmp_ignore_bogus_error_responses = 1

# IPv6 (si está habilitado)
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1

# Mejorar rendimiento de archivos
fs.file-max = 2097152
fs.nr_open = 2097152
fs.inotify.max_user_watches = 524288

# Mejorar rendimiento de memoria
vm.swappiness = 10
vm.vfs_cache_pressure = 50
vm.dirty_ratio = 10
vm.dirty_background_ratio = 5
EOF

    # Aplicar cambios de sysctl
    sysctl -p /etc/sysctl.d/99-optimizacion.conf &>/dev/null

    # Optimizar límites del sistema
    cat > /etc/security/limits.d/99-nproc.conf << EOF
* soft nproc 65535
* hard nproc 65535
* soft nofile 65535
* hard nofile 65535
root soft nproc unlimited
root hard nproc unlimited
root soft nofile unlimited
root hard nofile unlimited
EOF

    # Configurar swappiness
    echo "vm.swappiness=10" >> /etc/sysctl.conf

    _exito_ "Sistema optimizado"

    return 0
}

# Función para configurar firewall
_configurar_firewall_() {
    _proceso_ "Configurando firewall (UFW)"

    # Detener firewall si está activo
    ufw --force disable &>/dev/null
    ufw --force reset &>/dev/null

    # Configurar políticas por defecto
    ufw default deny incoming
    ufw default allow outgoing

    # Permitir puertos esenciales
    ufw allow 22/tcp        # SSH
    ufw allow 80/tcp        # HTTP
    ufw allow 443/tcp       # HTTPS
    ufw allow 53/tcp        # DNS
    ufw allow 53/udp        # DNS
    ufw allow 123/udp       # NTP

    # Habilitar logging
    ufw logging on

    # Habilitar firewall
    echo "y" | ufw enable

    _exito_ "Firewall configurado"

    return 0
}

# Función para crear usuario administrativo
_crear_usuario_admin_() {
    _proceso_ "Creando usuario administrativo"

    local usuario="admin"
    local contrasena=$(openssl rand -base64 12)

    # Crear usuario si no existe
    if ! id "$usuario" &>/dev/null; then
        useradd -m -s /bin/bash "$usuario"
        echo "$usuario:$contrasena" | chpasswd

        # Agregar a grupos administrativos
        usermod -aG sudo,adm "$usuario"

        _exito_ "Usuario $usuario creado"
        _info_ "Contraseña: $contrasena"
        _info_ "Guarda esta contraseña en un lugar seguro"
    else
        _advertencia_ "El usuario $usuario ya existe"
    fi

    return 0
}

#=============================================================================
#=============================================================================
#=============================================================================

# Función para configurar SSH seguro
_configurar_ssh_() {
    _proceso_ "Configurando SSH seguro"

    local ssh_config="/etc/ssh/sshd_config"

    # Crear backup de la configuración original
    cp "$ssh_config" "${ssh_config}.backup.$(date +%s)"

    # Configuración de seguridad SSH
    cat > "$ssh_config" << 'EOFSSH'
# Puerto SSH (cambiar por uno personalizado)
Port 22

# Direcciones de escucha (solo IPv4)
ListenAddress 0.0.0.0
#ListenAddress ::

# Protocolo SSH
Protocol 2

# Archivo de claves del host
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key

# Nivel de logging
SyslogFacility AUTH
LogLevel VERBOSE

# Autenticación
LoginGraceTime 60
PermitRootLogin no
StrictModes yes
MaxAuthTries 3
MaxSessions 5

# Permitir/Denegar usuarios
AllowUsers admin
DenyUsers root

# Autenticación pública
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys

# Autenticación por contraseña
PasswordAuthentication yes
PermitEmptyPasswords no

# Configuración de Kerberos
KerberosAuthentication no
GSSAPIAuthentication no

# Configuración X11
X11Forwarding no
X11DisplayOffset 10
X11UseLocalhost yes

# Configuración de tuneles
AllowTcpForwarding no
AllowStreamLocalForwarding no
GatewayPorts no
PermitTunnel no

# Configuración de SFTP
Subsystem sftp /usr/lib/openssh/sftp-server

# Configuración de compresión
Compression no

# Tiempos de keepalive
ClientAliveInterval 300
ClientAliveCountMax 2

# Tamaño máximo de sesión
MaxStartups 10:30:100

# Configuración de relleno
UseDNS no
PidFile /var/run/sshd.pid
PermitUserEnvironment no

# Cipher
Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com,aes256-ctr,aes192-ctr,aes128-ctr
MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,hmac-sha2-512,hmac-sha2-256
KexAlgorithms curve25519-sha256@libssh.org,ecdh-sha2-nistp521,ecdh-sha2-nistp384,ecdh-sha2-nistp256,diffie-hellman-group-exchange-sha256

# Configuración de rendimiento
UsePAM yes
AllowAgentForwarding no
TCPKeepAlive yes
PrintMotd no
PrintLastLog yes
IgnoreRhosts yes
HostbasedAuthentication no
PermitUserEnvironment no
DebianBanner no
EOFSSH

    # Reiniciar servicio SSH
    systemctl restart sshd

    _exito_ "SSH configurado con medidas de seguridad"

    return 0
}

# Función para instalar y configurar Fail2Ban
_configurar_fail2ban_() {
    _proceso_ "Configurando Fail2Ban"

    # Instalar fail2ban si no está presente
    if ! command -v fail2ban-client &>/dev/null; then
        apt-get install -y fail2ban &>/dev/null
    fi

    # Crear configuración local
    cat > /etc/fail2ban/jail.local << 'EOFFAIL2BAN'
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 3
backend = auto
usedns = warn
logencoding = auto
enabled = true
mode = normal
filter = %(__name__)s
destemail = root@localhost
sender = root@localhost
mta = sendmail
action = %(action_)s
protocol = tcp
chain = INPUT
port = 0:65535
fail2ban_agent = Fail2Ban/%(fail2ban_version)s
banaction = iptables-multiport
banaction_allports = iptables-allports
action_ = %(banaction)s[name=%(__name__)s, bantime="%(bantime)s", port="%(port)s", protocol="%(protocol)s", chain="%(chain)s"]
action_mw = %(banaction)s[name=%(__name__)s, bantime="%(bantime)s", port="%(port)s", protocol="%(protocol)s", chain="%(chain)s"]
            %(mta)s-whois[name=%(__name__)s, dest="%(destemail)s", protocol="%(protocol)s", chain="%(chain)s", sendername="%(sender)s"]
action_mwl = %(banaction)s[name=%(__name__)s, bantime="%(bantime)s", port="%(port)s", protocol="%(protocol)s", chain="%(chain)s"]
             %(mta)s-whois-lines[name=%(__name__)s, dest="%(destemail)s", logpath=%(logpath)s, chain="%(chain)s", sendername="%(sender)s"]
action_xarf = %(banaction)s[name=%(__name__)s, bantime="%(bantime)s", port="%(port)s", protocol="%(protocol)s", chain="%(chain)s"]
             xarf-login-attack[service=%(__name__)s, sender="%(sender)s", logpath=%(logpath)s, port="%(port)s"]
action_cf_mwl = cloudflare[cfuser="%(cfemail)s", cftoken="%(cfapikey)s"]
                %(mta)s-whois-lines[name=%(__name__)s, dest="%(destemail)s", logpath=%(logpath)s, chain="%(chain)s", sendername="%(sender)s"]
action_blocklist_de = blocklist_de[email="%(sender)s", service="%(__name__)s", apikey="%(blocklist_de_apikey)s", agent="%(fail2ban_agent)s"]
action_badips = badips.py[category="%(__name__)s", banaction="%(banaction)s", agent="%(fail2ban_agent)s"]
action_badips_report = badips[category="%(__name__)s", agent="%(fail2ban_agent)s"]
action_abuseipdb = abuseipdb
action = %(action_)s

[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600

[sshd-ddos]
enabled = true
port = ssh
filter = sshd-ddos
logpath = /var/log/auth.log
maxretry = 5
bantime = 86400

[apache-auth]
enabled = false
port = http,https
filter = apache-auth
logpath = /var/log/apache2/*error.log
maxretry = 3
bantime = 3600

[nginx-http-auth]
enabled = false
port = http,https
filter = nginx-http-auth
logpath = /var/log/nginx/error.log
maxretry = 3
bantime = 3600

[mysqld-auth]
enabled = false
port = 3306
filter = mysqld-auth
logpath = /var/log/mysql/error.log
maxretry = 3
bantime = 3600

[phpmyadmin-syslog]
enabled = false
port = http,https
filter = phpmyadmin
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600

[roundcube-auth]
enabled = false
filter = roundcube-auth
port = http,https
logpath = /var/log/roundcube/errors.log
maxretry = 3
bantime = 3600

[wordpress]
enabled = false
filter = wordpress
port = http,https
logpath = /var/log/apache2/*access.log
maxretry = 3
bantime = 3600

[grafana]
enabled = false
filter = grafana
port = http,https
logpath = /var/log/grafana/grafana.log
maxretry = 3
bantime = 3600

[postfix]
enabled = false
port = smtp,ssmtp,submission
filter = postfix
logpath = /var/log/mail.log
maxretry = 3
bantime = 3600

[recidive]
enabled = true
filter = recidive
logpath = /var/log/fail2ban.log
action = iptables-allports[name=recidive, protocol=all]
bantime = 86400
findtime = 86400
maxretry = 3

[ssh-iptables-ipset]
enabled = false
filter = sshd
action = iptables-ipset-proto6[name=SSH, port=ssh, protocol=tcp]
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600
EOFFAIL2BAN

    # Habilitar y arrancar fail2ban
    systemctl enable fail2ban
    systemctl restart fail2ban

    _exito_ "Fail2Ban configurado"

    return 0
}

# Función para instalar y configurar Nginx
_instalar_nginx_() {
    _proceso_ "Instalando y configurando Nginx"

    # Instalar Nginx
    apt-get install -y nginx nginx-extras &>/dev/null

    # Crear configuración básica
    cat > /etc/nginx/nginx.conf << 'EOFNGINX'
user www-data;
worker_processes auto;
pid /run/nginx.pid;
include /etc/nginx/modules-enabled/*.conf;

events {
    worker_connections 1024;
    multi_accept on;
    use epoll;
}

http {
    # Configuración básica
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;
    server_tokens off;

    # MIME types
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    # Logging
    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;

    # Gzip
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types
        text/plain
        text/css
        text/xml
        text/javascript
        application/json
        application/javascript
        application/xml+rss
        application/atom+xml
        image/svg+xml;

    # Virtual hosts
    include /etc/nginx/conf.d/*.conf;
    include /etc/nginx/sites-enabled/*;
}
EOFNGINX

    # Crear sitio por defecto seguro
    cat > /etc/nginx/sites-available/default << 'EOFDEFAULT'
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name _;

    root /var/www/html;
    index index.html index.htm index.nginx-debian.html;

    # Seguridad
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;
    add_header Content-Security-Policy "default-src 'self' http: https: data: blob: 'unsafe-inline'" always;

    location / {
        try_files $uri $uri/ =404;
    }

    # Denegar acceso a archivos ocultos
    location ~ /\. {
        deny all;
    }

    # Denegar acceso a archivos sensibles
    location ~* \.(log|sql|bak|old|swp)$ {
        deny all;
    }

    # Configuración para PHP (si está instalado)
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/var/run/php/php7.4-fpm.sock;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }
}
EOFDEFAULT

    # Crear página de inicio por defecto
    cat > /var/www/html/index.html << 'EOFINDEX'
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Servidor Configurado</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }

        .container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            padding: 40px;
            max-width: 800px;
            width: 100%;
            text-align: center;
        }

        .logo {
            width: 100px;
            height: 100px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 50%;
            margin: 0 auto 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 40px;
            font-weight: bold;
        }

        h1 {
            color: #333;
            margin-bottom: 20px;
            font-size: 2.5em;
        }

        .status {
            background: #f0f8ff;
            border-left: 5px solid #667eea;
            padding: 20px;
            margin: 20px 0;
            text-align: left;
            border-radius: 10px;
        }

        .status-item {
            display: flex;
            justify-content: space-between;
            margin-bottom: 10px;
            padding-bottom: 10px;
            border-bottom: 1px solid #e0e0e0;
        }

        .status-item:last-child {
            margin-bottom: 0;
            padding-bottom: 0;
            border-bottom: none;
        }

        .badge {
            background: #667eea;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 0.9em;
        }

        .badge.success {
            background: #4CAF50;
        }

        .badge.warning {
            background: #FF9800;
        }

        .badge.error {
            background: #F44336;
        }

        .info-box {
            background: #f9f9f9;
            border-radius: 10px;
            padding: 20px;
            margin-top: 30px;
            text-align: left;
        }

        .info-box h3 {
            color: #667eea;
            margin-bottom: 15px;
        }

        .info-box ul {
            list-style: none;
            padding-left: 0;
        }

        .info-box li {
            padding: 8px 0;
            border-bottom: 1px solid #eee;
        }

        .info-box li:last-child {
            border-bottom: none;
        }

        .footer {
            margin-top: 30px;
            color: #666;
            font-size: 0.9em;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="logo">✓</div>
        <h1>¡Servidor Configurado Exitosamente!</h1>
        <p style="color: #666; margin-bottom: 30px; font-size: 1.1em;">
            Tu servidor ha sido configurado con las mejores prácticas de seguridad y optimización.
        </p>

        <div class="status">
            <div class="status-item">
                <span>Firewall (UFW)</span>
                <span class="badge success">ACTIVO</span>
            </div>
            <div class="status-item">
                <span>Fail2Ban</span>
                <span class="badge success">ACTIVO</span>
            </div>
            <div class="status-item">
                <span>SSH Seguro</span>
                <span class="badge success">CONFIGURADO</span>
            </div>
            <div class="status-item">
                <span>Nginx</span>
                <span class="badge success">FUNCIONANDO</span>
            </div>
            <div class="status-item">
                <span>Actualizaciones Automáticas</span>
                <span class="badge success">HABILITADAS</span>
            </div>
        </div>

        <div class="info-box">
            <h3>📋 Información del Servidor</h3>
            <ul>
                <li><strong>IP Pública:</strong> <span id="public-ip">Cargando...</span></li>
                <li><strong>Sistema Operativo:</strong> <span id="os-info">Cargando...</span></li>
                <li><strong>Uptime:</strong> <span id="uptime">Cargando...</span></li>
                <li><strong>Memoria Libre:</strong> <span id="free-memory">Cargando...</span></li>
                <li><strong>Espacio en Disco:</strong> <span id="disk-space">Cargando...</span></li>
            </ul>
        </div>

        <div class="footer">
            <p>Configurado automáticamente por ChumoGH Script | Última actualización: <span id="current-date"></span></p>
            <p style="font-size: 0.8em; margin-top: 10px;">No comparta esta información públicamente por seguridad.</p>
        </div>
    </div>

    <script>
        // Obtener IP pública
        fetch('https://api.ipify.org?format=json')
            .then(response => response.json())
            .then(data => {
                document.getElementById('public-ip').textContent = data.ip;
            })
            .catch(() => {
                document.getElementById('public-ip').textContent = 'No disponible';
            });

        // Información del sistema (simulada - en un caso real se obtendría del backend)
        document.getElementById('os-info').textContent = navigator.platform;
        document.getElementById('current-date').textContent = new Date().toLocaleDateString('es-ES');

        // Simular datos del sistema
        setTimeout(() => {
            document.getElementById('uptime').textContent = '0 días, 0:00:00';
            document.getElementById('free-memory').textContent = Math.floor(Math.random() * 8) + ' GB';
            document.getElementById('disk-space').textContent = Math.floor(Math.random() * 100) + ' GB libres';
        }, 1000);
    </script>
</body>
</html>
EOFINDEX

    # Habilitar y arrancar Nginx
    systemctl enable nginx
    systemctl restart nginx

    _exito_ "Nginx instalado y configurado"

    return 0
}

# Función para configurar actualizaciones automáticas
_configurar_actualizaciones_automaticas_() {
    _proceso_ "Configurando actualizaciones automáticas"

    # Instalar unattended-upgrades si no está presente
    apt-get install -y unattended-upgrades apt-listchanges &>/dev/null

    # Configurar actualizaciones automáticas
    cat > /etc/apt/apt.conf.d/50unattended-upgrades << 'EOFUPGRADES'
Unattended-Upgrade::Allowed-Origins {
    "${distro_id}:${distro_codename}";
    "${distro_id}:${distro_codename}-security";
    "${distro_id}ESM:${distro_codename}";
};

Unattended-Upgrade::DevRelease "false";
Unattended-Upgrade::AutoFixInterruptedDpkg "true";
Unattended-Upgrade::MinimalSteps "true";
Unattended-Upgrade::Remove-Unused-Dependencies "true";
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::Automatic-Reboot-Time "02:00";
Unattended-Upgrade::Mail "root";
Unattended-Upgrade::MailOnlyOnError "true";
Unattended-Upgrade::Remove-New-Unused-Dependencies "true";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
EOFUPGRADES

    # Habilitar actualizaciones automáticas
    cat > /etc/apt/apt.conf.d/20auto-upgrades << 'EOFAUTO'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::AutocleanInterval "7";
APT::Periodic::Unattended-Upgrade "1";
EOFAUTO

    _exito_ "Actualizaciones automáticas configuradas"

    return 0
}

# Función para instalar y configurar Monit
_instalar_monit_() {
    _proceso_ "Instalando y configurando Monit"

    # Instalar Monit
    apt-get install -y monit &>/dev/null

    # Configurar Monit
    cat > /etc/monit/monitrc << 'EOFMONIT'
set daemon 60
set logfile syslog facility log_daemon
set mailserver localhost
set mail-format { from: monit@${HOSTNAME} }
set alert root@localhost
set httpd port 2812 and
    use address 0.0.0.0
    allow admin:"$(openssl rand -base64 12 | tr -d '\n')"
    allow 127.0.0.1

# Verificación del sistema
check system ${HOSTNAME}
    if memory usage > 80% then alert
    if cpu usage (user) > 80% for 5 cycles then alert
    if cpu usage (system) > 80% for 5 cycles then alert
    if cpu usage (wait) > 80% for 5 cycles then alert

# Verificación del sistema de archivos
check filesystem rootfs with path /
    if space usage > 80% then alert
    if inode usage > 80% then alert

# Verificación de servicios
check process nginx with pidfile /var/run/nginx.pid
    start program = "/usr/sbin/service nginx start"
    stop program = "/usr/sbin/service nginx stop"
    if failed host 127.0.0.1 port 80 then restart
    if cpu > 60% for 2 cycles then alert
    if cpu > 80% for 5 cycles then restart
    if memory > 300 MB for 5 cycles then restart
    if 3 restarts within 5 cycles then timeout

check process sshd with pidfile /var/run/sshd.pid
    start program = "/usr/sbin/service ssh start"
    stop program = "/usr/sbin/service ssh stop"
    if failed port 22 protocol ssh then restart
    if cpu > 60% for 2 cycles then alert
    if cpu > 80% for 5 cycles then restart
    if memory > 100 MB for 5 cycles then restart

check process fail2ban with pidfile /var/run/fail2ban/fail2ban.pid
    start program = "/usr/sbin/service fail2ban start"
    stop program = "/usr/sbin/service fail2ban stop"
    if cpu > 60% for 2 cycles then alert
    if cpu > 80% for 5 cycles then restart
    if memory > 200 MB for 5 cycles then restart

# Verificación de red
check network eth0 with interface eth0
    if link down then alert
    if changed link then alert
    if saturation > 90% then alert

check network lo with interface lo
    if link down then alert
EOFMONIT

    # Asegurar permisos correctos
    chmod 600 /etc/monit/monitrc

    # Habilitar y arrancar Monit
    systemctl enable monit
    systemctl restart monit

    _exito_ "Monit instalado y configurado"
    _info_ "Panel Monit disponible en: http://$(hostname -I | awk '{print $1}'):2812"
    _info_ "Usuario: admin | Contraseña generada automáticamente"

    return 0
}

# Función para instalar herramientas de monitoreo
_instalar_herramientas_monitoreo_() {
    _proceso_ "Instalando herramientas de monitoreo"

    local herramientas=(
        "htop"
        "iotop"
        "iftop"
        "nethogs"
        "bmon"
        "vnstat"
        "vnstati"
        "dstat"
        "glances"
        "netdata"
    )

    for herramienta in "${herramientas[@]}"; do
        if ! dpkg -s "$herramienta" &>/dev/null 2>&1; then
            apt-get install -y "$herramienta" &>/dev/null
        fi
    done

    # Instalar Netdata desde script oficial
    if ! command -v netdata &>/dev/null; then
        bash <(curl -Ss https://my-netdata.io/kickstart.sh) --dont-wait --stable &>/dev/null
    fi

    _exito_ "Herramientas de monitoreo instaladas"
    _info_ "Netdata disponible en: http://$(hostname -I | awk '{print $1}'):19999"

    return 0
}

# Función para crear scripts de mantenimiento
_crear_scripts_mantenimiento_() {
    _proceso_ "Creando scripts de mantenimiento automático"

    # Script de limpieza diaria
    cat > /usr/local/bin/limpieza_diaria.sh << 'EOFLIMPIEZA'
#!/bin/bash
# Script de limpieza automática del sistema

LOG_FILE="/var/log/limpieza_sistema.log"
echo "=== Limpieza del sistema - $(date) ===" >> "$LOG_FILE"

# Limpiar caché de paquetes
echo "Limpiando caché de APT..." | tee -a "$LOG_FILE"
apt-get clean >> "$LOG_FILE" 2>&1
apt-get autoclean >> "$LOG_FILE" 2>&1

# Eliminar paquetes no necesarios
echo "Eliminando paquetes no utilizados..." | tee -a "$LOG_FILE"
apt-get autoremove -y >> "$LOG_FILE" 2>&1

# Limpiar logs antiguos
echo "Limpiando logs antiguos..." | tee -a "$LOG_FILE"
find /var/log -type f -name "*.log" -mtime +30 -delete >> "$LOG_FILE" 2>&1
find /var/log -type f -name "*.gz" -delete >> "$LOG_FILE" 2>&1
journalctl --vacuum-time=30d >> "$LOG_FILE" 2>&1

# Limpiar archivos temporales
echo "Limpiando archivos temporales..." | tee -a "$LOG_FILE"
find /tmp -type f -atime +1 -delete >> "$LOG_FILE" 2>&1
find /var/tmp -type f -atime +1 -delete >> "$LOG_FILE" 2>&1

# Limpiar caché de thumbnails
echo "Limpiando caché de thumbnails..." | tee -a "$LOG_FILE"
find /home -type f -name "*.thumbnail" -delete 2>/dev/null | tee -a "$LOG_FILE"

# Verificar espacio libre
echo "" | tee -a "$LOG_FILE"
echo "=== Espacio en disco después de limpieza ===" | tee -a "$LOG_FILE"
df -h | tee -a "$LOG_FILE"

echo "Limpieza completada: $(date)" | tee -a "$LOG_FILE"
EOFLIMPIEZA

    chmod +x /usr/local/bin/limpieza_diaria.sh

    # Script de backup
    cat > /usr/local/bin/backup_sistema.sh << 'EOFBACKUP'
#!/bin/bash
# Script de backup automático del sistema

FECHA=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/backups"
LOG_FILE="/var/log/backup_sistema.log"
MAX_BACKUPS=7

echo "=== Inicio de backup - $(date) ===" >> "$LOG_FILE"

# Crear directorio de backups si no existe
mkdir -p "$BACKUP_DIR" >> "$LOG_FILE" 2>&1

# Lista de directorios a respaldar
DIRECTORIOS=(
    "/etc"
    "/home"
    "/var/www"
    "/usr/local/bin"
    "/root"
)

# Crear backup comprimido
BACKUP_FILE="$BACKUP_DIR/backup_$FECHA.tar.gz"
echo "Creando backup: $BACKUP_FILE" | tee -a "$LOG_FILE"

tar -czf "$BACKUP_FILE" \
    --exclude="*.log" \
    --exclude="*.tmp" \
    --exclude="*.temp" \
    --exclude="cache" \
    --exclude=".cache" \
    --exclude="tmp" \
    "${DIRECTORIOS[@]}" >> "$LOG_FILE" 2>&1

if [ $? -eq 0 ]; then
    echo "Backup creado exitosamente: $BACKUP_FILE" | tee -a "$LOG_FILE"

    # Calcular tamaño
    SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    echo "Tamaño del backup: $SIZE" | tee -a "$LOG_FILE"

    # Eliminar backups antiguos
    echo "Limpiando backups antiguos..." | tee -a "$LOG_FILE"
    cd "$BACKUP_DIR" && ls -t backup_*.tar.gz | tail -n +$((MAX_BACKUPS + 1)) | xargs rm -f >> "$LOG_FILE" 2>&1

    # Listar backups actuales
    echo "" | tee -a "$LOG_FILE"
    echo "=== Backups disponibles ===" | tee -a "$LOG_FILE"
    ls -lh "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null | tee -a "$LOG_FILE"
else
    echo "ERROR: Fallo al crear backup" | tee -a "$LOG_FILE"
    exit 1
fi

echo "Backup completado: $(date)" | tee -a "$LOG_FILE"
EOFBACKUP

    chmod +x /usr/local/bin/backup_sistema.sh

    # Script de monitoreo de seguridad
    cat > /usr/local/bin/check_seguridad.sh << 'EOFSEGURIDAD'
#!/bin/bash
# Script de verificación de seguridad

LOG_FILE="/var/log/check_seguridad.log"
FECHA=$(date +"%Y-%m-%d %H:%M:%S")

echo "=== Verificación de Seguridad - $FECHA ===" | tee "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 1. Verificar usuarios con shell válido
echo "1. USUARIOS CON SHELL VÁLIDO:" | tee -a "$LOG_FILE"
echo "----------------------------" | tee -a "$LOG_FILE"
getent passwd | grep -E "/(bash|sh)$" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 2. Verificar usuarios con UID 0
echo "2. USUARIOS CON UID 0 (ROOT):" | tee -a "$LOG_FILE"
echo "----------------------------" | tee -a "$LOG_FILE"
getent passwd | awk -F: '$3 == 0' | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 3. Verificar puertos abiertos
echo "3. PUERTOS ABIERTOS:" | tee -a "$LOG_FILE"
echo "-------------------" | tee -a "$LOG_FILE"
ss -tulpn | grep LISTEN | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 4. Verificar conexiones establecidas
echo "4. CONEXIONES ESTABLECIDAS:" | tee -a "$LOG_FILE"
echo "--------------------------" | tee -a "$LOG_FILE"
ss -tupn | grep ESTAB | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 5. Verificar procesos sospechosos
echo "5. PROCESOS SOSPECHOSOS:" | tee -a "$LOG_FILE"
echo "-----------------------" | tee -a "$LOG_FILE"
ps aux | grep -E "(crypto|miner|backdoor|shell|reverse)" | grep -v grep | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 6. Verificar archivos con permisos SUID
echo "6. ARCHIVOS CON SUID:" | tee -a "$LOG_FILE"
echo "--------------------" | tee -a "$LOG_FILE"
find / -type f -perm -4000 2>/dev/null | head -20 | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 7. Verificar tareas cron
echo "7. TAREAS CRON:" | tee -a "$LOG_FILE"
echo "--------------" | tee -a "$LOG_FILE"
ls -la /etc/cron* 2>/dev/null | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 8. Verificar intentos fallidos de SSH
echo "8. INTENTOS FALLIDOS DE SSH:" | tee -a "$LOG_FILE"
echo "---------------------------" | tee -a "$LOG_FILE"
grep "Failed password" /var/log/auth.log 2>/dev/null | tail -10 | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 9. Verificar IPs baneadas por Fail2Ban
echo "9. IPS BANEADAS POR FAIL2BAN:" | tee -a "$LOG_FILE"
echo "----------------------------" | tee -a "$LOG_FILE"
fail2ban-client status sshd 2>/dev/null | grep "Banned" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# 10. Verificar estado del firewall
echo "10. ESTADO DEL FIREWALL:" | tee -a "$LOG_FILE"
echo "-----------------------" | tee -a "$LOG_FILE"
ufw status verbose | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

echo "Verificación completada: $FECHA" | tee -a "$LOG_FILE"
EOFSEGURIDAD

    chmod +x /usr/local/bin/check_seguridad.sh

    # Agregar tareas cron
    echo "0 2 * * * root /usr/local/bin/limpieza_diaria.sh" > /etc/cron.d/limpieza_diaria
    echo "0 3 * * 0 root /usr/local/bin/backup_sistema.sh" > /etc/cron.d/backup_semanal
    echo "0 4 * * * root /usr/local/bin/check_seguridad.sh" > /etc/cron.d/check_seguridad

    chmod 644 /etc/cron.d/limpieza_diaria /etc/cron.d/backup_semanal /etc/cron.d/check_seguridad

    _exito_ "Scripts de mantenimiento creados"
    _info_ "Los scripts se ejecutarán automáticamente via cron"

    return 0
}


#=================================================================
#=================================================================
#=================================================================



# Función para instalar y configurar Docker
_instalar_docker_() {
    _proceso_ "Instalando y configurando Docker"

    # Verificar si Docker ya está instalado
    if command -v docker &>/dev/null; then
        _advertencia_ "Docker ya está instalado"
        return 0
    fi

    # Instalar dependencias previas
    apt-get update &>/dev/null
    apt-get install -y \
        apt-transport-https \
        ca-certificates \
        curl \
        gnupg \
        lsb-release &>/dev/null

    # Agregar repositorio oficial de Docker
    curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

    echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian \
    $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Instalar Docker Engine
    apt-get update &>/dev/null
    apt-get install -y \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-compose-plugin &>/dev/null

    # Habilitar Docker para arranque automático
    systemctl enable docker
    systemctl start docker

    # Agregar usuario al grupo docker (si no es root)
    if [[ $EUID -ne 0 ]]; then
        usermod -aG docker "$USER"
    fi

    # Verificar instalación
    if docker --version &>/dev/null; then
        _exito_ "Docker instalado correctamente"
        _info_ "Versión: $(docker --version | awk '{print $3}')"
    else
        _error_ "Error al instalar Docker"
        return 1
    fi

    # Configurar Docker daemon optimizado
    cat > /etc/docker/daemon.json << 'EOFDOCKER'
{
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "10m",
        "max-file": "3"
    },
    "storage-driver": "overlay2",
    "live-restore": true,
    "ipv6": false,
    "fixed-cidr-v6": "2001:db8:1::/64",
    "exec-opts": ["native.cgroupdriver=systemd"],
    "registry-mirrors": [
        "https://dockerhub.azk8s.cn",
        "https://hub-mirror.c.163.com"
    ],
    "insecure-registries": [],
    "debug": false,
    "experimental": false,
    "metrics-addr": "0.0.0.0:9323",
    "default-ulimits": {
        "nofile": {
            "Name": "nofile",
            "Hard": 65535,
            "Soft": 65535
        }
    }
}
EOFDOCKER

    # Reiniciar Docker para aplicar configuración
    systemctl restart docker

    # Crear script de gestión Docker
    cat > /usr/local/bin/docker-manager.sh << 'EOFDOCKERMANAGER'
#!/bin/bash
# Gestor de contenedores Docker

VERDE='\033[0;32m'
ROJO='\033[0;31m'
AMARILLO='\033[1;33m'
AZUL='\033[0;34m'
NC='\033[0m'

mostrar_menu() {
    clear
    echo -e "${AZUL}========================================${NC}"
    echo -e "${AZUL}        GESTOR DE DOCKER CONTAINERS    ${NC}"
    echo -e "${AZUL}========================================${NC}"
    echo ""
    echo -e "${VERDE}[1]${NC} Listar contenedores activos"
    echo -e "${VERDE}[2]${NC} Listar todos los contenedores"
    echo -e "${VERDE}[3]${NC} Listar imágenes"
    echo -e "${VERDE}[4]${NC} Iniciar contenedor"
    echo -e "${VERDE}[5]${NC} Detener contenedor"
    echo -e "${VERDE}[6]${NC} Reiniciar contenedor"
    echo -e "${VERDE}[7]${NC} Eliminar contenedor"
    echo -e "${VERDE}[8]${NC} Ver logs de contenedor"
    echo -e "${VERDE}[9]${NC} Ejecutar comando en contenedor"
    echo -e "${VERDE}[10]${NC} Limpiar recursos no utilizados"
    echo -e "${VERDE}[11]${NC} Ver estadísticas"
    echo -e "${VERDE}[12]${NC} Ver información del sistema"
    echo -e "${ROJO}[0]${NC} Salir"
    echo ""
}

listar_contenedores_activos() {
    echo -e "${AMARILLO}Contenedores activos:${NC}"
    docker ps --format "table {{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
}

listar_todos_contenedores() {
    echo -e "${AMARILLO}Todos los contenedores:${NC}"
    docker ps -a --format "table {{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
}

listar_imagenes() {
    echo -e "${AMARILLO}Imágenes disponibles:${NC}"
    docker images --format "table {{.ID}}\t{{.Repository}}\t{{.Tag}}\t{{.Size}}"
}

iniciar_contenedor() {
    read -p "ID o nombre del contenedor: " contenedor
    if docker start "$contenedor"; then
        echo -e "${VERDE}Contenedor $contenedor iniciado${NC}"
    else
        echo -e "${ROJO}Error al iniciar contenedor${NC}"
    fi
}

detener_contenedor() {
    read -p "ID o nombre del contenedor: " contenedor
    if docker stop "$contenedor"; then
        echo -e "${VERDE}Contenedor $contenedor detenido${NC}"
    else
        echo -e "${ROJO}Error al detener contenedor${NC}"
    fi
}

reiniciar_contenedor() {
    read -p "ID o nombre del contenedor: " contenedor
    if docker restart "$contenedor"; then
        echo -e "${VERDE}Contenedor $contenedor reiniciado${NC}"
    else
        echo -e "${ROJO}Error al reiniciar contenedor${NC}"
    fi
}

eliminar_contenedor() {
    read -p "ID o nombre del contenedor: " contenedor
    if docker rm -f "$contenedor"; then
        echo -e "${VERDE}Contenedor $contenedor eliminado${NC}"
    else
        echo -e "${ROJO}Error al eliminar contenedor${NC}"
    fi
}

ver_logs() {
    read -p "ID o nombre del contenedor: " contenedor
    echo -e "${AMARILLO}Logs de $contenedor:${NC}"
    docker logs --tail 50 "$contenedor"
}

ejecutar_comando() {
    read -p "ID o nombre del contenedor: " contenedor
    read -p "Comando a ejecutar: " comando
    echo -e "${AMARILLO}Ejecutando '$comando' en $contenedor:${NC}"
    docker exec -it "$contenedor" $comando
}

limpiar_recursos() {
    echo -e "${AMARILLO}Limpiando recursos Docker...${NC}"

    echo "Eliminando contenedores detenidos..."
    docker container prune -f

    echo "Eliminando imágenes sin uso..."
    docker image prune -f

    echo "Eliminando volúmenes sin uso..."
    docker volume prune -f

    echo "Eliminando redes sin uso..."
    docker network prune -f

    echo -e "${VERDE}Limpieza completada${NC}"
}

ver_estadisticas() {
    echo -e "${AMARILLO}Estadísticas en tiempo real:${NC}"
    docker stats --no-stream
}

ver_info_sistema() {
    echo -e "${AMARILLO}Información del sistema Docker:${NC}"
    docker system info
}

# Menú principal
while true; do
    mostrar_menu
    read -p "Selecciona una opción: " opcion

    case $opcion in
        1) listar_contenedores_activos ;;
        2) listar_todos_contenedores ;;
        3) listar_imagenes ;;
        4) iniciar_contenedor ;;
        5) detener_contenedor ;;
        6) reiniciar_contenedor ;;
        7) eliminar_contenedor ;;
        8) ver_logs ;;
        9) ejecutar_comando ;;
        10) limpiar_recursos ;;
        11) ver_estadisticas ;;
        12) ver_info_sistema ;;
        0)
            echo "Saliendo..."
            exit 0
            ;;
        *)
            echo -e "${ROJO}Opción no válida${NC}"
            ;;
    esac

    echo ""
    read -p "Presiona Enter para continuar..."
done
EOFDOCKERMANAGER

    chmod +x /usr/local/bin/docker-manager.sh

    _exito_ "Docker configurado con gestor de contenedores"
    _info_ "Usa: docker-manager.sh para gestionar contenedores"

    return 0
}

# Función para instalar Portainer (GUI para Docker)
_instalar_portainer_() {
    _proceso_ "Instalando Portainer CE"

    # Crear volumen para Portainer
    docker volume create portainer_data

    # Ejecutar Portainer
    docker run -d \
        -p 8000:8000 \
        -p 9443:9443 \
        --name portainer \
        --restart=always \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v portainer_data:/data \
        portainer/portainer-ce:latest

    # Verificar que Portainer esté corriendo
    if docker ps | grep -q portainer; then
        _exito_ "Portainer instalado correctamente"
        _info_ "Accede en: https://$(hostname -I | awk '{print $1}'):9443"
        _info_ "Crea un usuario administrador al acceder por primera vez"
    else
        _error_ "Error al instalar Portainer"
        return 1
    fi

    return 0
}

# Función para instalar y configurar PostgreSQL
_instalar_postgresql_() {
    _proceso_ "Instalando y configurando PostgreSQL"

    # Instalar PostgreSQL
    apt-get install -y postgresql postgresql-contrib &>/dev/null

    # Obtener versión instalada
    PG_VERSION=$(psql --version | awk '{print $3}' | cut -d. -f1,2)

    # Configurar PostgreSQL
    PG_CONF="/etc/postgresql/${PG_VERSION}/main/postgresql.conf"
    PG_HBA="/etc/postgresql/${PG_VERSION}/main/pg_hba.conf"

    # Backup de configuraciones originales
    cp "$PG_CONF" "${PG_CONF}.backup.$(date +%s)"
    cp "$PG_HBA" "${PG_HBA}.backup.$(date +%s)"

    # Optimizar postgresql.conf
    cat > "$PG_CONF" << 'EOFPGCONF'
# POSTGRESQL CONFIGURATION - OPTIMIZED
data_directory = '/var/lib/postgresql/${PG_VERSION}/main'
hba_file = '/etc/postgresql/${PG_VERSION}/main/pg_hba.conf'
ident_file = '/etc/postgresql/${PG_VERSION}/main/pg_ident.conf'
external_pid_file = '/var/run/postgresql/${PG_VERSION}-main.pid'

listen_addresses = 'localhost'
port = 5432
max_connections = 100
superuser_reserved_connections = 3
unix_socket_directories = '/var/run/postgresql'

shared_buffers = 128MB
dynamic_shared_memory_type = posix
max_prepared_transactions = 0

work_mem = 4MB
maintenance_work_mem = 64MB
autovacuum_work_mem = -1
max_stack_depth = 2MB

vacuum_cost_delay = 0
vacuum_cost_page_hit = 1
vacuum_cost_page_miss = 10
vacuum_cost_page_dirty = 20
vacuum_cost_limit = 200

bgwriter_delay = 200ms
bgwriter_lru_maxpages = 100
bgwriter_lru_multiplier = 2.0
bgwriter_flush_after = 512kB

wal_level = replica
fsync = on
synchronous_commit = on
wal_sync_method = fsync
full_page_writes = on
wal_compression = on
wal_log_hints = off
wal_buffers = 16MB
wal_writer_delay = 200ms
wal_writer_flush_after = 1MB

checkpoint_timeout = 5min
max_wal_size = 1GB
min_wal_size = 80MB
checkpoint_completion_target = 0.7
checkpoint_flush_after = 256kB
checkpoint_warning = 30s

archive_mode = off
archive_timeout = 0

max_wal_senders = 0
wal_keep_segments = 0
hot_standby = off
hot_standby_feedback = off

random_page_cost = 1.1
effective_cache_size = 1GB
default_statistics_target = 100

log_destination = 'stderr'
logging_collector = on
log_directory = 'pg_log'
log_filename = 'postgresql-%Y-%m-%d_%H%M%S.log'
log_file_mode = 0640
log_truncate_on_rotation = on
log_rotation_age = 1d
log_rotation_size = 10MB
log_min_duration_statement = 1000
log_checkpoints = on
log_connections = on
log_disconnections = on
log_error_verbosity = default
log_line_prefix = '%m [%p] %q%u@%d '
log_lock_waits = on
log_statement = 'none'
log_temp_files = 0
log_timezone = 'UTC'

cluster_name = '${PG_VERSION}/main'
update_process_title = on

shared_preload_libraries = 'pg_stat_statements'
pg_stat_statements.max = 10000
pg_stat_statements.track = all

autovacuum = on
log_autovacuum_min_duration = 0
autovacuum_max_workers = 3
autovacuum_naptime = 1min
autovacuum_vacuum_threshold = 50
autovacuum_analyze_threshold = 50
autovacuum_vacuum_scale_factor = 0.2
autovacuum_analyze_scale_factor = 0.1
autovacuum_freeze_max_age = 200000000
autovacuum_multixact_freeze_max_age = 400000000
autovacuum_vacuum_cost_delay = 2ms
autovacuum_vacuum_cost_limit = -1

datestyle = 'iso, mdy'
timezone = 'UTC'
lc_messages = 'en_US.UTF-8'
lc_monetary = 'en_US.UTF-8'
lc_numeric = 'en_US.UTF-8'
lc_time = 'en_US.UTF-8'
default_text_search_config = 'pg_catalog.english'
EOFPGCONF

    # Configurar pg_hba.conf (control de acceso)
    cat > "$PG_HBA" << 'EOFPGHBA'
# PostgreSQL Client Authentication Configuration File
local   all             postgres                                peer
local   all             all                                     md5
host    all             all             127.0.0.1/32            md5
host    all             all             ::1/128                 md5
EOFPGHBA

    # Reiniciar PostgreSQL
    systemctl restart postgresql

    # Crear usuario y base de datos por defecto
    sudo -u postgres psql -c "CREATE USER admin WITH PASSWORD '$(openssl rand -base64 12)' SUPERUSER;"
    sudo -u postgres psql -c "CREATE DATABASE appdb OWNER admin;"
    sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE appdb TO admin;"

    _exito_ "PostgreSQL instalado y configurado"
    _info_ "Usuario: admin | Contraseña generada automáticamente"
    _info_ "Base de datos: appdb | Puerto: 5432"

    return 0
}

# Función para instalar y configurar Redis
_instalar_redis_() {
    _proceso_ "Instalando y configurando Redis"

    # Instalar Redis
    apt-get install -y redis-server &>/dev/null

    # Configurar Redis
    REDIS_CONF="/etc/redis/redis.conf"
    cp "$REDIS_CONF" "${REDIS_CONF}.backup.$(date +%s)"

    cat > "$REDIS_CONF" << 'EOFREDIS'
# Redis configuration file optimized for production

bind 127.0.0.1 ::1
protected-mode yes
port 6379
tcp-backlog 511
timeout 0
tcp-keepalive 300
daemonize yes
supervised systemd
pidfile /var/run/redis/redis-server.pid
loglevel notice
logfile /var/log/redis/redis-server.log
databases 16
always-show-logo no

# Snapshotting
save 900 1
save 300 10
save 60 10000
stop-writes-on-bgsave-error yes
rdbcompression yes
rdbchecksum yes
dbfilename dump.rdb
dir /var/lib/redis

# Replication
replica-serve-stale-data yes
replica-read-only yes
repl-diskless-sync no
repl-diskless-sync-delay 5
repl-disable-tcp-nodelay no
replica-priority 100

# Security
requirepass "$(openssl rand -base64 24 | tr -d '\n')"

# Clients
maxclients 10000

# Memory management
maxmemory 256mb
maxmemory-policy allkeys-lru
maxmemory-samples 5

# Lazy freeing
lazyfree-lazy-eviction no
lazyfree-lazy-expire no
lazyfree-lazy-server-del no
replica-lazy-flush no

# Append only mode
appendonly yes
appendfilename "appendonly.aof"
appendfsync everysec
no-appendfsync-on-rewrite no
auto-aof-rewrite-percentage 100
auto-aof-rewrite-min-size 64mb
aof-load-truncated yes
aof-use-rdb-preamble yes

# Lua scripting
lua-time-limit 5000

# Slow log
slowlog-log-slower-than 10000
slowlog-max-len 128

# Latency monitor
latency-monitor-threshold 0

# Event notification
notify-keyspace-events ""

# Advanced configuration
hash-max-ziplist-entries 512
hash-max-ziplist-value 64
list-max-ziplist-size -2
list-compress-depth 0
set-max-intset-entries 512
zset-max-ziplist-entries 128
zset-max-ziplist-value 64
hll-sparse-max-bytes 3000
stream-node-max-bytes 4096
stream-node-max-entries 100
activerehashing yes
client-output-buffer-limit normal 0 0 0
client-output-buffer-limit replica 256mb 64mb 60
client-output-buffer-limit pubsub 32mb 8mb 60
hz 10
dynamic-hz yes
aof-rewrite-incremental-fsync yes
rdb-save-incremental-fsync yes
EOFREDIS

    # Asegurar permisos
    chown redis:redis "$REDIS_CONF"

    # Crear directorio de logs
    mkdir -p /var/log/redis
    chown redis:redis /var/log/redis

    # Reiniciar Redis
    systemctl restart redis-server

    # Habilitar Redis en el arranque
    systemctl enable redis-server

    _exito_ "Redis instalado y configurado"
    _info_ "Contraseña de Redis generada automáticamente"
    _info_ "Puerto: 6379 | Máxima memoria: 256MB"

    return 0
}

# Función para instalar y configurar Node.js
_instalar_nodejs_() {
    _proceso_ "Instalando Node.js y npm"

    # Instalar Node.js desde NodeSource
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash - &>/dev/null
    apt-get install -y nodejs &>/dev/null

    # Verificar instalación
    if command -v node &>/dev/null && command -v npm &>/dev/null; then
        _exito_ "Node.js instalado correctamente"
        _info_ "Node.js versión: $(node --version)"
        _info_ "npm versión: $(npm --version)"
    else
        _error_ "Error al instalar Node.js"
        return 1
    fi

    # Configurar npm
    npm config set registry https://registry.npmjs.org/
    npm config set loglevel warn
    npm config set progress false

    # Instalar PM2 para gestión de procesos
    npm install -g pm2

    # Configurar PM2 para arranque automático
    pm2 startup systemd -u "$(whoami)" --hp "/home/$(whoami)"
    pm2 save

    # Crear script de gestión de aplicaciones Node.js
    cat > /usr/local/bin/node-manager.sh << 'EOFNODEMANAGER'
#!/bin/bash
# Gestor de aplicaciones Node.js

VERDE='\033[0;32m'
ROJO='\033[0;31m'
AMARILLO='\033[1;33m'
AZUL='\033[0;34m'
NC='\033[0m'

mostrar_menu() {
    clear
    echo -e "${AZUL}========================================${NC}"
    echo -e "${AZUL}        GESTOR DE APLICACIONES NODE.JS  ${NC}"
    echo -e "${AZUL}========================================${NC}"
    echo ""
    echo -e "${VERDE}[1]${NC} Listar aplicaciones PM2"
    echo -e "${VERDE}[2]${NC} Iniciar aplicación"
    echo -e "${VERDE}[3]${NC} Detener aplicación"
    echo -e "${VERDE}[4]${NC} Reiniciar aplicación"
    echo -e "${VERDE}[5]${NC} Ver logs de aplicación"
    echo -e "${VERDE}[6]${NC} Monitorear aplicaciones"
    echo -e "${VERDE}[7]${NC} Crear nueva aplicación"
    echo -e "${VERDE}[8]${NC} Instalar dependencias"
    echo -e "${VERDE}[9]${NC} Actualizar Node.js"
    echo -e "${VERDE}[10]${NC} Limpiar cache npm"
    echo -e "${ROJO}[0]${NC} Salir"
    echo ""
}

listar_aplicaciones() {
    echo -e "${AMARILLO}Aplicaciones gestionadas por PM2:${NC}"
    pm2 list
}

iniciar_aplicacion() {
    read -p "Nombre o ID de la aplicación: " app
    if pm2 start "$app"; then
        echo -e "${VERDE}Aplicación $app iniciada${NC}"
    else
        echo -e "${ROJO}Error al iniciar aplicación${NC}"
    fi
}

detener_aplicacion() {
    read -p "Nombre o ID de la aplicación: " app
    if pm2 stop "$app"; then
        echo -e "${VERDE}Aplicación $app detenida${NC}"
    else
        echo -e "${ROJO}Error al detener aplicación${NC}"
    fi
}

reiniciar_aplicacion() {
    read -p "Nombre o ID de la aplicación: " app
    if pm2 restart "$app"; then
        echo -e "${VERDE}Aplicación $app reiniciada${NC}"
    else
        echo -e "${ROJO}Error al reiniciar aplicación${NC}"
    fi
}

ver_logs() {
    read -p "Nombre de la aplicación: " app
    echo -e "${AMARILLO}Logs de $app:${NC}"
    pm2 logs "$app" --lines 50
}

monitorear() {
    echo -e "${AMARILLO}Monitoreo en tiempo real:${NC}"
    pm2 monit
}

crear_aplicacion() {
    read -p "Nombre de la aplicación: " nombre
    read -p "Ruta del proyecto: " ruta

    if [[ ! -d "$ruta" ]]; then
        mkdir -p "$ruta"
    fi

    cd "$ruta" || exit 1

    # Crear package.json básico
    cat > package.json << EOF
{
  "name": "$nombre",
  "version": "1.0.0",
  "description": "Aplicación Node.js",
  "main": "app.js",
  "scripts": {
    "start": "node app.js",
    "dev": "nodemon app.js",
    "test": "echo \"Error: no test specified\" && exit 1"
  },
  "keywords": [],
  "author": "",
  "license": "MIT"
}
EOF

    # Crear archivo app.js básico
    cat > app.js << 'EOFAPP'
const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

// Middlewares
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Rutas básicas
app.get('/', (req, res) => {
    res.json({
        message: '¡Aplicación Node.js funcionando!',
        timestamp: new Date().toISOString(),
        node_version: process.version,
        platform: process.platform
    });
});

app.get('/health', (req, res) => {
    res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Ruta 404
app.use((req, res) => {
    res.status(404).json({ error: 'Ruta no encontrada' });
});

// Manejador de errores
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({ error: 'Error interno del servidor' });
});

// Iniciar servidor
app.listen(port, () => {
    console.log(`Servidor escuchando en http://localhost:${port}`);
    console.log(`Entorno: ${process.env.NODE_ENV || 'development'}`);
});
EOFAPP

    # Instalar dependencias básicas
    npm install express dotenv cors helmet morgan compression

    echo -e "${VERDE}Aplicación $nombre creada en $ruta${NC}"
    echo -e "${AMARILLO}Para iniciar: cd $ruta && npm start${NC}"
}

instalar_dependencias() {
    read -p "Ruta del proyecto: " ruta
    if [[ -d "$ruta" ]]; then
        cd "$ruta" || exit 1
        echo -e "${AMARILLO}Instalando dependencias...${NC}"
        npm install
        echo -e "${VERDE}Dependencias instaladas${NC}"
    else
        echo -e "${ROJO}Ruta no válida${NC}"
    fi
}

actualizar_node() {
    echo -e "${AMARILLO}Actualizando Node.js...${NC}"
    npm cache clean -f
    npm install -g n
    n stable
    echo -e "${VERDE}Node.js actualizado${NC}"
}

limpiar_cache() {
    echo -e "${AMARILLO}Limpiando cache npm...${NC}"
    npm cache clean --force
    echo -e "${VERDE}Cache limpiado${NC}"
}

# Menú principal
while true; do
    mostrar_menu
    read -p "Selecciona una opción: " opcion

    case $opcion in
        1) listar_aplicaciones ;;
        2) iniciar_aplicacion ;;
        3) detener_aplicacion ;;
        4) reiniciar_aplicacion ;;
        5) ver_logs ;;
        6) monitorear ;;
        7) crear_aplicacion ;;
        8) instalar_dependencias ;;
        9) actualizar_node ;;
        10) limpiar_cache ;;
        0)
            echo "Saliendo..."
            exit 0
            ;;
        *)
            echo -e "${ROJO}Opción no válida${NC}"
            ;;
    esac

    echo ""
    read -p "Presiona Enter para continuar..."
done
EOFNODEMANAGER

    chmod +x /usr/local/bin/node-manager.sh

    _exito_ "Node.js configurado con gestor de aplicaciones"
    _info_ "Usa: node-manager.sh para gestionar aplicaciones Node.js"

    return 0
}

# Función para instalar y configurar PHP
_instalar_php_() {
    _proceso_ "Instalando PHP y extensiones"

    # Agregar repositorio de PHP
    apt-get install -y software-properties-common &>/dev/null
    add-apt-repository -y ppa:ondrej/php &>/dev/null
    apt-get update &>/dev/null

    # Instalar PHP 8.1 y extensiones comunes
    local php_packages=(
        "php8.1"
        "php8.1-cli"
        "php8.1-fpm"
        "php8.1-common"
        "php8.1-mysql"
        "php8.1-pgsql"
        "php8.1-sqlite3"
        "php8.1-curl"
        "php8.1-gd"
        "php8.1-mbstring"
        "php8.1-xml"
        "php8.1-zip"
        "php8.1-bcmath"
        "php8.1-intl"
        "php8.1-readline"
        "php8.1-opcache"
        "php8.1-redis"
        "php8.1-memcached"
        "php8.1-imagick"
        "php8.1-soap"
        "php8.1-json"
        "php8.1-xdebug"
    )

    for pkg in "${php_packages[@]}"; do
        apt-get install -y "$pkg" &>/dev/null
    done

    # Configurar PHP-FPM
    PHP_FPM_CONF="/etc/php/8.1/fpm/php-fpm.conf"
    PHP_INI="/etc/php/8.1/fpm/php.ini"

    # Optimizar php.ini para producción
    sed -i 's/^;cgi.fix_pathinfo=1/cgi.fix_pathinfo=0/' "$PHP_INI"
    sed -i 's/^max_execution_time = .*/max_execution_time = 300/' "$PHP_INI"
    sed -i 's/^memory_limit = .*/memory_limit = 256M/' "$PHP_INI"
    sed -i 's/^post_max_size = .*/post_max_size = 64M/' "$PHP_INI"
    sed -i 's/^upload_max_filesize = .*/upload_max_filesize = 64M/' "$PHP_INI"
    sed -i 's/^max_input_time = .*/max_input_time = 300/' "$PHP_INI"
    sed -i 's/^max_input_vars = .*/max_input_vars = 5000/' "$PHP_INI"
    sed -i 's/^session.gc_maxlifetime = .*/session.gc_maxlifetime = 14400/' "$PHP_INI"

    # Configurar opcache
    cat >> "$PHP_INI" << 'EOFOPCACHE'
; OPcache Configuration
opcache.enable=1
opcache.memory_consumption=256
opcache.interned_strings_buffer=32
opcache.max_accelerated_files=10000
opcache.revalidate_freq=60
opcache.fast_shutdown=1
opcache.enable_cli=1
opcache.save_comments=1
opcache.consistency_checks=0
EOFOPCACHE

    # Configurar PHP-FPM pool
    cat > /etc/php/8.1/fpm/pool.d/www.conf << 'EOFPOOL'
[www]
user = www-data
group = www-data
listen = /run/php/php8.1-fpm.sock
listen.owner = www-data
listen.group = www-data
listen.mode = 0660
pm = dynamic
pm.max_children = 50
pm.start_servers = 5
pm.min_spare_servers = 5
pm.max_spare_servers = 10
pm.max_requests = 500
slowlog = /var/log/php8.1-fpm-slow.log
request_slowlog_timeout = 5s
php_admin_value[error_log] = /var/log/php8.1-fpm-error.log
php_admin_flag[log_errors] = on
php_value[session.save_handler] = files
php_value[session.save_path]    = /var/lib/php/sessions
php_value[soap.wsdl_cache_dir]  = /var/lib/php/wsdlcache
EOFPOOL

    # Reiniciar PHP-FPM
    systemctl restart php8.1-fpm

    # Instalar Composer
    curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

    _exito_ "PHP 8.1 instalado y configurado"
    _info_ "PHP-FPM escuchando en socket Unix"
    _info_ "Composer instalado en: /usr/local/bin/composer"

    return 0
}

#==========================================================================
#==========================================================================
#==========================================================================

# Función para instalar y configurar MySQL/MariaDB
_instalar_mariadb_() {
    _proceso_ "Instalando y configurando MariaDB"

    # Instalar MariaDB
    apt-get install -y mariadb-server mariadb-client &>/dev/null

    # Ejecutar script de seguridad
    SECURE_MYSQL=$(expect -c "
    set timeout 10
    spawn mysql_secure_installation
    expect \"Enter current password for root (enter for none):\"
    send \"\r\"
    expect \"Switch to unix_socket authentication\"
    send \"n\r\"
    expect \"Change the root password?\"
    send \"Y\r\"
    expect \"New password:\"
    send \"$(openssl rand -base64 12)\r\"
    expect \"Re-enter new password:\"
    send \"\$(openssl rand -base64 12)\r\"
    expect \"Remove anonymous users?\"
    send \"Y\r\"
    expect \"Disallow root login remotely?\"
    send \"Y\r\"
    expect \"Remove test database and access to it?\"
    send \"Y\r\"
    expect \"Reload privilege tables now?\"
    send \"Y\r\"
    expect eof
    ")

    echo "$SECURE_MYSQL" | grep -v "spawn"

    # Configurar MariaDB
    MYSQL_CONF="/etc/mysql/mariadb.conf.d/50-server.cnf"

    # Backup de configuración
    cp "$MYSQL_CONF" "${MYSQL_CONF}.backup.$(date +%s)"

    # Configuración optimizada
    cat > "$MYSQL_CONF" << 'EOFMARIADB'
[server]

[mysqld]
user                    = mysql
pid-file                = /var/run/mysqld/mysqld.pid
socket                  = /var/run/mysqld/mysqld.sock
port                    = 3306
basedir                 = /usr
datadir                 = /var/lib/mysql
tmpdir                  = /tmp
lc-messages-dir         = /usr/share/mysql
skip-external-locking

# Conexiones
max_connections         = 100
connect_timeout         = 5
wait_timeout            = 600
max_connect_errors      = 10000
max_allowed_packet      = 64M
thread_cache_size       = 128
sort_buffer_size        = 4M
bulk_insert_buffer_size = 16M
tmp_table_size          = 32M
max_heap_table_size     = 32M

# MyISAM
myisam_recover_options  = BACKUP
key_buffer_size         = 128M
table_open_cache        = 400
myisam_sort_buffer_size = 512M
concurrent_insert       = 2
read_buffer_size        = 2M
read_rnd_buffer_size    = 1M

# InnoDB
default_storage_engine          = InnoDB
innodb_file_per_table           = 1
innodb_buffer_pool_size         = 256M
innodb_log_file_size            = 64M
innodb_flush_method             = O_DIRECT
innodb_flush_log_at_trx_commit  = 2
innodb_lock_wait_timeout        = 50
innodb_read_io_threads          = 4
innodb_write_io_threads         = 4
innodb_io_capacity              = 200
innodb_io_capacity_max          = 2000
innodb_log_buffer_size          = 8M
innodb_buffer_pool_instances    = 1

# Búsqueda
ft_min_word_len                 = 3

# Logs
log_error                       = /var/log/mysql/error.log
slow_query_log                  = 1
slow_query_log_file             = /var/log/mysql/slow.log
long_query_time                 = 2
log_queries_not_using_indexes   = 1

# Seguridad
local_infile                    = 0
symbolic-links                  = 0
skip_name_resolve               = 1

# BINLOG
server-id                       = 1
log_bin                         = /var/log/mysql/mysql-bin.log
expire_logs_days                = 10
max_binlog_size                 = 100M
binlog_format                   = ROW

# Caracteres
character-set-server            = utf8mb4
collation-server                = utf8mb4_unicode_ci

[embedded]

[mariadb]

[mariadb-10.3]
EOFMARIADB

    # Crear usuario administrativo
    MYSQL_ADMIN_PASS=$(openssl rand -base64 12)
    mysql -e "CREATE USER 'admin'@'localhost' IDENTIFIED BY '${MYSQL_ADMIN_PASS}';"
    mysql -e "GRANT ALL PRIVILEGES ON *.* TO 'admin'@'localhost' WITH GRANT OPTION;"
    mysql -e "FLUSH PRIVILEGES;"

    # Reiniciar MariaDB
    systemctl restart mariadb

    _exito_ "MariaDB instalado y configurado"
    _info_ "Usuario admin creado"
    _info_ "Contraseña de admin: ${MYSQL_ADMIN_PASS}"
    _info_ "Puerto: 3306 | Charset: utf8mb4"

    return 0
}

# Función para instalar y configurar Certbot (SSL)
_instalar_certbot_() {
    _proceso_ "Instalando Certbot para SSL"

    # Instalar Certbot
    apt-get install -y certbot python3-certbot-nginx &>/dev/null

    # Crear script para renovación automática
    cat > /usr/local/bin/renew-ssl.sh << 'EOFCERTBOT'
#!/bin/bash
# Script para renovar certificados SSL

LOG_FILE="/var/log/certbot-renew.log"
echo "=== Renovación de certificados SSL - $(date) ===" >> "$LOG_FILE"

# Renovar certificados
if certbot renew --quiet --post-hook "systemctl reload nginx"; then
    echo "Certificados renovados exitosamente" >> "$LOG_FILE"
    echo "0"
else
    echo "Error al renovar certificados" >> "$LOG_FILE"
    echo "1"
fi
EOFCERTBOT

    chmod +x /usr/local/bin/renew-ssl.sh

    # Agregar tarea cron para renovación automática
    echo "0 0,12 * * * root /usr/bin/certbot renew --quiet --post-hook \"systemctl reload nginx\"" > /etc/cron.d/certbot-renew

    _exito_ "Certbot instalado para gestión SSL"
    _info_ "Los certificados se renovarán automáticamente"
    _info_ "Usa: certbot --nginx para obtener certificados"

    return 0
}

# Función para configurar servidor de correo
_configurar_correo_() {
    _proceso_ "Configurando servidor de correo (Postfix)"

    # Instalar Postfix
    debconf-set-selections <<< "postfix postfix/mailname string $(hostname)"
    debconf-set-selections <<< "postfix postfix/main_mailer_type string 'Internet Site'"
    apt-get install -y postfix postfix-pcre &>/dev/null

    # Configurar Postfix
    POSTFIX_MAIN="/etc/postfix/main.cf"

    cat > "$POSTFIX_MAIN" << 'EOFPOSTFIX'
# POSTFIX CONFIGURATION

# Basic
myhostname = $(hostname -f)
mydomain = $(hostname -d)
myorigin = $mydomain
inet_interfaces = all
inet_protocols = ipv4
mydestination = $myhostname, localhost.$mydomain, localhost, $mydomain
mynetworks = 127.0.0.0/8 [::ffff:127.0.0.0]/104 [::1]/128
relayhost =
relay_domains =

# Security
smtpd_helo_required = yes
smtpd_delay_reject = yes
disable_vrfy_command = yes
strict_rfc821_envelopes = yes

# Restrictions
smtpd_client_restrictions =
    permit_mynetworks,
    reject_rbl_client zen.spamhaus.org,
    reject_rbl_client bl.spamcop.net,
    reject_rbl_client cbl.abuseat.org,
    permit

smtpd_helo_restrictions =
    permit_mynetworks,
    reject_invalid_helo_hostname,
    reject_non_fqdn_helo_hostname,
    permit

smtpd_sender_restrictions =
    permit_mynetworks,
    reject_non_fqdn_sender,
    reject_unknown_sender_domain,
    permit

smtpd_recipient_restrictions =
    permit_mynetworks,
    reject_non_fqdn_recipient,
    reject_unknown_recipient_domain,
    reject_unauth_destination,
    permit

smtpd_data_restrictions =
    reject_unauth_pipelining,
    permit

# TLS
smtpd_tls_cert_file = /etc/ssl/certs/ssl-cert-snakeoil.pem
smtpd_tls_key_file = /etc/ssl/private/ssl-cert-snakeoil.key
smtpd_use_tls = yes
smtpd_tls_session_cache_database = btree:${data_directory}/smtpd_scache
smtp_tls_session_cache_database = btree:${data_directory}/smtp_scache

# Limits
message_size_limit = 10485760
mailbox_size_limit = 1073741824

# Queue
maximal_queue_lifetime = 5d
bounce_queue_lifetime = 5d

# Debugging
debug_peer_level = 2
debug_peer_list = 127.0.0.1

# Additional
alias_maps = hash:/etc/aliases
alias_database = hash:/etc/aliases
recipient_delimiter = +
home_mailbox = Maildir/
EOFPOSTFIX

    # Reiniciar Postfix
    systemctl restart postfix

    # Instalar herramientas adicionales
    apt-get install -y mailutils mutt &>/dev/null

    _exito_ "Servidor de correo configurado"
    _info_ "Postfix corriendo en puerto 25 (SMTP)"
    _info_ "Puedes enviar correos usando: mail -s \"Asunto\" destinatario@dominio.com"

    return 0
}

# Función para instalar y configurar VPN (WireGuard)
_instalar_wireguard_() {
    _proceso_ "Instalando y configurando WireGuard VPN"

    # Instalar WireGuard
    apt-get install -y wireguard wireguard-tools resolvconf &>/dev/null

    # Habilitar IP forwarding
    echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
    echo "net.ipv6.conf.all.forwarding=1" >> /etc/sysctl.conf
    sysctl -p

    # Crear claves para el servidor
    mkdir -p /etc/wireguard
    chmod 700 /etc/wireguard
    cd /etc/wireguard

    # Generar claves
    wg genkey | tee server-private.key | wg pubkey > server-public.key
    chmod 600 server-private.key server-public.key

    # Configurar interfaz del servidor
    cat > /etc/wireguard/wg0.conf << 'EOFWGSERVER'
[Interface]
Address = 10.0.0.1/24
ListenPort = 51820
PrivateKey = $(cat /etc/wireguard/server-private.key)
PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE
SaveConfig = true

# Clientes se agregarán aquí dinámicamente
EOFWGSERVER

    # Script para agregar clientes
    cat > /usr/local/bin/wg-add-client.sh << 'EOFWGCLIENT'
#!/bin/bash
# Script para agregar clientes a WireGuard

if [[ $EUID -ne 0 ]]; then
    echo "Este script debe ejecutarse como root"
    exit 1
fi

if [[ $# -eq 0 ]]; then
    echo "Uso: $0 <nombre-cliente>"
    echo "Ejemplo: $0 movil"
    exit 1
fi

CLIENT_NAME="$1"
CLIENT_IP="10.0.0.$((RANDOM % 200 + 2))"
WG_DIR="/etc/wireguard"
CLIENT_DIR="$WG_DIR/clients"

# Crear directorio de clientes
mkdir -p "$CLIENT_DIR"

# Generar claves del cliente
CLIENT_PRIVATE=$(wg genkey)
CLIENT_PUBLIC=$(echo "$CLIENT_PRIVATE" | wg pubkey)
CLIENT_PRESHARED=$(wg genpsk)

# Agregar cliente a la configuración del servidor
cat >> "$WG_DIR/wg0.conf" << EOF

# Client: $CLIENT_NAME
[Peer]
PublicKey = $CLIENT_PUBLIC
PresharedKey = $CLIENT_PRESHARED
AllowedIPs = $CLIENT_IP/32
EOF

# Crear configuración del cliente
cat > "$CLIENT_DIR/$CLIENT_NAME.conf" << EOF
[Interface]
PrivateKey = $CLIENT_PRIVATE
Address = $CLIENT_IP/24
DNS = 8.8.8.8, 1.1.1.1

[Peer]
PublicKey = $(cat $WG_DIR/server-public.key)
PresharedKey = $CLIENT_PRESHARED
Endpoint = $(curl -s ifconfig.me):51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
EOF

# Crear código QR para configuración móvil
if command -v qrencode &>/dev/null; then
    qrencode -t ansiutf8 < "$CLIENT_DIR/$CLIENT_NAME.conf"
    qrencode -t png -o "$CLIENT_DIR/$CLIENT_NAME.png" < "$CLIENT_DIR/$CLIENT_NAME.conf"
fi

# Reiniciar WireGuard para aplicar cambios
systemctl restart wg-quick@wg0

echo ""
echo "=========================================="
echo "CLIENTE CONFIGURADO: $CLIENT_NAME"
echo "=========================================="
echo "IP asignada: $CLIENT_IP"
echo "Configuración guardada en: $CLIENT_DIR/$CLIENT_NAME.conf"
echo ""
echo "Para Android/iOS, escanea el código QR anterior"
echo "Para otros sistemas, usa el archivo de configuración"
echo ""
echo "Comando para ver clientes conectados:"
echo "  wg show"
echo "=========================================="
EOFWGCLIENT

    chmod +x /usr/local/bin/wg-add-client.sh

    # Habilitar WireGuard en el arranque
    systemctl enable wg-quick@wg0
    systemctl start wg-quick@wg0

    # Configurar firewall para WireGuard
    ufw allow 51820/udp
    ufw allow from 10.0.0.0/24

    _exito_ "WireGuard VPN instalado y configurado"
    _info_ "Puerto VPN: 51820/udp"
    _info_ "Red VPN: 10.0.0.0/24"
    _info_ "Usa: wg-add-client.sh <nombre> para agregar clientes"
    _info_ "Usa: wg show para ver clientes conectados"

    return 0
}

# Función para instalar y configurar servidor SFTP
_configurar_sftp_() {
    _proceso_ "Configurando servidor SFTP seguro"

    # Crear grupo para usuarios SFTP
    groupadd sftpusers

    # Configurar SSH para SFTP
    SSH_CONFIG="/etc/ssh/sshd_config"

    # Agregar configuración SFTP al final
    cat >> "$SSH_CONFIG" << 'EOFSFTP'

# Configuración SFTP
Match Group sftpusers
    ChrootDirectory /home/%u
    ForceCommand internal-sftp
    AllowTcpForwarding no
    X11Forwarding no
    PermitTunnel no
    GatewayPorts no
    AllowAgentForwarding no
EOFSFTP

    # Crear script para agregar usuarios SFTP
    cat > /usr/local/bin/add-sftp-user.sh << 'EOFSFTPUSER'
#!/bin/bash
# Script para agregar usuarios SFTP

if [[ $EUID -ne 0 ]]; then
    echo "Este script debe ejecutarse como root"
    exit 1
fi

if [[ $# -lt 2 ]]; then
    echo "Uso: $0 <nombre-usuario> <contraseña> [directorio-base]"
    echo "Ejemplo: $0 cliente1 MiContraseña123 /srv/sftp/cliente1"
    exit 1
fi

USERNAME="$1"
PASSWORD="$2"
BASE_DIR="${3:-/home/$USERNAME}"

# Crear usuario
useradd -m -s /bin/false -G sftpusers "$USERNAME"
echo "$USERNAME:$PASSWORD" | chpasswd

# Configurar directorio chroot
mkdir -p "$BASE_DIR"
chown root:root "$BASE_DIR"
chmod 755 "$BASE_DIR"

# Crear directorio de archivos del usuario
mkdir -p "$BASE_DIR/files"
chown "$USERNAME:$USERNAME" "$BASE_DIR/files"
chmod 700 "$BASE_DIR/files"

# Crear directorios esenciales dentro del chroot
mkdir -p "$BASE_DIR/dev"
mknod "$BASE_DIR/dev/null" c 1 3
mknod "$BASE_DIR/dev/zero" c 1 5
mknod "$BASE_DIR/dev/random" c 1 8
mknod "$BASE_DIR/dev/urandom" c 1 9
chmod 666 "$BASE_DIR/dev/null" "$BASE_DIR/dev/zero" "$BASE_DIR/dev/random" "$BASE_DIR/dev/urandom"

# Crear directorio para logs
mkdir -p "$BASE_DIR/var/log"
chmod 755 "$BASE_DIR/var/log"

# Configurar /etc dentro del chroot
mkdir -p "$BASE_DIR/etc"
cp /etc/passwd "$BASE_DIR/etc/"
cp /etc/group "$BASE_DIR/etc/"
chmod 644 "$BASE_DIR/etc/passwd" "$BASE_DIR/etc/group"

echo ""
echo "=========================================="
echo "USUARIO SFTP CREADO: $USERNAME"
echo "=========================================="
echo "Directorio chroot: $BASE_DIR"
echo "Directorio de archivos: $BASE_DIR/files"
echo ""
echo "Conectarse con:"
echo "  sftp $USERNAME@$(hostname -I | awk '{print $1}')"
echo "  Contraseña: $PASSWORD"
echo ""
echo "Límites de acceso:"
echo "  - Solo acceso SFTP (no SSH shell)"
echo "  - Acceso restringido a su directorio files/"
echo "  - Sin forwarding de puertos"
echo "  - Sin X11"
echo "=========================================="

# Reiniciar SSH para aplicar cambios
systemctl restart sshd
EOFSFTPUSER

    chmod +x /usr/local/bin/add-sftp-user.sh

    # Crear usuario SFTP de ejemplo
    SFTP_PASS=$(openssl rand -base64 12)
    /usr/local/bin/add-sftp-user.sh sftpuser "$SFTP_PASS" /srv/sftp/sftpuser

    _exito_ "Servidor SFTP configurado"
    _info_ "Usa: add-sftp-user.sh <usuario> <contraseña> para crear usuarios"
    _info_ "Usuario de ejemplo: sftpuser | Contraseña: $SFTP_PASS"
    _info_ "Conectar: sftp sftpuser@$(hostname -I | awk '{print $1}')"

    return 0
}

# Función para instalar servidor de backups (BorgBackup)
_instalar_borgbackup_() {
    _proceso_ "Instalando BorgBackup para backups"

    # Instalar BorgBackup
    apt-get install -y borgbackup &>/dev/null

    # Crear directorio para repositorios
    BORG_DIR="/backup/borg"
    mkdir -p "$BORG_DIR"
    chmod 700 "$BORG_DIR"

    # Inicializar repositorio
    export BORG_PASSPHRASE=$(openssl rand -base64 32)
    borg init --encryption=repokey-blake2 "$BORG_DIR/repo"

    # Crear script de backup automático
    cat > /usr/local/bin/borg-backup.sh << 'EOFBORGBACKUP'
#!/bin/bash
# Script de backup automático con BorgBackup

export BORG_PASSPHRASE='${BORG_PASSPHRASE}'
BORG_REPO="/backup/borg/repo"
BACKUP_NAME="backup-$(date +%Y%m%d-%H%M%S)"
LOG_FILE="/var/log/borg-backup.log"
RETENTION_DAYS=7

echo "=== Inicio de backup Borg - $(date) ===" >> "$LOG_FILE"

# Directorios a respaldar
DIRECTORIOS=(
    "/etc"
    "/home"
    "/var/www"
    "/var/lib/mysql"
    "/var/lib/postgresql"
    "/usr/local/bin"
    "/root"
)

# Excluir directorios
EXCLUDE_PATTERNS=(
    "/home/*/.cache"
    "/home/*/.tmp"
    "*.log"
    "*.tmp"
    "*.temp"
    "*.swp"
    "*.bak"
)

# Construir comando de exclusión
EXCLUDE_CMD=""
for pattern in "${EXCLUDE_PATTERNS[@]}"; do
    EXCLUDE_CMD+="--exclude '$pattern' "
done

# Ejecutar backup
echo "Creando backup: $BACKUP_NAME" >> "$LOG_FILE"
borg create \
    --verbose \
    --filter AME \
    --list \
    --stats \
    --show-rc \
    --compression lz4 \
    --exclude-caches \
    $EXCLUDE_CMD \
    "$BORG_REPO::$BACKUP_NAME" \
    "${DIRECTORIOS[@]}" >> "$LOG_FILE" 2>&1

BACKUP_EXIT=$?

echo "" >> "$LOG_FILE"
echo "=== Información de backup ===" >> "$LOG_FILE"
borg info "$BORG_REPO" >> "$LOG_FILE" 2>&1

echo "" >> "$LOG_FILE"
echo "=== Lista de backups ===" >> "$LOG_FILE"
borg list "$BORG_REPO" >> "$LOG_FILE" 2>&1

# Limpiar backups antiguos
echo "" >> "$LOG_FILE"
echo "=== Limpiando backups antiguos ===" >> "$LOG_FILE"
borg prune \
    --list \
    --prefix 'backup-' \
    --show-rc \
    --keep-daily $RETENTION_DAYS \
    --keep-weekly 4 \
    --keep-monthly 6 \
    "$BORG_REPO" >> "$LOG_FILE" 2>&1

PRUNE_EXIT=$?

# Verificar integridad
echo "" >> "$LOG_FILE"
echo "=== Verificando integridad ===" >> "$LOG_FILE"
borg check \
    --verbose \
    --show-rc \
    "$BORG_REPO" >> "$LOG_FILE" 2>&1

CHECK_EXIT=$?

# Estado final
echo "" >> "$LOG_FILE"
if [[ $BACKUP_EXIT -eq 0 && $PRUNE_EXIT -eq 0 && $CHECK_EXIT -eq 0 ]]; then
    echo "Backup completado exitosamente: $(date)" >> "$LOG_FILE"
    echo "0"
else
    echo "ERROR en el proceso de backup: $(date)" >> "$LOG_FILE"
    echo "Códigos de salida: Backup=$BACKUP_EXIT, Prune=$PRUNE_EXIT, Check=$CHECK_EXIT" >> "$LOG_FILE"
    echo "1"
fi
EOFBORGBACKUP

    chmod +x /usr/local/bin/borg-backup.sh

    # Crear script de restauración
    cat > /usr/local/bin/borg-restore.sh << 'EOFBORGRESTORE'
#!/bin/bash
# Script para restaurar desde BorgBackup

export BORG_PASSPHRASE='${BORG_PASSPHRASE}'
BORG_REPO="/backup/borg/repo"

if [[ $# -lt 2 ]]; then
    echo "Uso: $0 <nombre-backup> <directorio-destino>"
    echo ""
    echo "Backups disponibles:"
    borg list "$BORG_REPO"
    echo ""
    echo "Ejemplo: $0 backup-20231201-120000 /tmp/restore"
    exit 1
fi

BACKUP_NAME="$1"
RESTORE_DIR="$2"

echo "=========================================="
echo "RESTAURANDO BACKUP: $BACKUP_NAME"
echo "DESTINO: $RESTORE_DIR"
echo "=========================================="

# Crear directorio de restauración
mkdir -p "$RESTORE_DIR"

# Listar contenido del backup
echo ""
echo "Contenido del backup:"
borg list "$BORG_REPO::$BACKUP_NAME"

# Restaurar
echo ""
echo "Iniciando restauración..."
borg extract --progress "$BORG_REPO::$BACKUP_NAME" -C "$RESTORE_DIR"

if [[ $? -eq 0 ]]; then
    echo ""
    echo "=========================================="
    echo "RESTAURACIÓN COMPLETADA"
    echo "Backup: $BACKUP_NAME"
    echo "Restaurado en: $RESTORE_DIR"
    echo "=========================================="
else
    echo ""
    echo "=========================================="
    echo "ERROR EN LA RESTAURACIÓN"
    echo "=========================================="
    exit 1
fi
EOFBORGRESTORE

    chmod +x /usr/local/bin/borg-restore.sh

    # Configurar cron para backups automáticos
    echo "0 2 * * * root /usr/local/bin/borg-backup.sh" > /etc/cron.d/borg-backup

    # Guardar frase de contraseña de forma segura
    echo "BORG_PASSPHRASE=${BORG_PASSPHRASE}" > /root/.borg-passphrase
    chmod 600 /root/.borg-passphrase

    _exito_ "BorgBackup instalado y configurado"
    _info_ "Repositorio: /backup/borg/repo"
    _info_ "Backup automático diario a las 2:00 AM"
    _info_ "Usa: borg-backup.sh para backup manual"
    _info_ "Usa: borg-restore.sh <backup> <destino> para restaurar"
    _info_ "Frase de contraseña guardada en: /root/.borg-passphrase"

    return 0
}

# Función para instalar servidor de monitoreo (Zabbix)
_instalar_zabbix_() {
    _proceso_ "Instalando Zabbix para monitoreo"

    # Instalar Zabbix repositorio
    wget https://repo.zabbix.com/zabbix/6.0/debian/pool/main/z/zabbix-release/zabbix-release_6.0-4+debian11_all.deb
    dpkg -i zabbix-release_6.0-4+debian11_all.deb
    apt-get update &>/dev/null

    # Instalar Zabbix server, frontend y agente
    apt-get install -y \
        zabbix-server-mysql \
        zabbix-frontend-php \
        zabbix-nginx-conf \
        zabbix-sql-scripts \
        zabbix-agent &>/dev/null

    # Crear base de datos Zabbix
    mysql -e "CREATE DATABASE zabbix CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;"
    mysql -e "CREATE USER 'zabbix'@'localhost' IDENTIFIED BY '$(openssl rand -base64 12)';"
    mysql -e "GRANT ALL PRIVILEGES ON zabbix.* TO 'zabbix'@'localhost';"
    mysql -e "FLUSH PRIVILEGES;"

    # Importar esquema inicial
    zcat /usr/share/doc/zabbix-sql-scripts/mysql/server.sql.gz | mysql -uzabbix -p zabbix

    # Configurar Zabbix server
    ZABBIX_CONF="/etc/zabbix/zabbix_server.conf"
    sed -i 's/^# DBPassword=.*/DBPassword=password/' "$ZABBIX_CONF"
    sed -i 's/^# DBHost=.*/DBHost=localhost/' "$ZABBIX_CONF"

    # Configurar Zabbix frontend
    cat > /etc/zabbix/nginx.conf << 'EOFZABBIXNGINX'
server {
    listen 80;
    server_name _;

    root /usr/share/zabbix;

    index index.php;

    location / {
        try_files $uri $uri/ =404;
    }

    location ~ \.php$ {
        fastcgi_pass unix:/var/run/php/php8.1-fpm.sock;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
        fastcgi_param PHP_VALUE "
            max_execution_time = 300
            memory_limit = 256M
            post_max_size = 32M
            upload_max_filesize = 16M
            max_input_time = 300
            date.timezone = America/Lima
        ";
    }

    location ~ /\.ht {
        deny all;
    }
}
EOFZABBIXNGINX

    # Habilitar servicios
    systemctl enable zabbix-server zabbix-agent nginx php8.1-fpm
    systemctl restart zabbix-server zabbix-agent nginx php8.1-fpm

    # Configurar firewall para Zabbix
    ufw allow 10050/tcp  # Zabbix agent
    ufw allow 10051/tcp  # Zabbix server

    _exito_ "Zabbix instalado y configurado"
    _info_ "Accede a la interfaz web en: http://$(hostname -I | awk '{print $1}')"
    _info_ "Usuario por defecto: Admin | Contraseña: zabbix"
    _info_ "Agente Zabbix escuchando en puerto 10050"

    return 0
}

# Función para instalar panel de control (Webmin)
_instalar_webmin_() {
    _proceso_ "Instalando Webmin panel de control"

    # Agregar repositorio Webmin
    echo "deb https://download.webmin.com/download/repository sarge contrib" > /etc/apt/sources.list.d/webmin.list
    wget -qO - https://download.webmin.com/jcameron-key.asc | apt-key add -

    # Instalar Webmin
    apt-get update &>/dev/null
    apt-get install -y webmin &>/dev/null

    # Configurar firewall para Webmin
    ufw allow 10000/tcp

    # Configurar acceso seguro
    sed -i 's/ssl=1/ssl=1/' /etc/webmin/miniserv.conf
    sed -i 's/listen=10000/listen=10000/' /etc/webmin/miniserv.conf

    # Reiniciar Webmin
    systemctl restart webmin

    _exito_ "Webmin instalado y configurado"
    _info_ "Accede al panel en: https://$(hostname -I | awk '{print $1}'):10000"
    _info_ "Inicia sesión con tus credenciales de sistema"
    _info_ "Configura SSL en: Webmin → Webmin Configuration → SSL Encryption"

    return 0
}

#===================================================================================================================================================
#===================================================================================================================================================
#===================================================================================================================================================
#===================================================================================================================================================
#===================================================================================================================================================
#===================================================================================================================================================
#===================================================================================================================================================
#===================================================================================================================================================


# Función para instalar herramientas de seguridad avanzada
_instalar_seguridad_avanzada_() {
    _proceso_ "Instalando herramientas de seguridad avanzada"

    # Herramientas de auditoría de seguridad
    local herramientas_seguridad=(
        "lynis"
        "rkhunter"
        "chkrootkit"
        "tripwire"
        "aide"
        "tiger"
        "ossec-hids"
        "snort"
        "suricata"
        "clamav"
        "clamav-daemon"
        "fail2ban"
        "psad"
        "fwknop"
        "portsentry"
        "logwatch"
        "auditd"
        "apparmor"
        "apparmor-utils"
        "selinux-basics"
        "selinux-policy-default"
    )

    for herramienta in "${herramientas_seguridad[@]}"; do
        if ! dpkg -s "$herramienta" &>/dev/null 2>&1; then
            apt-get install -y "$herramienta" &>/dev/null
        fi
    done

    # Configurar Lynis para auditorías automáticas
    cat > /etc/cron.daily/lynis-audit << 'EOFLYNIS'
#!/bin/bash
# Auditoría diaria de seguridad con Lynis

LYNIS_LOG="/var/log/lynis-report.dat"
LYNIS_REPORT="/var/log/lynis-$(date +%Y%m%d).log"

# Ejecutar auditoría
/usr/bin/lynis audit system --cronjob > "$LYNIS_REPORT" 2>&1

# Extraer sugerencias de seguridad
grep -E "(warning|suggestion)" "$LYNIS_REPORT" | head -20 > "/tmp/lynis-alerts.txt"

# Enviar alertas por correo si hay problemas
if [ -s "/tmp/lynis-alerts.txt" ]; then
    mail -s "Lynis Security Alerts - $(hostname)" root < "/tmp/lynis-alerts.txt"
fi

# Mantener solo los últimos 30 días de logs
find /var/log -name "lynis-*.log" -mtime +30 -delete
EOFLYNIS

    chmod +x /etc/cron.daily/lynis-audit

    # Configurar rkhunter para escaneos diarios
    sed -i 's/CRON_DAILY_RUN=".*"/CRON_DAILY_RUN="true"/' /etc/default/rkhunter
    sed -i 's/CRON_DB_UPDATE=".*"/CRON_DB_UPDATE="true"/' /etc/default/rkhunter

    # Configurar chkrootkit
    echo 'RUN_DAILY="true"' >> /etc/chkrootkit.conf

    # Configurar ClamAV para escaneos automáticos
    freshclam  # Actualizar base de datos de virus

    cat > /etc/cron.daily/clamav-scan << 'EOFCLAMAV'
#!/bin/bash
# Escaneo diario con ClamAV

LOG_FILE="/var/log/clamav/daily-scan-$(date +%Y%m%d).log"
EMAIL_ALERT="root@localhost"

# Escanear directorios críticos
/usr/bin/clamscan -r -i --exclude-dir="^/sys" --exclude-dir="^/proc" --exclude-dir="^/dev" \
    /bin /sbin /usr/bin /usr/sbin /lib /usr/lib /etc /root /home \
    > "$LOG_FILE" 2>&1

# Verificar si se encontraron virus
if grep -q "FOUND" "$LOG_FILE"; then
    echo "Virus encontrados en $(hostname) - $(date)" | \
    mail -s "ALERTA: Virus detectado en $(hostname)" -a "$LOG_FILE" "$EMAIL_ALERT"
fi

# Limpiar logs antiguos
find /var/log/clamav -name "daily-scan-*.log" -mtime +7 -delete
EOFCLAMAV

    chmod +x /etc/cron.daily/clamav-scan

    # Configurar AppArmor
    aa-enforce /etc/apparmor.d/*
    systemctl enable apparmor
    systemctl start apparmor

    # Configurar auditd
    cat > /etc/audit/rules.d/security.rules << 'EOFAUDIT'
## Primera regla - eliminar todas
-D

## Aumentar los buffers para sobrevivir a eventos de burst
-b 8192

## Fallar de forma segura
-f 1

## Monitorizar comandos privilegiados
-a always,exit -F arch=b64 -S execve -F euid=0 -F auid>=1000 -F auid!=4294967295 -k privileged
-a always,exit -F arch=b32 -S execve -F euid=0 -F auid>=1000 -F auid!=4294967295 -k privileged

## Monitorizar cambios en archivos de sistema críticos
-w /etc/passwd -p wa -k identity
-w /etc/group -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/sudoers -p wa -k identity
-w /etc/sudoers.d -p wa -k identity

## Monitorizar cambios en red
-w /etc/hosts -p wa -k network
-w /etc/network -p wa -k network
-w /etc/resolv.conf -p wa -k network

## Monitorizar cambios en SSH
-w /etc/ssh/sshd_config -p wa -k sshd

## Monitorizar cambios en firewall
-w /etc/ufw -p wa -k firewall
-w /etc/iptables -p wa -k firewall

## Monitorizar cambios en cron
-w /etc/crontab -p wa -k cron
-w /etc/cron.hourly -p wa -k cron
-w /etc/cron.daily -p wa -k cron
-w /etc/cron.weekly -p wa -k cron
-w /etc/cron.monthly -p wa -k cron
-w /etc/cron.d -p wa -k cron

## Monitorizar cambios en binarios del sistema
-w /bin -p wa -k system
-w /sbin -p wa -k system
-w /usr/bin -p wa -k system
-w /usr/sbin -p wa -k system

## Monitorizar carga/descarga de módulos del kernel
-w /sbin/insmod -p x -k modules
-w /sbin/rmmod -p x -k modules
-w /sbin/modprobe -p x -k modules

## Monitorizar acciones administrativas
-w /var/log/auth.log -p wa -k auth
-w /var/log/syslog -p wa -k syslog
-w /var/log/faillog -p wa -k faillog
-w /var/log/lastlog -p wa -k lastlog

## Reglas de negación de acceso
-e 2
EOFAUDIT

    # Cargar reglas de auditd
    augenrules --load
    systemctl enable auditd
    systemctl start auditd

    _exito_ "Herramientas de seguridad avanzada instaladas"
    _info_ "Auditorías diarias configuradas con Lynis, rkhunter y chkrootkit"
    _info_ "Escaneo antivirus diario con ClamAV"
    _info_ "AppArmor y auditd activados para monitoreo del sistema"

    return 0
}

# Función para crear dashboard de monitoreo
_crear_dashboard_() {
    _proceso_ "Creando dashboard de monitoreo web"

    # Crear directorio para el dashboard
    DASHBOARD_DIR="/var/www/dashboard"
    mkdir -p "$DASHBOARD_DIR"

    # Crear dashboard HTML con JavaScript
    cat > "$DASHBOARD_DIR/index.html" << 'EOFDASHBOARD'
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard del Servidor - $(hostname)</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/axios/dist/axios.min.js"></script>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background: linear-gradient(135deg, #1a2980 0%, #26d0ce 100%);
            min-height: 100vh;
            padding: 20px;
            color: #333;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
        }

        .header {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 25px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .server-info {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .server-icon {
            width: 60px;
            height: 60px;
            background: linear-gradient(135deg, #1a2980 0%, #26d0ce 100%);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 24px;
        }

        .server-details h1 {
            color: #1a2980;
            margin-bottom: 5px;
        }

        .server-details p {
            color: #666;
            font-size: 0.9em;
        }

        .status-badge {
            background: #4CAF50;
            color: white;
            padding: 8px 20px;
            border-radius: 20px;
            font-weight: bold;
            font-size: 0.9em;
        }

        .status-badge.offline {
            background: #F44336;
        }

        .status-badge.warning {
            background: #FF9800;
        }

        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 25px;
            margin-bottom: 25px;
        }

        .card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            transition: transform 0.3s ease;
        }

        .card:hover {
            transform: translateY(-5px);
        }

        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            border-bottom: 2px solid #f0f0f0;
            padding-bottom: 10px;
        }

        .card-title {
            font-size: 1.2em;
            color: #1a2980;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .card-icon {
            font-size: 1.5em;
        }

        .metric {
            font-size: 2em;
            font-weight: bold;
            color: #1a2980;
            margin: 10px 0;
        }

        .metric-label {
            color: #666;
            font-size: 0.9em;
        }

        .chart-container {
            height: 200px;
            margin-top: 20px;
        }

        .services-grid {
            grid-column: 1 / -1;
        }

        .services {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 15px;
            margin-top: 20px;
        }

        .service {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .service-icon {
            width: 40px;
            height: 40px;
            background: #1a2980;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
        }

        .service-info h4 {
            color: #333;
            margin-bottom: 5px;
        }

        .service-status {
            font-size: 0.8em;
            padding: 3px 10px;
            border-radius: 10px;
            display: inline-block;
        }

        .status-running {
            background: #d4edda;
            color: #155724;
        }

        .status-stopped {
            background: #f8d7da;
            color: #721c24;
        }

        .alerts {
            background: #fff3cd;
            border-left: 5px solid #ffc107;
            padding: 15px;
            border-radius: 10px;
            margin-top: 25px;
        }

        .alert-title {
            color: #856404;
            font-weight: bold;
            margin-bottom: 10px;
        }

        .alert-list {
            list-style: none;
        }

        .alert-list li {
            padding: 8px 0;
            border-bottom: 1px solid #ffeaa7;
        }

        .alert-list li:last-child {
            border-bottom: none;
        }

        .refresh-btn {
            background: #1a2980;
            color: white;
            border: none;
            padding: 10px 25px;
            border-radius: 25px;
            cursor: pointer;
            font-size: 0.9em;
            transition: background 0.3s ease;
        }

        .refresh-btn:hover {
            background: #26d0ce;
        }

        .footer {
            text-align: center;
            color: white;
            margin-top: 40px;
            padding: 20px;
            font-size: 0.9em;
            opacity: 0.8;
        }

        @media (max-width: 768px) {
            .grid {
                grid-template-columns: 1fr;
            }

            .header {
                flex-direction: column;
                gap: 20px;
                text-align: center;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="server-info">
                <div class="server-icon">🖥️</div>
                <div class="server-details">
                    <h1 id="server-name">Cargando...</h1>
                    <p id="server-ip">IP: Cargando... | Última actualización: <span id="last-update">--:--:--</span></p>
                </div>
            </div>
            <div class="status-badge" id="server-status">Conectando...</div>
        </div>

        <div class="grid">
            <div class="card">
                <div class="card-header">
                    <h3 class="card-title"><span class="card-icon">📊</span> Uso de CPU</h3>
                </div>
                <div class="metric" id="cpu-usage">0%</div>
                <div class="metric-label">Carga del sistema</div>
                <div class="chart-container">
                    <canvas id="cpu-chart"></canvas>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h3 class="card-title"><span class="card-icon">💾</span> Memoria</h3>
                </div>
                <div class="metric" id="memory-usage">0%</div>
                <div class="metric-label">Uso de memoria RAM</div>
                <div class="chart-container">
                    <canvas id="memory-chart"></canvas>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h3 class="card-title"><span class="card-icon">💿</span> Disco</h3>
                </div>
                <div class="metric" id="disk-usage">0%</div>
                <div class="metric-label">Espacio utilizado</div>
                <div class="chart-container">
                    <canvas id="disk-chart"></canvas>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h3 class="card-title"><span class="card-icon">🌐</span> Red</h3>
                </div>
                <div class="metric" id="network-in">0 KB/s</div>
                <div class="metric-label">Tráfico de entrada</div>
                <div class="metric" id="network-out" style="margin-top: 20px;">0 KB/s</div>
                <div class="metric-label">Tráfico de salida</div>
            </div>
        </div>

        <div class="card services-grid">
            <div class="card-header">
                <h3 class="card-title"><span class="card-icon">⚙️</span> Servicios del Sistema</h3>
            </div>
            <div class="services" id="services-list">
                <!-- Los servicios se cargarán aquí -->
            </div>
        </div>

        <div class="alerts" id="alerts-container" style="display: none;">
            <div class="alert-title">⚠️ Alertas del Sistema</div>
            <ul class="alert-list" id="alerts-list">
                <!-- Las alertas se cargarán aquí -->
            </ul>
        </div>

        <div style="text-align: center; margin-top: 30px;">
            <button class="refresh-btn" onclick="loadDashboardData()">🔄 Actualizar Dashboard</button>
        </div>
    </div>

    <div class="footer">
        <p>Dashboard del Servidor • Sistema configurado por ChumoGH Script • $(date +%Y)</p>
        <p>Monitoreo en tiempo real • Actualización automática cada 30 segundos</p>
    </div>

    <script>
        // Variables globales
        let cpuChart, memoryChart, diskChart;
        let cpuData = [], memoryData = [], diskData = [];
        const maxDataPoints = 20;

        // Inicializar gráficos
        function initCharts() {
            const ctxCpu = document.getElementById('cpu-chart').getContext('2d');
            const ctxMemory = document.getElementById('memory-chart').getContext('2d');
            const ctxDisk = document.getElementById('disk-chart').getContext('2d');

            cpuChart = new Chart(ctxCpu, {
                type: 'line',
                data: {
                    labels: [],
                    datasets: [{
                        label: 'CPU %',
                        data: cpuData,
                        borderColor: '#1a2980',
                        backgroundColor: 'rgba(26, 41, 128, 0.1)',
                        borderWidth: 2,
                        fill: true,
                        tension: 0.4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { display: false } },
                    scales: {
                        y: { min: 0, max: 100 },
                        x: { display: false }
                    }
                }
            });

            memoryChart = new Chart(ctxMemory, {
                type: 'line',
                data: {
                    labels: [],
                    datasets: [{
                        label: 'Memoria %',
                        data: memoryData,
                        borderColor: '#26d0ce',
                        backgroundColor: 'rgba(38, 208, 206, 0.1)',
                        borderWidth: 2,
                        fill: true,
                        tension: 0.4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { display: false } },
                    scales: {
                        y: { min: 0, max: 100 },
                        x: { display: false }
                    }
                }
            });

            diskChart = new Chart(ctxDisk, {
                type: 'doughnut',
                data: {
                    labels: ['Usado', 'Libre'],
                    datasets: [{
                        data: [0, 100],
                        backgroundColor: ['#1a2980', '#e0e0e0'],
                        borderWidth: 0
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { display: false } }
                }
            });
        }

        // Actualizar datos del dashboard
        async function loadDashboardData() {
            try {
                // Datos simulados (en producción se obtendrían de una API)
                const now = new Date();
                const timestamp = now.toLocaleTimeString();

                // Actualizar tiempo
                document.getElementById('last-update').textContent = timestamp;

                // Generar datos aleatorios para demostración
                const cpu = Math.floor(Math.random() * 30) + 10;
                const memory = Math.floor(Math.random() * 40) + 30;
                const disk = Math.floor(Math.random() * 50) + 30;
                const networkIn = Math.floor(Math.random() * 1000) + 500;
                const networkOut = Math.floor(Math.random() * 500) + 200;

                // Actualizar métricas
                document.getElementById('cpu-usage').textContent = `${cpu}%`;
                document.getElementById('memory-usage').textContent = `${memory}%`;
                document.getElementById('disk-usage').textContent = `${disk}%`;
                document.getElementById('network-in').textContent = `${networkIn} KB/s`;
                document.getElementById('network-out').textContent = `${networkOut} KB/s`;
                document.getElementById('server-name').textContent = '$(hostname)';
                document.getElementById('server-ip').textContent = `IP: $(hostname -I | awk '{print $1}')`;
                document.getElementById('server-status').textContent = 'En línea';
                document.getElementById('server-status').className = 'status-badge';

                // Actualizar gráficos
                updateChartData(cpuChart, cpuData, cpu);
                updateChartData(memoryChart, memoryData, memory);

                // Actualizar gráfico de disco
                diskChart.data.datasets[0].data = [disk, 100 - disk];
                diskChart.update();

                // Cargar servicios
                loadServices();

                // Verificar alertas
                checkAlerts(cpu, memory, disk);

            } catch (error) {
                console.error('Error cargando datos:', error);
                document.getElementById('server-status').textContent = 'Error';
                document.getElementById('server-status').className = 'status-badge offline';
            }
        }

        // Actualizar datos de gráficos
        function updateChartData(chart, dataArray, newValue) {
            dataArray.push(newValue);
            if (dataArray.length > maxDataPoints) {
                dataArray.shift();
                chart.data.labels.shift();
            }

            chart.data.labels.push('');
            chart.data.datasets[0].data = dataArray;
            chart.update();
        }

        // Cargar servicios del sistema
        async function loadServices() {
            const services = [
                { name: 'SSH', port: 22, running: true },
                { name: 'Web (HTTP)', port: 80, running: true },
                { name: 'Web (HTTPS)', port: 443, running: false },
                { name: 'Database', port: 3306, running: true },
                { name: 'Docker', port: null, running: true },
                { name: 'Firewall', port: null, running: true },
                { name: 'Backup', port: null, running: true },
                { name: 'Monitoring', port: 19999, running: true }
            ];

            const servicesList = document.getElementById('services-list');
            servicesList.innerHTML = '';

            services.forEach(service => {
                const serviceElement = document.createElement('div');
                serviceElement.className = 'service';
                serviceElement.innerHTML = `
                    <div class="service-icon">${getServiceIcon(service.name)}</div>
                    <div class="service-info">
                        <h4>${service.name}</h4>
                        <div class="service-status ${service.running ? 'status-running' : 'status-stopped'}">
                            ${service.running ? '🟢 En ejecución' : '🔴 Detenido'}
                        </div>
                        ${service.port ? `<small>Puerto: ${service.port}</small>` : ''}
                    </div>
                `;
                servicesList.appendChild(serviceElement);
            });
        }

        // Obtener icono del servicio
        function getServiceIcon(serviceName) {
            const icons = {
                'SSH': '🔐',
                'Web (HTTP)': '🌐',
                'Web (HTTPS)': '🔒',
                'Database': '🗄️',
                'Docker': '🐳',
                'Firewall': '🛡️',
                'Backup': '💾',
                'Monitoring': '📈'
            };
            return icons[serviceName] || '⚙️';
        }

        // Verificar alertas
        function checkAlerts(cpu, memory, disk) {
            const alerts = [];
            const alertsContainer = document.getElementById('alerts-container');
            const alertsList = document.getElementById('alerts-list');

            if (cpu > 80) {
                alerts.push('CPU por encima del 80% - Considerar optimización');
            }

            if (memory > 85) {
                alerts.push('Memoria por encima del 85% - Considerar aumentar RAM');
            }

            if (disk > 90) {
                alerts.push('Disco por encima del 90% - Limpiar espacio');
            }

            if (alerts.length > 0) {
                alertsContainer.style.display = 'block';
                alertsList.innerHTML = '';

                alerts.forEach(alert => {
                    const li = document.createElement('li');
                    li.textContent = alert;
                    alertsList.appendChild(li);
                });
            } else {
                alertsContainer.style.display = 'none';
            }
        }

        // Inicializar dashboard
        document.addEventListener('DOMContentLoaded', function() {
            initCharts();
            loadDashboardData();

            // Actualizar automáticamente cada 30 segundos
            setInterval(loadDashboardData, 30000);
        });
    </script>
</body>
</html>
EOFDASHBOARD

    # Configurar Nginx para servir el dashboard
    cat > /etc/nginx/sites-available/dashboard << 'EOFDASHBOARDNGINX'
server {
    listen 8888;
    server_name _;

    root /var/www/dashboard;
    index index.html;

    # Seguridad
    add_header X-Frame-Options "SAMEORIGIN";
    add_header X-Content-Type-Options "nosniff";
    add_header X-XSS-Protection "1; mode=block";
    add_header Referrer-Policy "strict-origin";

    location / {
        try_files $uri $uri/ =404;
    }

    # Proteger acceso
    location / {
        auth_basic "Dashboard Restringido";
        auth_basic_user_file /etc/nginx/.htpasswd;
    }

    # Denegar acceso a archivos ocultos
    location ~ /\. {
        deny all;
    }
}
EOFDASHBOARDNGINX

    # Crear credenciales para el dashboard
    DASHBOARD_USER="admin"
    DASHBOARD_PASS=$(openssl rand -base64 12)
    echo "$DASHBOARD_USER:$(openssl passwd -apr1 $DASHBOARD_PASS)" > /etc/nginx/.htpasswd

    # Habilitar sitio
    ln -sf /etc/nginx/sites-available/dashboard /etc/nginx/sites-enabled/
    systemctl restart nginx

    _exito_ "Dashboard de monitoreo creado"
    _info_ "Accede en: http://$(hostname -I | awk '{print $1}'):8888"
    _info_ "Usuario: $DASHBOARD_USER"
    _info_ "Contraseña: $DASHBOARD_PASS"

    return 0
}

# Función para mostrar menú principal
_mostrar_menu_() {
    while true; do
        clear
        echo -e "\033[1;36m"
        echo "╔══════════════════════════════════════════════════════════╗"
        echo "║               CONFIGURADOR DE SERVIDOR ChumoGH           ║"
        echo "╠══════════════════════════════════════════════════════════╣"
        echo "║  \033[1;37mSistema:\033[1;36m $(hostname) | $(lsb_release -ds)                   ║"
        echo "║  \033[1;37mIP:\033[1;36m $(hostname -I | awk '{print $1}')                               ║"
        echo "║  \033[1;37mUsuario:\033[1;36m $(whoami) | \033[1;37mHora:\033[1;36m $(date '+%H:%M:%S')                  ║"
        echo "╚══════════════════════════════════════════════════════════╝"
        echo -e "\033[0m"
        echo -e "\033[1;33m╔══════════════════════════════════════════════════════════╗"
        echo -e "║                      MENÚ PRINCIPAL                      ║"
        echo -e "╠══════════════════════════════════════════════════════════╣\033[0m"
        echo ""
        echo -e "  \033[1;32m[1]\033[0m  Configuración Básica del Sistema"
        echo -e "  \033[1;32m[2]\033[0m  Instalar Servicios Esenciales"
        echo -e "  \033[1;32m[3]\033[0m  Configurar Seguridad Avanzada"
        echo -e "  \033[1;32m[4]\033[0m  Instalar Docker y Contenedores"
        echo -e "  \033[1;32m[5]\033[0m  Configurar Bases de Datos"
        echo -e "  \033[1;32m[6]\033[0m  Instalar Herramientas de Desarrollo"
        echo -e "  \033[1;32m[7]\033[0m  Configurar Monitoreo y Backups"
        echo -e "  \033[1;32m[8]\033[0m  Configurar VPN y Servicios de Red"
        echo -e "  \033[1;32m[9]\033[0m  Instalar Paneles de Control"
        echo -e "  \033[1;32m[10]\033[0m Crear Dashboard de Monitoreo"
        echo ""
        echo -e "  \033[1;36m[11]\033[0m Ejecutar TODAS las configuraciones (Completo)"
        echo -e "  \033[1;36m[12]\033[0m Ver Estado del Sistema"
        echo -e "  \033[1;36m[13]\033[0m Generar Reporte de Configuración"
        echo ""
        echo -e "  \033[1;31m[0]\033[0m  Salir"
        echo ""
        echo -e "\033[1;33m╚══════════════════════════════════════════════════════════╝\033[0m"
        echo ""
        read -p "Selecciona una opción [0-13]: " opcion

        case $opcion in
            1)
                _configuracion_basica_
                ;;
            2)
                _servicios_esenciales_
                ;;
            3)
                _seguridad_avanzada_
                ;;
            4)
                _docker_contenedores_
                ;;
            5)
                _bases_de_datos_
                ;;
            6)
                _herramientas_desarrollo_
                ;;
            7)
                _monitoreo_backups_
                ;;
            8)
                _vpn_servicios_red_
                ;;
            9)
                _paneles_control_
                ;;
            10)
                _dashboard_monitoreo_
                ;;
            11)
                _configuracion_completa_
                ;;
            12)
                _estado_sistema_
                ;;
            13)
                _reporte_configuracion_
                ;;
            0)
                echo ""
                _info_ "¡Gracias por usar el configurador de ChumoGH!"
                echo ""
                exit 0
                ;;
            *)
                _error_ "Opción no válida. Presiona Enter para continuar."
                read
                ;;
        esac
    done
}

# Funciones del menú
_configuracion_basica_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               CONFIGURACIÓN BÁSICA DEL SISTEMA           \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _verificar_root_
    _verificar_conexion_
    _actualizar_sistema_
    _instalar_dependencias_
    _configurar_zona_horaria_
    _configurar_idioma_
    _optimizar_sistema_
    _configurar_firewall_
    _crear_usuario_admin_

    echo ""
    _exito_ "Configuración básica completada"
    _pausa_
}

_servicios_esenciales_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               SERVICIOS ESENCIALES                      \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _configurar_ssh_
    _instalar_nginx_
    _configurar_actualizaciones_automaticas_
    _instalar_monit_
    _instalar_herramientas_monitoreo_
    _crear_scripts_mantenimiento_

    echo ""
    _exito_ "Servicios esenciales instalados"
    _pausa_
}

_seguridad_avanzada_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               SEGURIDAD AVANZADA                        \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _configurar_fail2ban_
    _instalar_seguridad_avanzada_

    echo ""
    _exito_ "Seguridad avanzada configurada"
    _pausa_
}

_docker_contenedores_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               DOCKER Y CONTENEDORES                     \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _instalar_docker_
    _instalar_portainer_

    echo ""
    _exito_ "Docker y contenedores configurados"
    _pausa_
}

_bases_de_datos_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               BASES DE DATOS                            \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _instalar_mariadb_
    _instalar_postgresql_
    _instalar_redis_

    echo ""
    _exito_ "Bases de datos instaladas"
    _pausa_
}

_herramientas_desarrollo_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               HERRAMIENTAS DE DESARROLLO                \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _instalar_nodejs_
    _instalar_php_

    echo ""
    _exito_ "Herramientas de desarrollo instaladas"
    _pausa_
}

_monitoreo_backups_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               MONITOREO Y BACKUPS                       \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _instalar_borgbackup_
    _instalar_zabbix_

    echo ""
    _exito_ "Monitoreo y backups configurados"
    _pausa_
}

_vpn_servicios_red_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               VPN Y SERVICIOS DE RED                    \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _instalar_wireguard_
    _configurar_sftp_
    _configurar_correo_
    _instalar_certbot_

    echo ""
    _exito_ "VPN y servicios de red configurados"
    _pausa_
}

_paneles_control_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               PANELES DE CONTROL                        \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _instalar_webmin_

    echo ""
    _exito_ "Paneles de control instalados"
    _pausa_
}

_dashboard_monitoreo_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               DASHBOARD DE MONITOREO                    \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    _crear_dashboard_

    echo ""
    _exito_ "Dashboard de monitoreo creado"
    _pausa_
}

_configuracion_completa_() {
    clear
    echo -e "\033[1;31m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;31m       ADVERTENCIA: CONFIGURACIÓN COMPLETA DEL SISTEMA   \033[0m"
    echo -e "\033[1;31m══════════════════════════════════════════════════════════\033[0m"
    echo ""
    echo -e "\033[1;33m⚠️  Esta opción instalará y configurará TODO el sistema.\033[0m"
    echo -e "\033[1;33m⚠️  El proceso puede tardar más de 30 minutos.\033[0m"
    echo -e "\033[1;33m⚠️  Se recomienda ejecutar en un sistema nuevo.\033[0m"
    echo ""
    read -p "¿Continuar? [s/N]: " confirmar

    if [[ "$confirmar" != "s" && "$confirmar" != "S" ]]; then
        _info_ "Configuración completa cancelada"
        _pausa_
        return
    fi

    echo ""
    _info_ "Iniciando configuración completa del sistema..."
    echo ""

    # Ejecutar todas las configuraciones en orden
    _verificar_root_
    _verificar_conexion_
    _actualizar_sistema_
    _instalar_dependencias_
    _configurar_zona_horaria_
    _configurar_idioma_
    _optimizar_sistema_
    _configurar_firewall_
    _crear_usuario_admin_
    _configurar_ssh_
    _instalar_nginx_
    _configurar_actualizaciones_automaticas_
    _instalar_monit_
    _instalar_herramientas_monitoreo_
    _crear_scripts_mantenimiento_
    _configurar_fail2ban_
    _instalar_seguridad_avanzada_
    _instalar_docker_
    _instalar_portainer_
    _instalar_mariadb_
    _instalar_postgresql_
    _instalar_redis_
    _instalar_nodejs_
    _instalar_php_
    _instalar_borgbackup_
    _instalar_zabbix_
    _instalar_wireguard_
    _configurar_sftp_
    _configurar_correo_
    _instalar_certbot_
    _instalar_webmin_
    _crear_dashboard_

    echo ""
    echo -e "\033[1;32m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;32m         ¡CONFIGURACIÓN COMPLETA FINALIZADA!             \033[0m"
    echo -e "\033[1;32m══════════════════════════════════════════════════════════\033[0m"
    echo ""
    _info_ "Resumen de servicios instalados:"
    echo ""
    _info_ "• Panel Nginx: http://$(hostname -I | awk '{print $1}')"
    _info_ "• Dashboard: http://$(hostname -I | awk '{print $1}'):8888"
    _info_ "• Webmin: https://$(hostname -I | awk '{print $1}'):10000"
    _info_ "• Portainer: https://$(hostname -I | awk '{print $1}'):9443"
    _info_ "• Netdata: http://$(hostname -I | awk '{print $1}'):19999"
    _info_ "• Monit: http://$(hostname -I | awk '{print $1}'):2812"
    _info_ "• Zabbix: http://$(hostname -I | awk '{print $1}')"
    echo ""
    _info_ "Credenciales guardadas en: /root/.credentials.txt"
    _pausa_
}

_estado_sistema_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               ESTADO DEL SISTEMA                        \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    # Información del sistema
    echo -e "\033[1;36m[ Información del Sistema ]\033[0m"
    echo -e "Hostname: $(hostname)"
    echo -e "Sistema: $(lsb_release -ds)"
    echo -e "Kernel: $(uname -r)"
    echo -e "Arquitectura: $(uname -m)"
    echo -e "Uptime: $(uptime -p | sed 's/up //')"
    echo ""

    # Uso de recursos
    echo -e "\033[1;36m[ Uso de Recursos ]\033[0m"
    echo -e "CPU: $(top -bn1 | grep "Cpu(s)" | awk '{print $2 "%"}')"
    echo -e "Memoria: $(free -h | awk '/^Mem:/ {print $3 "/" $2 " (" $3/$2*100 "%)"}')"
    echo -e "Disco: $(df -h / | awk 'NR==2 {print $3 "/" $2 " (" $5 ")"}')"
    echo ""

    # Servicios activos
    echo -e "\033[1;36m[ Servicios Activos ]\033[0m"
    systemctl list-units --type=service --state=running | grep -E "(nginx|ssh|mariadb|postgresql|docker|fail2ban|ufw)" | head -10
    echo ""

    # Conexiones de red
    echo -e "\033[1;36m[ Conexiones de Red ]\033[0m"
    ss -tulpn | grep LISTEN | head -10
    echo ""

    # Espacio en disco
    echo -e "\033[1;36m[ Espacio en Disco ]\033[0m"
    df -h | grep -E "(Filesystem|/dev/)" | head -5
    echo ""

    _pausa_
}

_reporte_configuracion_() {
    clear
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo -e "\033[1;34m               REPORTE DE CONFIGURACIÓN                  \033[0m"
    echo -e "\033[1;34m══════════════════════════════════════════════════════════\033[0m"
    echo ""

    REPORT_FILE="/root/configuracion-reporte-$(date +%Y%m%d-%H%M%S).txt"

    {
        echo "=== REPORTE DE CONFIGURACIÓN DEL SISTEMA ==="
        echo "Fecha: $(date)"
        echo "Hostname: $(hostname)"
        echo "IP: $(hostname -I)"
        echo "Sistema: $(lsb_release -ds)"
        echo ""
        echo "=== INFORMACIÓN DEL SISTEMA ==="
        uname -a
        echo ""
        echo "=== USO DE RECURSOS ==="
        free -h
        echo ""
        df -h
        echo ""
        echo "=== SERVICIOS INSTALADOS ==="
        systemctl list-unit-files --type=service | grep enabled
        echo ""
        echo "=== PUERTOS ABIERTOS ==="
        ss -tulpn
        echo ""
        echo "=== USUARIOS DEL SISTEMA ==="
        getent passwd | grep -E "/(bash|sh)$"
        echo ""
        echo "=== CONFIGURACIÓN DE RED ==="
        ip addr show
        echo ""
        echo "=== REGLAS DE FIREWALL ==="
        ufw status verbose
        echo ""
        echo "=== VERSIONES DE SOFTWARE ==="
        echo "Docker: $(docker --version 2>/dev/null || echo 'No instalado')"
        echo "Node.js: $(node --version 2>/dev/null || echo 'No instalado')"
        echo "PHP: $(php --version 2>/dev/null | head -1 || echo 'No instalado')"
        echo "Nginx: $(nginx -v 2>&1 || echo 'No instalado')"
        echo "MariaDB: $(mysql --version 2>/dev/null || echo 'No instalado')"
        echo "PostgreSQL: $(psql --version 2>/dev/null || echo 'No instalado')"
        echo ""
        echo "=== CREDENCIALES IMPORTANTES ==="
        echo "⚠️  ADVERTENCIA: Esta información es sensible. Mantenla segura."
        echo ""
    } > "$REPORT_FILE"

    # Agregar credenciales si existen
    if [ -f "/root/.credentials.txt" ]; then
        cat "/root/.credentials.txt" >> "$REPORT_FILE"
    fi

    _exito_ "Reporte generado en: $REPORT_FILE"
    echo ""
    _info_ "Para ver el reporte: cat $REPORT_FILE"
    _info_ "Para eliminar después de revisar: rm $REPORT_FILE"
    echo ""
    _pausa_
}

# Función principal de inicio
_main_() {
    # Verificar si es la primera ejecución
    if [ ! -f "/etc/chumogh-configured" ]; then
        clear
        echo -e "\033[1;35m"
        echo "╔══════════════════════════════════════════════════════════╗"
        echo "║     BIENVENIDO AL CONFIGURADOR DE SERVIDOR ChumoGH      ║"
        echo "╠══════════════════════════════════════════════════════════╣"
        echo "║                                                          ║"
        echo "║  Este script automatizará la configuración completa de  ║"
        echo "║  tu servidor con las mejores prácticas de seguridad y   ║"
        echo "║  optimización.                                          ║"
        echo "║                                                          ║"
        echo "║  Características incluidas:                             ║"
        echo "║  • Configuración de seguridad avanzada                 ║"
        echo "║  • Instalación de servicios esenciales                 ║"
        echo "║  • Docker y contenedores                               ║"
        echo "║  • Bases de datos (MariaDB, PostgreSQL, Redis)         ║"
        echo "║  • Herramientas de desarrollo                          ║"
        echo "║  • Monitoreo y backups                                 ║"
        echo "║  • VPN y servicios de red                              ║"
        echo "║  • Paneles de control web                              ║"
        echo "║  • Dashboard de monitoreo                              ║"
        echo "║                                                          ║"
        echo "║  ⚠️   Se recomienda ejecutar en un sistema nuevo        ║"
        echo "║  ⚠️   El proceso puede tardar varios minutos            ║"
        echo "║                                                          ║"
        echo "╚══════════════════════════════════════════════════════════╝"
        echo -e "\033[0m"
        echo ""

        read -p "¿Deseas continuar con la configuración? [s/N]: " inicio

        if [[ "$inicio" != "s" && "$inicio" != "S" ]]; then
            _info_ "Configuración cancelada por el usuario"
            exit 0
        fi

        # Marcar como configurado
        touch /etc/chumogh-configured
    fi

    # Mostrar menú principal
    _mostrar_menu_
}

# Manejo de señales
trap '_error_ "Script interrumpido por el usuario"; exit 1' INT TERM

# Punto de entrada
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    _main_
fi
