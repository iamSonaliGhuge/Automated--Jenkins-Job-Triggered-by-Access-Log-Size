#!/bin/bash

LOG_FILE="/var/log/httpd/access_log"
SIZE_LIMIT=$((1024*1024*1024))

CURRENT_SIZE=$(stat -c%s "$LOG_FILE")

if [ $CURRENT_SIZE -gt $SIZE_LIMIT ]; then
 echo "Log file exceeded 1GB. Triggering Jenkins Job"

 curl -X POST http://localhost:8080/job/log-upload-job/buildWithParameters?LOG_PATH=$LOG_FILE

else
 echo "Log size normal"
fi