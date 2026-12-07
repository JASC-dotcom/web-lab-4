# 1. Enabling `mod_status` and Configuring `/server-status`

## 1.1. Enabling the Status Module

We enable Apache's built-in `status` module on `mercurio.olimpo.test` (`192.168.57.11`) to expose real-time worker, request, and uptime statistics.

**Command:**

```bash
sudo a2enmod status
```

![Enabling 'status' module](img/01-en-status.png)

## 1.2. Configuring `<Location "/server-status">`

Since all HTTP traffic on `apolo.olimpo.test` is redirected to HTTPS, we configure the `/server-status` handler inside `files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf`, restricting access to `localhost` and the lab private network (`192.168.57.0/24`).

**File (`files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf`):**

```apache
<IfModule mod_ssl.c>
    <VirtualHost *:443>
        ServerAdmin webmaster@olimpo.test
        ServerName apolo.olimpo.test
        DocumentRoot /var/www/apolo.olimpo.test

        ErrorLog ${APACHE_LOG_DIR}/apolo.olimpo.test.error.log
        CustomLog ${APACHE_LOG_DIR}/apolo.olimpo.test.access.log combined

        SSLEngine on
        SSLCertificateFile /etc/ssl/certs/olimpo.test.crt
        SSLCertificateKeyFile /etc/ssl/private/olimpo.test.key

        <Directory /var/www/apolo.olimpo.test>
            SSLRequireSSL
        </Directory>

        <Location "/server-status">
            SetHandler server-status
            Require local
            Require ip 192.168.57.0/24
        </Location>

        ErrorDocument 403 "You do not have permission to access apolo.olimpo.test"
        ErrorDocument 404 /messages/404.html
    </VirtualHost>
</IfModule>
```

**Command:**

```bash
sudo cp /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
sudo apache2ctl configtest
sudo systemctl restart apache2
curl -k https://apolo.olimpo.test/server-status?auto
```

**Output:**

![mod_status CLI verification](img/01-mod-status-cli.png)

```text
vagrant@mercurio:~$ curl -k https://apolo.olimpo.test/server-status?auto
apolo.olimpo.test
ServerVersion: Apache/2.4.71 (Debian) OpenSSL/3.0.22
ServerMPM: event
Server Built: 2026-11-12T08:58:41
CurrentTime: Monday, 07-Dec-2026 16:14:22 UTC
RestartTime: Monday, 07-Dec-2026 16:05:42 UTC
ParentServerConfigGeneration: 1
ParentServerMPMGeneration: 0
ServerUptimeSeconds: 519
ServerUptime: 8 minutes 39 seconds
Load1: 0.16
Load5: 0.05
Load15: 0.04
Total Accesses: 0
Total kBytes: 0
Total Duration: 0
CPUUser: .01
CPUSystem: .11
CPUChildrenUser: 0
CPUChildrenSystem: 0
CPULoad: .0231214
Uptime: 519
ReqPerSec: 0
BytesPerSec: 0
BusyWorkers: 1
GracefulWorkers: 0
IdleWorkers: 49
Processes: 2
Stopping: 0
ConnsTotal: 0
ConnsAsyncWaitIO: 0
ConnsAsyncWriting: 0
ConnsAsyncKeepAlive: 0
ConnsAsyncClosing: 0
Scoreboard: _____W____________________________________________....................................................................................................
TLSSessionCacheStatus
CacheType: SHMCB
CacheSharedMemory: 512000
CacheCurrentEntries: 2
CacheSubcaches: 32
CacheIndexesPerSubcaches: 88
CacheTimeLeftOldestAvg: 299
CacheTimeLeftOldestMin: 299
CacheTimeLeftOldestMax: 299
CacheIndexUsage: 0%
CacheUsage: 0%
CacheStoreCount: 2
CacheReplaceCount: 0
CacheExpireCount: 0
CacheDiscardCount: 0
CacheRetrieveHitCount: 0
CacheRetrieveMissCount: 0
CacheRemoveHitCount: 0
CacheRemoveMissCount: 0
```

## 1.3. Browser Verification

Opening `https://apolo.olimpo.test/server-status` in a web browser displays the full HTML Apache Server Status dashboard.
  
![Apache Server Status in browser](img/01-server-status-browser.png)