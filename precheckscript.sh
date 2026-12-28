#!/bin/ksh
###Precheck script
###Version 1
###Created by: Morris Barlizo
###Date: Nov 10,2016
x=`which hostname`
y=`which uname`
serv=`$x`
os=`$y`
###get JAVA status function - start
getjavastatus(){
cd /usr/sap/$SID
sid=`echo $SID | tr '[:upper:]' '[:lower:]'`
n=0
echo "Status of JAVA processes in "$serv""
for INST in `ls -d1 [D,G,S,J]*[0-9][0-9] | sed 's/[a-zA-Z]//g' | sed 's/\///g' | uniq` ; do
   n=$(($n+1))
   INSLIST[$n]=$INST

j2eecheck=`su - "$sid"adm -c "sapcontrol -prot NI_HTTP -nr $INST -function J2EEGetProcessList -format script  | grep -E 'name|pid|statetext'"`
emp=""

if [ "$j2eecheck" = "$emp" ] ; then
	echo ""
	echo "No J2EE for "$SID"/"$INST" in "$serv""
else
echo ""$SID"/"$INST""
su - "$sid"adm -c "sapcontrol -prot NI_HTTP -nr $INST -function J2EEGetProcessList -format script  | grep -E 'name|statetext'" > /usr/sap/sapos_check/results/j2eechek.temp

grep name /usr/sap/sapos_check/results/j2eechek.temp | awk 'BEGIN { print "INDEX  NAME"
             print "----- ----------" }
           { print $1, "   ", $3 }' > /usr/sap/sapos_check/results/j2eechek.temp2

grep statetext /usr/sap/sapos_check/results/j2eechek.temp | awk 'BEGIN { print "STATE"
             print "----------" }
           { print $3 }' > /usr/sap/sapos_check/results/j2eechek.temp3

pr -m -t /usr/sap/sapos_check/results/j2eechek.temp2 /usr/sap/sapos_check/results/j2eechek.temp3 > /usr/sap/sapos_check/results/j2eechek.temp

cat /usr/sap/sapos_check/results/j2eechek.temp
rm /usr/sap/sapos_check/results/j2eechek*
fi
done
cd /usr/sap/sapos_check/scripts
}
###get JAVA status function - end

ans2=2
while [ $ans2 = 2 ]; do
clear
echo "###PRECHECK_SCRIPT###"
echo ""
echo "NOTE: IF SID is not listed below, cancel this and check the running SID in this server using "ps -ef". Then re-run the script and enter the SID manually."
echo "Enter 1 SID from the following list of SID's:"
echo " "
ps -ef| grep sapstartsrv |awk '{print $1}' |grep -v root |grep -v sapadm |grep -v smdadm |grep -v "grep sapstartsrv" | uniq |cut -c1-3 |awk '{print toupper($0)}'
echo ""
echo "---> SID (all caps):"
read SID
echo ""
echo ""
echo "$SID is your SID. Is this correct? (1- yes, 2- no): "
read ans2
if  [ $ans2 = 1 ] ;  then

  break
fi
if [ $ans2 = 2 ] ; then
 echo
else 
  echo " "
  echo "Invalid entry! Press any key to try again!"
  read err
  ans2=2
fi
done

NOW=$(date +"%d-%m-%Y")
hour=`date| cut -c 12-13`
min=`date| cut -c 15-16`
LOGFILE_pre="/usr/sap/sapos_check/results/$SID-$serv-precheck-$NOW-$hour-$min.log"

echo "ps -ef" >> $LOGFILE_pre
ps -ef  >> $LOGFILE_pre
Pno=`ps -ef|wc -l`
echo " "  >> $LOGFILE_pre

echo "ps -ef|grep -i "$SID"adm" >> $LOGFILE_pre
ps -ef|grep -i "$SID"adm  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
SPno=`ps -ef |grep -i "$SID"adm |wc -l`

echo "ps -ef|grep -i saprout" >> $LOGFILE_pre
ps -ef|grep -i saprout  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
SRno=`ps -ef|grep -i saprout |wc -l`


echo "ps -ef|grep -i wily" >> $LOGFILE_pre
ps -ef| grep -i wily  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
WIPno=`ps -ef| grep -i wily |wc -l`

echo "ps -ef|grep -i Introscope" >> $LOGFILE_pre
ps -ef| grep -i Introscope  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
IPno=`ps -ef| grep -i Introscope |wc -l`

echo "ps -ef|grep -i ctm"  >> $LOGFILE_pre
ps -ef| grep -i ctm  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
CTPno=`ps -ef| grep -i ctm|wc -l`

echo "ps -ef|grep -i lsnr"  >> $LOGFILE_pre
ps -ef|grep -i lsnr  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
LOPno=`ps -ef|grep -i lsnr|wc -l`

echo "ps -ef|grep -i ccm"  >> $LOGFILE_pre
ps -ef| grep -i ccm  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
CCPno=`ps -ef| grep -i ccm|wc -l`

echo "ps -ef|grep -i smd"  >> $LOGFILE_pre
ps -ef| grep -i smd  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
SMDPno=`ps -ef|grep -i smd|wc -l`

echo "ps -ef|grep -i ldap"  >> $LOGFILE_pre
ps -ef| grep -i ldap  >> $LOGFILE_pre
echo " " >> $LOGFILE_pre
LPno=`ps -ef| grep -i ldap | wc -l`

echo "ps -ef|grep -i hostct"  >> $LOGFILE_pre
ps -ef| grep -i hostct  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
HPno=`ps -ef| grep -i hostct| wc -l`

