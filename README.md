# Web Lab 4 — Pruebas de monitorización en Apache / Autor: José Antonio Santiago Cabrera

Repositorio del laboratorio de monitorización y rendimiento de Apache2 sobre Debian 12 (`mercurio.olimpo.test`) y BIND9 (`ns1.olimpo.test`), partiendo de la infraestructura segura HTTPS desplegada en el laboratorio anterior. Incluye la configuración del módulo `mod_status` (`/server-status`), el análisis de métricas de solicitudes, conexiones activas y consumo de recursos, la inspección de registros (`access.log` y `error.log`), la monitorización en tiempo real con `apachetop`, la automatización mediante `apache2-provision.sh` y las pruebas funcionales con Hurl[cite: 25, 28, 29].

## Documentación detallada (`doc/`)

| Documento | Contenido |
|---|---|
| [`doc/README.md`](doc/README.md) | Índice general de la memoria de prácticas y evidencias |
| [`doc/01-mod-status.md`](doc/01-mod-status.md) | Activación de `mod_status` y configuración segura de `/server-status` |
| [`doc/02-performance-metrics.md`](doc/02-performance-metrics.md) | Rendimiento de solicitudes (`awk`), conexiones activas (`ss`) y CPU/RAM (`top`) |
| [`doc/03-logs-and-apachetop.md`](doc/03-logs-and-apachetop.md) | Inspección de `access.log` / `error.log` (`tail`, `grep`) y tráfico vivo con `apachetop` |
| [`doc/04-hurl-tests.md`](doc/04-hurl-tests.md) | Batería de pruebas automatizadas (`weblab-4.hurl`) |
| [`doc/05-automation.md`](doc/05-automation.md) | Automatización completa en `apache2-provision.sh` |
| [`doc/06-final-deployment.md`](doc/06-final-deployment.md) | Validación limpia desde cero (`vagrant destroy -f` + `vagrant up`) |

## Arranque rápido

```powershell
vagrant validate
vagrant up
hurl --test --insecure weblab-4.hurl
```

---

## Índice de la guía de referencia (Examen)

