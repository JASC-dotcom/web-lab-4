# 6. Clean Deployment Validation

Finally, we destroy both virtual machines and recreate the entire DNS + HTTPS + Monitoring environment from scratch, verifying that all Hurl tests pass without manual intervention.

**Commands:**

```powershell
vagrant destroy -f
vagrant up
hurl --test --insecure weblab-4.hurl
```

**Output:**

![Final clean deployment verification (1)](img/06-vagrant-up-final1.png)

![Final clean deployment verification (2)](img/06-vagrant-up-final2.png)