FROM nginxinc/nginx-unprivileged:1.27-alpine

ARG BUILD_SHA=local
ARG BUILD_TIME=local

USER root
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY src/ /usr/share/nginx/html/
RUN sed -i "s|__BUILD_SHA__|${BUILD_SHA}|g; s|__BUILD_TIME__|${BUILD_TIME}|g" /usr/share/nginx/html/index.html \
    && chown -R 101:101 /usr/share/nginx/html /etc/nginx/conf.d
USER 101

EXPOSE 8080
