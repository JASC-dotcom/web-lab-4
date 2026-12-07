# 5. Provisioning Automation (`apache2-provision.sh`)

To guarantee full reproducibility, `apache2-provision.sh` was updated to install `apachetop`, enable `mod_status`, deploy the updated `apolo.olimpo.test.ssl.conf` with `/server-status`, validate syntax via `apache2ctl configtest`, and restart Apache.

**Command:**

```powershell
vagrant provision web
```

![Applying provision changes (1)](img/05-provision-web1.png)

![Applying provision changes (2)](img/05-provision-web2.png)