echo "ps -ef|grep -i webdisp"  >> $LOGFILE_pre
ps -ef| grep -i webdisp  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
WPno=`ps -ef| grep -i webdisp| wc -l`

echo "ps -ef|grep -i wd.sap"  >> $LOGFILE_pre
ps -ef|grep -i wd.sap  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre
WP2no=`ps -ef|grep -i wd.sap| wc -l`

echo "grep -i $SID /etc/hosts"  >> $LOGFILE_pre
grep -i $SID /etc/hosts  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre

echo "grep -i $serv /etc/hosts"  >> $LOGFILE_pre
grep -i $serv /etc/hosts  >> $LOGFILE_pre
echo " "  >> $LOGFILE_pre

echo "ip a"  >> $LOGFILE_pre
ip a | egrep "eth|inet" | grep -v ether | grep -v 127.0.0.1 | grep -v "1/128"  >> $LOGFILE_pre
echo " "

if  [ "$os" = "Linux" ] ;  then
echo "df -h"  >> $LOGFILE_pre
df -h  >> $LOGFILE_pre
FSno=`df -h |wc -l`
echo " "  >> $LOGFILE_pre

echo "df -h|grep -i interface"  >> $LOGFILE_pre
df -h|grep -i interface  >> $LOGFILE_pre
IFSno=`df -h|grep -i interface|wc -l`
echo " "  >> $LOGFILE_pre

echo "df -h|grep -i local"  >> $LOGFILE_pre
df -h|grep -i local  >> $LOGFILE_pre
LFSno=`df -h|grep -i local|wc -l`
echo " "  >> $LOGFILE_pre

echo "df -h|grep -i $SID"  >> $LOGFILE_pre
df -h |grep -i $SID  >> $LOGFILE_pre
SFSno=`df -h |grep -i $SID|wc -l`
echo " "  >> $LOGFILE_pre
fi

if  [ "$os" = "AIX" ] ;  then
echo "df -g"  >> $LOGFILE_pre
df -g  >> $LOGFILE_pre
FSno=`df -g |wc -l`
echo " "  >> $LOGFILE_pre

echo "df -g|grep -i interface"  >> $LOGFILE_pre
df -g|grep -i interface  >> $LOGFILE_pre
IFSno=`df -g|grep -i interface |wc -l`
echo " "  >> $LOGFILE_pre

echo "df -g|grep -i local"  >> $LOGFILE_pre
df -g|grep -i local  >> $LOGFILE_pre
LFSno=`df -g|grep -i local|wc -l`
echo " "  >> $LOGFILE_pre

echo "df -g|grep -i $SID"  >> $LOGFILE_pre
df -g |grep -i $SID  >> $LOGFILE_pre
SFSno=`df -g |grep -i $SID|wc -l`
echo " "  >> $LOGFILE_pre
break
fi

echo ""
echo ""
echo "Gathering j2ee status might take a while. please wait..."

echo "" >> $LOGFILE_pre
getjavastatus >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo ""


sid=`echo $SID | tr '[:upper:]' '[:lower:]'`
echo "su - "$sid"adm -c "R3trans -d"" >> $LOGFILE_pre
su - "$sid"adm -c "R3trans -d" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo ""

echo "crontab-sidadm" >> $LOGFILE_pre
echo "su - "$sid"adm -c "crontab -l"" >> $LOGFILE_pre
su - "$sid"adm -c "crontab -l" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo ""

echo "crontab-orasid" >> $LOGFILE_pre
echo "su - ora"$sid" -c "crontab -l"" >> $LOGFILE_pre
su - ora"$sid" -c "crontab -l" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo ""

echo "crontab-sybsid" >> $LOGFILE_pre
echo "su - syb"$sid" -c "crontab -l"" >> $LOGFILE_pre
su - syb"$sid" -c "crontab -l" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo ""

echo "crontab-root" >> $LOGFILE_pre
echo "su - root -c "crontab -l"" >> $LOGFILE_pre
crontab -l >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo "" >> $LOGFILE_pre
echo ""

echo ""
echo "##### SUMMARY of processes and filesystems in precheck #####" >> $LOGFILE_pre
echo "Count of ALL processes is:		 $(($Pno-2))" >> $LOGFILE_pre
echo "Count of "$SID"adm processes is:		 $(($SPno-1))" >> $LOGFILE_pre
echo "Count of SAPROUTER processes is:		 $(($SRno-1))" >> $LOGFILE_pre
echo "Count of WILY processes is:		 $(($IPno+$WIPno-2))" >> $LOGFILE_pre
echo "Count of control-m processes is:		 $(($CTPno-1))" >> $LOGFILE_pre
echo "Count of LISTENER processes is:		 $(($LOPno-1))" >> $LOGFILE_pre
echo "Count of CCMS processes is:		 $(($CCPno-1))" >> $LOGFILE_pre
echo "Count of SMD processes is:		 $(($SMDPno-1))" >> $LOGFILE_pre
echo "Count of LDAP processes is:		 $(($LPno-1))" >> $LOGFILE_pre
echo "Count of HOSTCTRL processesis:		 $(($HPno-1))" >> $LOGFILE_pre
echo "Count of webdisp processes is:		 $(($WPno+$WP2no-2))" >> $LOGFILE_pre
echo "Count of ALL Filesystems is:		 $(($FSno-1))" >> $LOGFILE_pre
echo "Count of INTERFACE Filesystems is:	 $IFSno" >> $LOGFILE_pre
echo "Count of LOCAL Filesystems is:		 $LFSno" >> $LOGFILE_pre
echo "Count of "$SID" Filesystems is:		 $SFSno" >> $LOGFILE_pre


echo "COMPLETE! Please check results in $LOGFILE_pre"
