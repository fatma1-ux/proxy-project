FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y squid squidguard e2guardian curl \
    && rm -rf /var/lib/apt/lists/*

COPY squid.conf /etc/squid/squid.conf
COPY squidGuard.conf /etc/squidguard/squidGuard.conf
COPY blocked-domains.txt /var/lib/squidguard/db/blocked/domains

RUN chown -R proxy:proxy /var/lib/squidguard /var/log/squidguard \
    && squidGuard -C all -c /etc/squidguard/squidGuard.conf || true
RUN chown -R proxy:proxy /var/lib/squidguard /var/log/squidguard
RUN squid -z || true

RUN sed -i 's/^filterip.*/filterip =/; s/^filterports.*/filterports = 8080/; \
    s/^proxyip.*/proxyip = 127.0.0.1/; s/^proxyport.*/proxyport = 3128/' \
    /etc/e2guardian/e2guardian.conf

RUN echo "tiktok.com" >> /etc/e2guardian/lists/bannedsitelist

RUN sed -i "s/^#proxyip.*/proxyip = 127.0.0.1/; s/^#proxyport.*/proxyport = 3128/" /etc/e2guardian/e2guardian.conf
COPY start.sh /start.sh
RUN chmod +x /start.sh
EXPOSE 8080
CMD ["bash", "/start.sh"]
