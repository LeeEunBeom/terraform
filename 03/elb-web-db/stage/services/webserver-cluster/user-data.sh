#!/bin/bash
set -eu

mkdir -p /var/www/html
cd /var/www/html

cat > index.html <<EOF
<h1>Hello, World</h1>
<p>DB address: ${db_address}</p>
<p>DB port: ${db_port}</p>
EOF

nohup python3 -m http.server ${server_port} \
  > /var/log/webserver.log 2>&1 &