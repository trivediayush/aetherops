# One Dockerfile, one final image. Static frontend served by Nginx.
FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="AetherOps" \
      org.opencontainers.image.description="A responsive cloud and DevOps platform landing page"

# Run Nginx on an unprivileged port; the official image master process
# remains root by default, but the worker serves traffic on 8080.
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html styles.css app.js /usr/share/nginx/html/

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/health || exit 1

CMD ["nginx", "-g", "daemon off;"]
