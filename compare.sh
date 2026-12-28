#!/bin/ksh
###Compare script
###Version 1
###Created by: Morris Barlizo
###Date: Nov 10,2016
clear
y=`which uname`
os=`$y`

if  [ "$os" = "AIX" ] ;  then
echo "Executing cd /usr/sap/sapos_check/results . . ."
echo ""
cd /usr/sap/sapos_check/results
echo "List of last 20 files /usr/sap/sapos_check/results. If your file is not in the list, please find it and paste the filename here"
echo "ls -lrt /usr/sap/sapos_check/results |tail -20"
ls -lrt /usr/sap/sapos_check/results |tail -20
echo ""
echo "Enter your precheck file:"
read prcfile
echo ""
echo "Enter your postcheck file:"
read pocfile
sid=`echo $prcfile | cut -c1-3`
sid2=`echo $sid | tr '[:upper:]' '[:lower:]'`
echo ""
clear
echo ""
echo ""
echo "Below are the entries present in precheck log but not in postcheck log. If you are SURE that these are running/mounted properly, please ignore."
echo ""
###displaying missing processes
sed -n "/ps -ef/,/grep -i $sid/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/ps -ef/,/grep -i $sid/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
cat /usr/sap/sapos_check/results/prefile.tmp |cut -c1-8,9,54- >/usr/sap/sapos_check/results/prefile.tmp2
cat /usr/sap/sapos_check/results/postfile.tmp |cut -c1-8,9,54- >/usr/sap/sapos_check/results/postfile.tmp2
sed -e "s/./|/9" /usr/sap/sapos_check/results/prefile.tmp2 > /usr/sap/sapos_check/results/prefile.tmp3
sed -e "s/./|/9" /usr/sap/sapos_check/results/postfile.tmp2 >/usr/sap/sapos_check/results/postfile.tmp3
count=1
while [ $count -lt 6 ]; do
sed -e "s/| /|/" /usr/sap/sapos_check/results/prefile.tmp3 > /usr/sap/sapos_check/results/prefile.tmp4
sed -e "s/| /|/" /usr/sap/sapos_check/results/postfile.tmp3 >/usr/sap/sapos_check/results/postfile.tmp4
sed -e "s/|[0-9]/|/" /usr/sap/sapos_check/results/prefile.tmp4 > /usr/sap/sapos_check/results/prefile.tmp3
sed -e "s/|[0-9]/|/" /usr/sap/sapos_check/results/postfile.tmp4 > /usr/sap/sapos_check/results/postfile.tmp3
count=$(($count+1))
done

sed -e "s/|/ /" /usr/sap/sapos_check/results/prefile.tmp3 > /usr/sap/sapos_check/results/prefile.tmp2
sed -e "s/|/ /" /usr/sap/sapos_check/results/postfile.tmp3 >/usr/sap/sapos_check/results/postfile.tmp2
echo "MISSING PROCESSES:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2 > /usr/sap/sapos_check/results/prefile.tmp5
cat /usr/sap/sapos_check/results/prefile.tmp5 | uniq
###displaying missing mountpoints
sed -n "/df -g/,/Status of JAVA processes/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/df -g/,/Status of JAVA processes/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
cat /usr/sap/sapos_check/results/prefile.tmp |awk '{print $1, $7}' >/usr/sap/sapos_check/results/prefile.tmp2
cat /usr/sap/sapos_check/results/postfile.tmp |awk '{print $1, $7}' >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "MISSING MOUNTPOINTS:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2 > /usr/sap/sapos_check/results/prefile.tmp5
cat /usr/sap/sapos_check/results/prefile.tmp5 | uniq

###diplaying difference java status
sed -n "/Status of JAVA processes/,/R3trans -d/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/Status of JAVA processes/,/R3trans -d/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN JAVA STATUS:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference grep -i <host> /etc/hosts 
sed -n "/grep -i $sid \/etc\/hosts/,/ifconfig -a/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/grep -i $sid \/etc\/hosts/,/ifconfig -a/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN grep -i "$sid" /etc/hosts:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference ifconfig -a
sed -n "/ifconfig -a/,/df -g/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/ifconfig -a/,/df -g/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN IFCONFIG:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference R3TRANS
sed -n "/R3trans -d/,/crontab-sidadm/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/R3trans -d/,/crontab-sidadm/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN R3TRANS:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference CRONTAB as sidadm
sed -n "/crontab-sidadm/,/crontab-orasid/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/crontab-sidadm/,/crontab-orasid/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN CRONTAB as SIDADM:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference CRONTAB as orasid
sed -n "/crontab-orasid/,/crontab-sybsid/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/crontab-orasid/,/crontab-sybsid/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN CRONTAB as ORASID:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference CRONTAB as sybsid
sed -n "/crontab-sybsid/,/crontab-root/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/crontab-sybsid/,/crontab-root/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN CRONTAB as SYBSID:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference CRONTAB as root
sed -n "/crontab-root/,/##### SUMMARY/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/crontab-root/,/##### SUMMARY/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN CRONTAB as ROOT:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

echo ""
fi

