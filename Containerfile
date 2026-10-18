FROM alpine

RUN apk update
RUN apk upgrade

RUN apk add --no-cache bash tzdata samba tdb
RUN addgroup samba
RUN adduser -D smb_manager

COPY ["config/*", "/usr/local/lib/conf/"]
COPY ["run.sh", "smbuser", "/usr/local/bin/"]

RUN chmod +x /usr/local/bin/*

ENTRYPOINT ["/usr/local/bin/run.sh"]