1. [Topología, red y servicios base](#1-topología-red-y-servicios-base)
2. [Estructura del proyecto](#2-estructura-del-proyecto)
3. [Gestión de máquinas con Vagrant](#3-gestión-de-máquinas-con-vagrant)
4. [Módulo `mod_status` y página `/server-status`](#4-módulo-mod_status-y-página-server-status)
5. [Métricas clave de rendimiento y recursos](#5-métricas-clave-de-rendimiento-y-recursos)
6. [Supervisión y filtrado de registros (`access.log` y `error.log`)](#6-supervisión-y-filtrado-de-registros-accesslog-y-errorlog)
7. [Monitorización en tiempo real con `apachetop`](#7-monitorización-en-tiempo-real-con-apachetop)
8. [Validación automatizada con Hurl y navegador](#8-validación-automatizada-con-hurl-y-navegador)
9. [Automatización completa (`apache2-provision.sh`)](#9-automatización-completa-apache2-provisionsh)
10. [Diagnóstico rápido de errores](#10-diagnóstico-rápido-de-errores)
11. [Chuleta de comandos por máquina](#11-chuleta-de-comandos-por-máquina)

---

## 1. Topología, red y servicios base

El entorno consta de dos máquinas virtuales Debian 12 conectadas en red privada (`192.168.57.0/24`), heredando la configuración DNS y HTTPS de la práctica anterior[cite: 28]:

| Máquina Vagrant | Hostname | IP | Servicios | Función |
|---|---|---:|---|---|
| `dns` | `ns1.olimpo.test` | `192.168.57.10` | BIND9 (`named`) | Servidor DNS autoritativo de `olimpo.test` |
| `web` | `mercurio.olimpo.test` | `192.168.57.11` | Apache2 + UFW + `apachetop` | Servidor web HTTP/HTTPS y monitorización |

### Registros y puertos activos

* **DNS (`olimpo.test`):** `mercurio` (`A 192.168.57.11`), `apolo` (`CNAME mercurio`), `atenea` (`CNAME mercurio`).
* **Cortafuegos UFW:** puertos TCP `22` (SSH), `80` (redirección HTTP $\rightarrow$ HTTPS) y `443` (HTTPS con certificado autofirmado `*.olimpo.test`).
* **Rutas de registros de Apache en `mercurio`:**
  * Acceso Apolo: `/var/log/apache2/apolo.olimpo.test.access.log`
  * Errores Apolo: `/var/log/apache2/apolo.olimpo.test.error.log`
  * Acceso Atenea: `/var/log/apache2/atenea.olimpo.test.access.log`
  * Errores Atenea: `/var/log/apache2/atenea.olimpo.test.error.log`

---

## 2. Estructura del proyecto

```text
web-lab-4/
├── Vagrantfile
├── README.md
├── apache2-provision.sh
├── weblab-4.hurl
├── doc/
│   └── ...
└── files/
    ├── apolo.olimpo.test/
    ├── atenea.olimpo.test/
    ├── mercurio.olimpo.test/
    │   ├── apache2.conf
    │   ├── resolv.conf
    │   ├── olimpo.cnf
    │   ├── apolo.olimpo.test.conf
    │   ├── apolo.olimpo.test.ssl.conf
    │   ├── atenea.olimpo.test.conf
    │   └── atenea.olimpo.test.ssl.conf
    └── ns1.olimpo.test/
```

> **Regla crítica en Windows:** Guarda todos los archivos `.sh`, `.conf`, `.cnf` y `.hurl` en **UTF-8 con finales de línea LF** y verifica que las URLs estén en texto plano (`https://apolo.olimpo.test/`) y nunca formateadas como enlaces Markdown (`[url](url)`).

---

## 3. Gestión de máquinas con Vagrant

Desde PowerShell en la raíz del proyecto:

```powershell
vagrant validate          # Validar sintaxis del Vagrantfile
vagrant up                # Levantar y aprovisionar dns y web
vagrant status            # Consultar estado de las VMs
vagrant ssh dns           # Conectar por SSH a ns1.olimpo.test
vagrant ssh web           # Conectar por SSH a mercurio.olimpo.test
vagrant provision web     # Re-ejecutar solo el aprovisionamiento del servidor web
vagrant provision dns     # Re-ejecutar solo el aprovisionamiento del servidor DNS
vagrant destroy -f        # Eliminar máquinas virtuales para pruebas desde cero
```

---

## 4. Módulo `mod_status` y página `/server-status`

### 4.1. Activación del módulo

```bash
sudo a2enmod status
```

### 4.2. Configuración en el VirtualHost HTTPS (`files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf`)

Como `apolo.olimpo.test` redirige todas las peticiones del puerto `80` hacia HTTPS, `<Location "/server-status">` se incluye dentro de `<VirtualHost *:443>`, permitiendo acceso desde la propia máquina (`Require local`) y desde la red privada del host (`Require ip 192.168.57.0/24`)[cite: 29]:

```apache
<Location "/server-status">
    SetHandler server-status
    Require local
    Require ip 192.168.57.0/24
</Location>
```

### 4.3. Aplicar cambios y comprobar

```bash
sudo cp /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
sudo apache2ctl configtest
sudo systemctl restart apache2

# Formato legible por máquina (ideal para scripts y monitorización externa)
curl -k https://apolo.olimpo.test/server-status?auto

# Siguiendo la redirección automática desde HTTP (302 -> 200)
curl -kL http://apolo.olimpo.test/server-status?auto
```

---

## 5. Métricas clave de rendimiento y recursos

| Métrica | Qué detecta | Comando en `mercurio` |
|---|---|---|
| **Rendimiento de solicitudes** | Distribución de códigos de respuesta HTTP (`200`, `302`, `404`, `500`)[cite: 26] | `awk '{print $9}' /var/log/apache2/apolo.olimpo.test.access.log \| sort \| uniq -c \| sort -nr \| head -n 10` |
| **Tiempo de respuesta** | Duración de procesamiento de peticiones y estado de workers[cite: 26] | `curl -k https://apolo.olimpo.test/server-status?auto` |
| **Conexiones activas** | Número de sockets TCP establecidos simultáneamente en `80` y `443`[cite: 26, 27] | `ss -tan state established '( sport = :80 or dport = :80 or sport = :443 or dport = :443 )' \| tail -n +2 \| wc -l` |
| **Uso de CPU y memoria** | Consumo de recursos de los procesos hijos de Apache (`www-data`)[cite: 27] | `top -u www-data` (o `top -b -n 1 -u www-data`) |
| **Tasas de error (`4xx` / `5xx`)** | Fallos de cliente (rutas rotas/permisos) o caídas internas del servidor[cite: 27] | `grep -E " 5[0-9]{2} " /var/log/apache2/apolo.olimpo.test.access.log \| wc -l` |

---

## 6. Supervisión y filtrado de registros (`access.log` y `error.log`)

* **Monitorización en tiempo real de accesos:**
  ```bash
  tail -f /var/log/apache2/apolo.olimpo.test.access.log
  ```
* **Monitorización en tiempo real de errores:**
  ```bash
  tail -f /var/log/apache2/apolo.olimpo.test.error.log
  ```
* **Filtrar errores específicos (`5xx` y `4xx`):**
  ```bash
  grep -E " 5[0-9]{2} " /var/log/apache2/apolo.olimpo.test.access.log
  grep -E " 4[0-9]{2} " /var/log/apache2/apolo.olimpo.test.access.log
  ```
* **Detectar tráfico de rastreadores o bots:**
  ```bash
  grep -i "bot" /var/log/apache2/apolo.olimpo.test.access.log
  ```

---

## 7. Monitorización en tiempo real con `apachetop`

`apachetop` analiza dinámicamente un archivo de registro de Apache para mostrar peticiones por segundo, ancho de banda consumido y URLs más solicitadas[cite: 27]:

```bash
sudo apt-get update && sudo apt-get install -y apachetop
sudo apachetop -f /var/log/apache2/apolo.olimpo.test.access.log
```

---

## 8. Validación automatizada con Hurl y navegador

### 8.1. Ejecución de `weblab-4.hurl` en PowerShell (Windows)

```powershell
hurl --test --insecure weblab-4.hurl
```

### 8.2. Acceso desde navegador en Windows

1. Añadir resolución temporal en `C:\Windows\System32\drivers\etc\hosts` (como Administrador):
   ```powershell
   Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "`n192.168.57.11 apolo.olimpo.test atenea.olimpo.test"
   ```
2. Abrir `https://apolo.olimpo.test/server-status` y aceptar el aviso del certificado autofirmado.
3. Eliminar la línea temporal del archivo `hosts` al finalizar.

---

## 9. Automatización completa (`apache2-provision.sh`)

```bash
#
# Install UFW, SSL tools, and Apache monitoring utilities
#

apt-get update
apt-get install -y ufw openssl ssl-cert apachetop
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

#
# Enable Apache SSL and status modules
#

a2enmod ssl
a2enmod status

#
# Generate self-signed SSL certificate with SAN (*.olimpo.test) if not present
#

if [ ! -f /etc/ssl/certs/olimpo.test.crt ]; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/olimpo.test.key \
    -out /etc/ssl/certs/olimpo.test.crt \
    -config /vagrant/files/mercurio.olimpo.test/olimpo.cnf
fi

chown root:ssl-cert /etc/ssl/private/olimpo.test.key
chmod 640 /etc/ssl/private/olimpo.test.key
chown root:root /etc/ssl/certs/olimpo.test.crt
chmod 644 /etc/ssl/certs/olimpo.test.crt

#
# Copy Apache configuration files (HTTP redirects + HTTPS virtual hosts + server-status)
#

cp -v /vagrant/files/mercurio.olimpo.test/apache2.conf /etc/apache2/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf /etc/apache2/sites-available/

#
# Enable HTTP and HTTPS virtual hosts
#

a2ensite apolo.olimpo.test.conf apolo.olimpo.test.ssl.conf
a2ensite atenea.olimpo.test.conf atenea.olimpo.test.ssl.conf

#
# Test configuration and restart the service
#

apache2ctl configtest
systemctl restart apache2
```

---

## 10. Diagnóstico rápido de errores

| Síntoma / Error | Causa habitual | Solución inmediata |
|---|---|---|
| `403 Forbidden` al abrir `https://apolo.olimpo.test/server-status` desde Windows | Solo está configurado `Require local` (`127.0.0.1`), pero Windows entra desde `192.168.57.1` | Añadir `Require ip 192.168.57.0/24` dentro de `<Location "/server-status">` y recargar Apache |
| `404 Not Found` al pedir `https://apolo.olimpo.test/server-status` | `<Location "/server-status">` solo se puso en el VirtualHost `:80` y no en el `:443` | Añadir el bloque `<Location "/server-status">` dentro de `apolo.olimpo.test.ssl.conf` (`*:443`) |
| `awk` o `grep` no devuelven resultados en `access.log` | El archivo de log está vacío tras un `vagrant up` limpio | Lanzar peticiones con `curl -sk https://apolo.olimpo.test/apolo.html` antes de consultar los logs |
| `apachetop: command not found` | El paquete no viene instalado por defecto en Debian 12 | Ejecutar `sudo apt-get update && sudo apt-get install -y apachetop` |
| `curl: (6) Could not resolve host` en `mercurio` | DHCP sobrescribió `/etc/resolv.conf` o `bind9` está detenido | Copiar `/vagrant/files/mercurio.olimpo.test/resolv.conf` a `/etc/resolv.conf` y ejecutar `vagrant provision dns` si `dig @192.168.57.10` rechaza conexión |

---

## 11. Chuleta de comandos por máquina

### En Windows (PowerShell)

```powershell
vagrant validate
vagrant up
vagrant status
vagrant provision web
vagrant destroy -f
hurl --test --insecure weblab-4.hurl
```

### En `web` (`mercurio.olimpo.test`)

```bash
# Módulo status y comprobación
sudo a2enmod status
sudo apache2ctl configtest && sudo systemctl restart apache2
curl -k https://apolo.olimpo.test/server-status?auto

# Métricas y recursos
awk '{print $9}' /var/log/apache2/apolo.olimpo.test.access.log | sort | uniq -c | sort -nr | head -n 10
ss -tan state established '( sport = :80 or dport = :80 or sport = :443 or dport = :443 )' | tail -n +2 | wc -l
top -b -n 1 -u www-data

# Logs y tráfico en vivo
tail -n 20 /var/log/apache2/apolo.olimpo.test.access.log
grep -E " [45][0-9]{2} " /var/log/apache2/apolo.olimpo.test.access.log
grep -i "bot" /var/log/apache2/apolo.olimpo.test.access.log
sudo apachetop -f /var/log/apache2/apolo.olimpo.test.access.log
```