if  [ "$os" = "Linux" ] ;  then
echo "Executing cd /usr/sap/sapos_check/results . . ."
echo ""
cd /usr/sap/sapos_check/results
echo "List of last 20 files /usr/sap/sapos_check/results. If your file is not in the list, please find it and paste the filename here"
echo "ls -lrt /usr/sap/sapos_check/results |tail -20"
ls -lrt /usr/sap/sapos_check/results |tail -20
echo ""
echo "Enter your precheck file:"
read prcfile
echo ""
echo "Enter your postcheck file:"
read pocfile
sid=`echo $prcfile | cut -c1-3`
echo ""
clear
echo ""
echo ""
echo "Below are the entries present in precheck log but not in postcheck log. If you are SURE that these are running/mounted properly, please ignore."
echo ""
###displaying missing processes
sed -n "/ps -ef/,/grep -i $sid/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/ps -ef/,/grep -i $sid/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
cat /usr/sap/sapos_check/results/prefile.tmp |cut -c1-8,9,49- >/usr/sap/sapos_check/results/prefile.tmp2
cat /usr/sap/sapos_check/results/postfile.tmp |cut -c1-8,9,49- >/usr/sap/sapos_check/results/postfile.tmp2
sed -e "s/./|/9" /usr/sap/sapos_check/results/prefile.tmp2 > /usr/sap/sapos_check/results/prefile.tmp3
sed -e "s/./|/9" /usr/sap/sapos_check/results/postfile.tmp2 >/usr/sap/sapos_check/results/postfile.tmp3
count=1
while [ $count -lt 6 ]; do
sed -e "s/| /|/" /usr/sap/sapos_check/results/prefile.tmp3 > /usr/sap/sapos_check/results/prefile.tmp4
sed -e "s/| /|/" /usr/sap/sapos_check/results/postfile.tmp3 >/usr/sap/sapos_check/results/postfile.tmp4
sed -e "s/|[0-9]/|/" /usr/sap/sapos_check/results/prefile.tmp4 > /usr/sap/sapos_check/results/prefile.tmp3
sed -e "s/|[0-9]/|/" /usr/sap/sapos_check/results/postfile.tmp4 > /usr/sap/sapos_check/results/postfile.tmp3
count=$(($count+1))
done

sed -e "s/|/ /" /usr/sap/sapos_check/results/prefile.tmp3 > /usr/sap/sapos_check/results/prefile.tmp2
sed -e "s/|/ /" /usr/sap/sapos_check/results/postfile.tmp3 > /usr/sap/sapos_check/results/postfile.tmp2
echo "MISSING PROCESSES:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2 > /usr/sap/sapos_check/results/prefile.tmp5
cat /usr/sap/sapos_check/results/prefile.tmp5 | uniq

###displaying missing mountpoints
sed -n "/df -h/,/Status of JAVA processes/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/df -h/,/Status of JAVA processes/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
cat /usr/sap/sapos_check/results/prefile.tmp |awk '{print $1, $6}' >/usr/sap/sapos_check/results/prefile.tmp2
cat /usr/sap/sapos_check/results/postfile.tmp |awk '{print $1, $6}' >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "MISSING MOUNTPOINTS:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2 > /usr/sap/sapos_check/results/prefile.tmp5
cat /usr/sap/sapos_check/results/prefile.tmp5 | uniq
echo ""
echo "EXTRA MOUNTPOINTS in POSTCHECK:"
grep -Fxv -f /usr/sap/sapos_check/results/prefile.tmp2 /usr/sap/sapos_check/results/postfile.tmp2 > /usr/sap/sapos_check/results/prefile.tmp5
cat /usr/sap/sapos_check/results/prefile.tmp5 | uniq


###diplaying difference java status
sed -n "/Status of JAVA processes/,/R3trans -d/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/Status of JAVA processes/,/R3trans -d/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN JAVA STATUS:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference grep -i <host> /etc/hosts 
sed -n "/grep -i $sid \/etc\/hosts/,/ip a/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/grep -i $sid \/etc\/hosts/,/ip a/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN grep -i "$sid" /etc/hosts:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference ip a
sed -n "/ip a/,/df -h/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/ip a/,/df -h/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN IPs:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference R3TRANS
sed -n "/R3trans -d/,/crontab-sidadm/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/R3trans -d/,/crontab-sidadm/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN R3TRANS:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference CRONTAB as sidadm
sed -n "/crontab-sidadm/,/crontab-orasid/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/crontab-sidadm/,/crontab-orasid/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN CRONTAB as SIDADM:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference CRONTAB as orasid
sed -n "/crontab-orasid/,/crontab-sybsid/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/crontab-orasid/,/crontab-sybsid/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN CRONTAB as ORASID:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference CRONTAB as sybsid
sed -n "/crontab-sybsid/,/crontab-root/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/crontab-sybsid/,/crontab-root/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN CRONTAB as SYBSID:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

###diplaying difference CRONTAB as ROOT
sed -n "/crontab-root/,/##### SUMMARY/p" $prcfile  >/usr/sap/sapos_check/results/prefile.tmp
sed -n "/crontab-root/,/##### SUMMARY/p" $pocfile  >/usr/sap/sapos_check/results/postfile.tmp
sed '$d' /usr/sap/sapos_check/results/prefile.tmp >/usr/sap/sapos_check/results/prefile.tmp2
sed '$d' /usr/sap/sapos_check/results/postfile.tmp >/usr/sap/sapos_check/results/postfile.tmp2
echo ""
echo "DIFFERENCE IN CRONTAB as ROOT:"
grep -Fxv -f /usr/sap/sapos_check/results/postfile.tmp2 /usr/sap/sapos_check/results/prefile.tmp2

echo ""
fi
rm /usr/sap/sapos_check/results/postfile.tmp* 
rm /usr/sap/sapos_check/results/prefile.tmp*
cd /usr/sap/sapos_check/scripts
