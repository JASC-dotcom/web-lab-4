# 4. Automated Verification with Hurl

We run `weblab-4.hurl` from the host machine with `--insecure` (to accept the self-signed certificate) to validate HTTP-to-HTTPS redirections, HTTPS virtual hosts, and both `/server-status` endpoints (`?auto` and HTML).

**Command:**

```powershell
hurl --test --insecure weblab-4.hurl
```

**Output:**

![HURL test suite results](img/04-hurl-results.png)