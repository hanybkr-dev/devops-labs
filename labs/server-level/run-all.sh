#!/bin/bash
# Server level (lessons 51-58) - each lesson writes its own log file.
LOGDIR="${GITHUB_WORKSPACE:-$(pwd)}/logs"
mkdir -p "$LOGDIR"

# ---------- files used by the lessons ----------
cat > demo.service <<'UNIT'
[Unit]
Description=Demo web service for DevOps course
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/demo
ExecStart=/usr/bin/python3 -m http.server 8080
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
UNIT

cat > demo-hardened.service <<'UNIT'
[Unit]
Description=Demo web service (hardened)
After=network.target

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/opt/demo
ExecStart=/usr/bin/python3 -m http.server 8080
Restart=on-failure
RestartSec=3
NoNewPrivileges=yes
PrivateTmp=yes
ProtectSystem=strict
ProtectHome=yes
ReadWritePaths=/opt/demo
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
RestrictAddressFamilies=AF_INET AF_INET6
CapabilityBoundingSet=
UNIT

cat > demo-task.service <<'UNIT'
[Unit]
Description=Demo periodic task

[Service]
Type=oneshot
ExecStart=/usr/local/bin/demo-task.sh
UNIT

cat > demo-task.timer <<'UNIT'
[Unit]
Description=Run demo task every 2 minutes

[Timer]
OnBootSec=1min
OnUnitActiveSec=2min
Unit=demo-task.service

[Install]
WantedBy=timers.target
UNIT

cat > demo-task.sh <<'UNIT'
#!/bin/bash
# مهمة دورية بسيطة: بتكتب وقت التنفيذ في اللوج
echo "$(date -Is) demo task ran"
UNIT

cat > site.conf <<'UNIT'
server {
    listen 80;
    server_name _;

    location / {
        root /var/www/demo;
        index index.html;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:8080/;
        proxy_set_header Host $host;
    }
}
UNIT

cat > broken.service <<'UNIT'
[Unit]
Description=Broken demo service

[Service]
Type=simple
User=www-data
ExecStart=/usr/local/bin/does-not-exist.sh
Restart=on-failure
RestartSec=2
UNIT

chmod +x demo-task.sh
echo "working dir: $(pwd)"; ls -1

# ---------- lessons ----------
lesson51() {
  set -x
  systemctl --version | head -2
  ps -p 1 -o comm=
  systemctl is-system-running || true
  systemctl list-units --type=service --state=running --no-pager | head -8
  systemctl status systemd-journald --no-pager | head -8
  systemctl is-enabled systemd-journald; systemctl is-active systemd-journald
}

lesson52() {
  set -x
  sudo mkdir -p /opt/demo && echo "hello from systemd service" | sudo tee /opt/demo/index.html
  sudo cp demo.service /etc/systemd/system/demo.service
  sudo systemctl daemon-reload
  sudo systemctl start demo; sleep 2; systemctl is-active demo
  sudo systemctl status demo --no-pager | head -8
  curl -s localhost:8080
  systemctl cat demo | head -14
}

lesson53() {
  set -x
  journalctl -u demo --no-pager | tail -5
  journalctl -u demo --since "10 min ago" --no-pager | wc -l
  sudo systemctl restart demo; sleep 2; journalctl -u demo -n 4 --no-pager
  journalctl -p err -b --no-pager | tail -5
  journalctl --disk-usage
}

lesson54() {
  set -x
  sudo systemctl enable demo 2>&1 | head -3; systemctl is-enabled demo
  ls -l /etc/systemd/system/multi-user.target.wants/demo.service
  sudo cp demo-task.sh /usr/local/bin/demo-task.sh; sudo chmod +x /usr/local/bin/demo-task.sh
  sudo cp demo-task.service demo-task.timer /etc/systemd/system/; sudo systemctl daemon-reload
  sudo systemctl start demo-task.timer; sleep 2; systemctl list-timers --all --no-pager | head -6
  sudo systemctl start demo-task.service; sleep 1; systemctl status demo-task --no-pager | head -8
  journalctl -u demo-task --no-pager | tail -4
}

lesson55() {
  set -x
  sudo cp demo-hardened.service /etc/systemd/system/demo.service; sudo systemctl daemon-reload; sudo systemctl restart demo; sleep 2; systemctl is-active demo
  ps -o user,pid,cmd -C python3 | head -3
  systemd-analyze verify /etc/systemd/system/demo.service && echo "verify: OK"
  systemd-analyze security demo --no-pager | tail -6
  curl -s localhost:8080
}

lesson56() {
  set -x
  sudo apt-get install -y -q nginx >/dev/null 2>&1; systemctl is-active nginx
  sudo systemctl enable --now nginx; sleep 2; systemctl is-active nginx
  sudo rm -f /etc/nginx/sites-enabled/default
  sudo mkdir -p /var/www/demo && echo "<h1>موقع على nginx</h1>" | sudo tee /var/www/demo/index.html
  sudo cp site.conf /etc/nginx/sites-available/demo.conf; sudo ln -sf /etc/nginx/sites-available/demo.conf /etc/nginx/sites-enabled/demo.conf
  sudo nginx -t
  sudo systemctl reload nginx; sleep 2; systemctl is-active nginx; curl -s localhost/ | head -3
  for i in $(seq 1 20); do curl -s -o /dev/null localhost/api/ && break; sleep 1; done; curl -s -o /dev/null -w 'proxy=%{http_code}\n' localhost/api/
  sudo systemctl status nginx --no-pager | head -6
}

lesson57() {
  set -x
  sudo cp broken.service /etc/systemd/system/broken.service; sudo systemctl daemon-reload; sudo systemctl start broken; sleep 3; systemctl is-active broken || true
  systemctl status broken --no-pager | head -10
  journalctl -u broken --no-pager | tail -5
  systemctl --failed --no-pager
  ss -lntp | head -6
  sudo systemctl reset-failed broken; systemctl --failed --no-pager | head -3
}

lesson58() {
  set -x
  systemctl is-active demo nginx
  systemctl is-enabled demo demo-task.timer
  curl -s -o /dev/null -w 'app=%{http_code}\n' localhost:8080; curl -s -o /dev/null -w 'nginx=%{http_code}\n' localhost/
  systemctl list-timers demo-task.timer --no-pager | head -3
  journalctl -u demo --since "15 min ago" --no-pager | tail -3
  systemd-analyze security demo --no-pager | tail -3
  sudo systemctl restart demo; sleep 3; systemctl is-active demo; curl -s -o /dev/null -w 'after_restart=%{http_code}\n' localhost:8080
}

lesson58fix() {
  set -x
  sudo systemctl enable demo-task.timer
  systemctl is-enabled demo demo-task.timer
  systemctl list-timers demo-task.timer --no-pager | head -3
}

for n in 51 52 53 54 55 56 57 58; do
  ( "lesson$n" ) 2>&1 | tee "$LOGDIR/lesson-$n.txt"
done
( lesson58fix ) 2>&1 | tee "$LOGDIR/lesson-58-fix.txt"

echo "=== log files ==="
ls -l "$LOGDIR"
