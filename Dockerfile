# ECR Public mirror of the official Apache HTTP Server image: avoids Docker Hub rate limits in CodeBuild.
FROM public.ecr.aws/docker/library/httpd:2.4-alpine

# jq parses the ECS Task Metadata Endpoint JSON at startup.
RUN apk add --no-cache jq \
    && echo "ServerName localhost" >> /usr/local/apache2/conf/httpd.conf

# Explicit modes: host file permissions (e.g. 600) must not leak into the image,
# otherwise the unprivileged Apache worker gets "Permission denied" (HTTP 403).
COPY --chmod=644 index.html /usr/local/apache2/htdocs/index.html
COPY --chmod=755 docker/entrypoint.sh /usr/local/bin/entrypoint.sh

EXPOSE 80

# The entrypoint injects ECS metadata into index.html, then execs the base image's CMD.
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["httpd-foreground"]
