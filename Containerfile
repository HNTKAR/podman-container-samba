FROM alpine

RUN apk update && \
    apk upgrade && \
    apk add samba-common-tools \
        samba-server \
        tdb && \
    apk cache clean

COPY ["config/*", "/usr/local/share/conf/"]
COPY ["run.sh", "smbuser", "/usr/local/bin/"]

RUN chmod +x /usr/local/bin/*

ENTRYPOINT ["/usr/local/bin/run.sh"]
