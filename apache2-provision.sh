#
# Install and configure UFW firewall (SSH, HTTP, and HTTPS)
#

apt-get update
apt-get install -y ufw openssl ssl-cert apachetop curl
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

#
# Enable Apache SSL module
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
# Copiar ficheros de configuración de apache2 que incluyen:
#
# - apache2.conf,
# - apolo.olimpo.test.conf
# - atenea.olimpo.test.conf
#

cp -v /vagrant/files/mercurio.olimpo.test/apache2.conf /etc/apache2/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf /etc/apache2/sites-available/

#
# Habilitar los servidores virtuales HTTP y HTTPS
#

a2ensite apolo.olimpo.test.conf apolo.olimpo.test.ssl.conf
a2ensite atenea.olimpo.test.conf atenea.olimpo.test.ssl.conf

#
# Reiniciar el servicio
#

apache2ctl configtest
systemctl restart apache2