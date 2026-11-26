#!/bin/bash
rm -f /run/squid.pid /var/run/squid.pid
squid -N -f /etc/squid/squid.conf &
sleep 5
pgrep squid > /dev/null || { echo "ERREUR: squid ne tourne pas"; exit 1; }
echo "Squid OK"
exec e2guardian -N
