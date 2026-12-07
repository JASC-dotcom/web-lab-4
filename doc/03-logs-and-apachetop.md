# 3. Log Analysis and Real-Time Monitoring with `apachetop`

## 3.1. Inspecting Access and Error Logs (`tail` and `grep`)

We inspect recent entries in `apolo.olimpo.test.access.log` and `apolo.olimpo.test.error.log`, filter client (`4xx`) and server (`5xx`) error responses, and detect automated crawler/bot user agents.

**Commands:**

```bash
sudo tail -n 10 /var/log/apache2/apolo.olimpo.test.access.log
sudo tail -n 10 /var/log/apache2/apolo.olimpo.test.error.log
sudo grep -E " 4[0-9]{2} " /var/log/apache2/apolo.olimpo.test.access.log
sudo grep -E " 5[0-9]{2} " /var/log/apache2/apolo.olimpo.test.access.log | wc -l
sudo grep -i "bot" /var/log/apache2/apolo.olimpo.test.access.log
```

**Output:**

![Log inspection with tail and grep](img/03-logs-analysis.png)

## 3.2. Real-Time Traffic Monitoring (`apachetop`)

We install `apachetop` and monitor live requests per second, bandwidth, and requested paths on `apolo.olimpo.test.access.log`.

**Commands:**

```bash
sudo apt-get update && sudo apt-get install -y apachetop
sudo apachetop -f /var/log/apache2/apolo.olimpo.test.access.log
```

**Output:**

![Real-time traffic in apachetop](img/03-apachetop.png)