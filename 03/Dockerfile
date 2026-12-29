FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN dnf install -y httpd && \
    dnf clean all && \
    mkdir -p /run/httpd

RUN printf '\nServerName localhost\n' >> /etc/httpd/conf/httpd.conf && \
    ln -sf /dev/stdout /var/log/httpd/access_log && \
    ln -sf /dev/stderr /var/log/httpd/error_log

COPY index.html /var/www/html/index.html

EXPOSE 80

CMD ["/usr/sbin/httpd", "-D", "FOREGROUND"]
