#!/bin/sh
mkdir -p /volume/data /volume/db /volume/log $(dirname "$CONF")
chmod -R 777 /volume/data /volume/db /volume/log $(dirname "$CONF")

adduser -D -H -s /sbin/nologin $ACCOUNT_NAME

# fetch and consolidate Samba user configuration
mv /usr/local/share/conf/smb-user.conf $CONF
cat /usr/local/share/conf/* >> $CONF
sed -i "s/ACCOUNT_NAME/$ACCOUNT_NAME/g" $CONF

# Prepare the Samba passdb.tdb file for use
if [ -f /volume/db/passdb.dump ]; then
    rm -f /volume/db/passdb.tdb
    tdbrestore /volume/db/passdb.tdb < /volume/db/passdb.dump
fi

if [ -f /volume/db/user.back ]; then
    while IFS=: read -r user uid other; do
        adduser -D -u "$uid" -G "$ACCOUNT_NAME" -s /sbin/nologin "$user"
        echo "Added user $user with UID $uid"
    done < /volume/db/user.back
fi

rm -rf /volume/db/msg.sock/
exec smbd --debug-stdout --no-process-group --foreground --configfile $CONF
