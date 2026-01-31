FROM debian:bullseye-slim

RUN apt-get update && apt-get install -y --no-install-recommends         nginx openssl ca-certificates       && rm -rf /var/lib/apt/lists/*

RUN rm -f /etc/nginx/sites-enabled/default || true

COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY conf/wordpress.conf /etc/nginx/conf.d/wordpress.conf
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 443

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
