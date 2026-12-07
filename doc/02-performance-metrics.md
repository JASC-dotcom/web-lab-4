# 2. Monitoring Request Performance, Active Connections, and Resource Usage

After generating sample HTTPS requests against `apolo.olimpo.test`, we inspect key server health metrics from the command line:

1. **HTTP Status Code Distribution:** counts how many responses of each status code (`200`, `404`, etc.) Apache has served.
2. **Active TCP Connections:** counts established sockets on ports `80` and `443`.
3. **CPU and Memory Consumption:** inspects resource usage of processes owned by `www-data`.

**Commands:**

```bash
sudo awk '{print $9}' /var/log/apache2/apolo.olimpo.test.access.log | sort | uniq -c | sort -nr | head -n 10
ss -tan state established '( sport = :80 or dport = :80 or sport = :443 or dport = :443 )' | tail -n +2 | wc -l
top -b -n 1 -u www-data
```

**Output:**

![Apache metrics verification](img/02-metrics-cli.png)