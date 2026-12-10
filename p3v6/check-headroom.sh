#!/bin/sh
# check-headroom: warn when a filesystem is over a limit for space OR inodes (default 80%).
# usage: check-headroom.sh /mount/point [limit-percent]
mnt=${1:?usage: check-headroom.sh /mount/point [limit]}; limit=${2:-80}
set -- $(df --output=pcent,ipcent,avail -h "$mnt" | tail -1 | tr -d '%')
space=$1; inodes=$2; avail=$3
if [ "$space" -ge "$limit" ] || [ "$inodes" -ge "$limit" ]; then
    echo "WARNING $mnt: space ${space}% used, inodes ${inodes}% used, ${avail} free (limit ${limit}%)"; exit 1
fi
echo "OK $mnt: space ${space}% used, inodes ${inodes}% used, ${avail} free"
