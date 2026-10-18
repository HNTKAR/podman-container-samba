#!/bin/bash

mkdir -p /volume/{conf,data,db,log} $(dirname "$CONF")
chmod -R 777 /volume/{conf,data,db,log} $(dirname "$CONF")
rm -fr /volume/db/msg.sock/

# fetch and consolidate Samba user configuration
mv /usr/local/lib/conf/smb-user.conf $CONF
cat /usr/local/lib/conf/* >> $CONF

# Prepare the Samba passdb.tdb file for use
touch /volume/db/{passdb.tdb.back,user.back}
rm -f /volume/db/passdb.tdb
tdbrestore /volume/db/passdb.tdb < /volume/db/passdb.tdb.back

while IFS=: read -r user uid; do
    adduser -D -u "$uid" -G samba -s /sbin/nologin "$user"
    echo "Added user $user with UID $uid"
done < /volume/db/user.back

exec smbd --debug-stdout --no-process-group --foreground --configfile $CONF
