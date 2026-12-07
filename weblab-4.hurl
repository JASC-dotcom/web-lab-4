# 1. HTTP request to apolo.olimpo.test redirects to HTTPS (302)
GET http://apolo.olimpo.test/
HTTP 302
[Asserts]
header "Location" == "https://apolo.olimpo.test/"

# 2. HTTP request to atenea.olimpo.test redirects to HTTPS (302)
GET http://atenea.olimpo.test/
HTTP 302
[Asserts]
header "Location" == "https://atenea.olimpo.test/"

# 3. Direct HTTPS access to apolo.html
GET https://apolo.olimpo.test/apolo.html
HTTP 200
[Asserts]
body contains "Apolo"

# 4. Direct HTTPS access to atenea.html
GET https://atenea.olimpo.test/atenea.html
HTTP 200
[Asserts]
body contains "Atenea"

# 5. Apache server-status machine-readable endpoint (?auto) over HTTPS
GET https://apolo.olimpo.test/server-status?auto
HTTP 200
[Asserts]
body contains "Total Accesses:"
body contains "ServerUptime:"

# 6. Apache server-status HTML dashboard over HTTPS
GET https://apolo.olimpo.test/server-status
HTTP 200
[Asserts]
body contains "Apache Server Status for apolo.olimpo.test"