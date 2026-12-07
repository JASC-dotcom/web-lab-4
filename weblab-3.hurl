# Test suite for HTTP Lab 3: HTTPS, Self-Signed SSL/TLS, and HTTP->HTTPS Redirection
# Usage:
#   hurl --test --insecure weblab-3.hurl

# 1. HTTP request to apolo.olimpo.test redirects to HTTPS (302)
GET http://apolo.olimpo.test/
HTTP 302
[Asserts]
header "Location" == "https://apolo.olimpo.test/"

# 2. HTTPS request to apolo.olimpo.test returns directory listing (200)
GET https://apolo.olimpo.test/
HTTP 200
[Asserts]
body contains "apolo.html"

# 3. HTTPS request to apolo.html returns expected content (200)
GET https://apolo.olimpo.test/apolo.html
HTTP 200
[Asserts]
body contains "Apolo"

# 4. HTTPS request to non-existent resource on apolo returns custom 404
GET https://apolo.olimpo.test/nonexistent.html
HTTP 404
[Asserts]
body contains "Resource not found on apolo.olimpo.test"

# 5. HTTP request to atenea.olimpo.test redirects to HTTPS (302)
GET http://atenea.olimpo.test/
HTTP 302
[Asserts]
header "Location" == "https://atenea.olimpo.test/"

# 6. HTTPS request to atenea.olimpo.test root returns custom 403 (Options -Indexes)
GET https://atenea.olimpo.test/
HTTP 403
[Asserts]
body contains "You do not have permission to access atenea.olimpo.test"

# 7. HTTPS request to atenea.html returns expected content (200)
GET https://atenea.olimpo.test/atenea.html
HTTP 200
[Asserts]
body contains "Atenea site"

# 8. HTTPS request to non-existent resource on atenea returns custom 404
GET https://atenea.olimpo.test/nonexistent.html
HTTP 404
[Asserts]
body contains "Resource not found on atenea.olimpo.test"