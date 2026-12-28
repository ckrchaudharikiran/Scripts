#!/bin/ksh
###Postcheck script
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
echo "###POSTCHECK_SCRIPT###"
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
LOGFILE_post="/usr/sap/sapos_check/results/$SID-$serv-postcheck-$NOW-$hour-$min.log"
echo "ps -ef" >> $LOGFILE_post
ps -ef  >> $LOGFILE_post
Pno=`ps -ef|wc -l`
echo " "  >> $LOGFILE_post

echo "ps -ef|grep -i "$SID"adm" >> $LOGFILE_post
ps -ef|grep -i "$SID"adm  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
SPno=`ps -ef|grep -i "$SID"adm |wc -l`

echo "ps -ef|grep -i saprout" >> $LOGFILE_post
ps -ef|grep -i saprout  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
SRno=`ps -ef|grep -i saprout |wc -l`

echo "ps -ef|grep -i wily" >> $LOGFILE_post
ps -ef| grep -i wily  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
WIPno=`ps -ef| grep -i wily |wc -l`

echo "ps -ef|grep -i Introscope" >> $LOGFILE_post
ps -ef| grep -i Introscope  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
IPno=`ps -ef| grep -i Introscope |wc -l`

echo "ps -ef|grep -i ctm"  >> $LOGFILE_post
ps -ef| grep -i ctm  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
CTPno=`ps -ef| grep -i ctm|wc -l`

echo "ps -ef|grep -i lsnr"  >> $LOGFILE_post
ps -ef|grep -i lsnr  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
LOPno=`ps -ef|grep -i lsnr|wc -l`

echo "ps -ef|grep -i ccm"  >> $LOGFILE_post
ps -ef| grep -i ccm  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
CCPno=`ps -ef| grep -i ccm|wc -l`

echo "ps -ef|grep -i smd"  >> $LOGFILE_post
ps -ef| grep -i smd  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
SMDPno=`ps -ef| grep -i smd|wc -l`

echo "ps -ef|grep -i ldap"  >> $LOGFILE_post
ps -ef| grep -i ldap  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
LPno=`ps -ef| grep -i ldap | wc -l`

echo "ps -ef|grep -i hostct"  >> $LOGFILE_post
ps -ef| grep -i hostct  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
HPno=`ps -ef| grep -i hostct| wc -l`

echo "ps -ef|grep -i webdisp"  >> $LOGFILE_post
ps -ef| grep -i webdisp  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
WPno=`ps -ef| grep -i webdisp| wc -l`

echo "ps -ef|grep -i wd.sap"  >> $LOGFILE_post
ps -ef|grep -i wd.sap  >> $LOGFILE_post
echo " "  >> $LOGFILE_post
WP2no=`ps -ef|grep -i wd.sap| wc -l`

echo "grep -i $SID /etc/hosts"  >> $LOGFILE_post
grep -i $SID /etc/hosts  >> $LOGFILE_post
echo " "  >> $LOGFILE_post

echo "grep -i $serv /etc/hosts"  >> $LOGFILE_post
grep -i $serv /etc/hosts  >> $LOGFILE_post
echo " "  >> $LOGFILE_post

echo "ip a"  >> $LOGFILE_post
ip a | egrep "eth|inet" | grep -v ether | grep -v 127.0.0.1 | grep -v "1/128" >> $LOGFILE_post
echo " "  >>  $LOGFILE_post

if  [ "$os" = "Linux" ] ;  then
echo "df -h"  >> $LOGFILE_post
df -h  >> $LOGFILE_post
FSno=`df -h |wc -l`
echo " "  >> $LOGFILE_post

echo "df -h|grep -i interface"  >> $LOGFILE_post
df -h|grep -i interface  >> $LOGFILE_post
IFSno=`df -h|grep -i interface|wc -l`
echo " "  >> $LOGFILE_post

echo "df -h|grep -i local"  >> $LOGFILE_post
df -h|grep -i local  >> $LOGFILE_post
LFSno=`df -h|grep -i local|wc -l`
echo " "  >> $LOGFILE_post

echo "df -h|grep -i $SID"  >> $LOGFILE_post
df -h|grep -i $SID  >> $LOGFILE_post
SFSno=`df -h |grep -i $SID|wc -l`
echo " "  >> $LOGFILE_post
fi

if  [ "$os" = "AIX" ] ;  then
echo "df -g"  >> $LOGFILE_post
df -g  >> $LOGFILE_post
FSno=`df -g |wc -l`
echo " "  >> $LOGFILE_post

echo "df -g|grep -i interface"  >> $LOGFILE_post
df -g|grep -i interface  >> $LOGFILE_post
IFSno=`df -g|grep -i interface |wc -l`
echo " "  >> $LOGFILE_post

echo "df -g|grep -i local"  >> $LOGFILE_post
df -g|grep -i local  >> $LOGFILE_post
LFSno=`df -g|grep -i local|wc -l`
echo " "  >> $LOGFILE_post

echo "df -g |grep -i $SID"  >> $LOGFILE_post
df -g |grep -i $SID  >> $LOGFILE_post
SFSno=`df -g |grep -i $SID|wc -l`
echo " "  >> $LOGFILE_post
break
fi

echo ""
echo ""
echo "Gathering j2ee status might take a while. please wait..."

echo "" >> $LOGFILE_post
getjavastatus >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo ""

sid=`echo $SID | tr '[:upper:]' '[:lower:]'`
echo "su - "$sid"adm -c "R3trans -d"" >> $LOGFILE_post
su - "$sid"adm -c "R3trans -d" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo ""

echo "crontab-sidadm" >> $LOGFILE_post
echo "su - "$sid"adm -c ""crontab -l""" >> $LOGFILE_post
su - "$sid"adm -c "crontab -l" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo ""

echo "crontab-orasid" >> $LOGFILE_post
echo "su - ora"$sid" -c ""crontab -l""" >> $LOGFILE_post
su - ora"$sid" -c "crontab -l" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo ""

echo "crontab-sybsid" >> $LOGFILE_post
echo "su - syb"$sid" -c ""crontab -l""" >> $LOGFILE_post
su - syb"$sid" -c "crontab -l" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo ""

echo "crontab-root" >> $LOGFILE_post
echo "su - root -c "crontab -l"" >> $LOGFILE_post
crontab -l >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo "" >> $LOGFILE_post
echo ""

echo ""
echo "##### SUMMARY of processes and filesystems in postcheck #####" >> $LOGFILE_post
echo "Count of ALL processes is:		 $(($Pno-2))" >> $LOGFILE_post
echo "Count of "$SID"adm processes is:		 $(($SPno-1))" >> $LOGFILE_post
echo "Count of SAPROUTER processes is:		 $(($SRno-1))" >> $LOGFILE_post
echo "Count of WILY processes is:		 $(($IPno+$WIPno-2))" >> $LOGFILE_post
echo "Count of control-m processes is:		 $(($CTPno-1))" >> $LOGFILE_post
echo "Count of LISTENER processes is:		 $(($LOPno-1))" >> $LOGFILE_post
echo "Count of CCMS processes is:		 $(($CCPno-1))" >> $LOGFILE_post
echo "Count of SMD processes is:		 $(($SMDPno-1))" >> $LOGFILE_post
echo "Count of LDAP processes is:		 $(($LPno-1))" >> $LOGFILE_post
echo "Count of HOSTCTRL processesis:		 $(($HPno-1))" >> $LOGFILE_post
echo "Count of webdisp processes is:		 $(($WPno+$WP2no-2))" >> $LOGFILE_post
echo "Count of ALL Filesystems is:		 $(($FSno-1))" >> $LOGFILE_post
echo "Count of INTERFACE Filesystems is:	 $IFSno" >> $LOGFILE_post
echo "Count of LOCAL Filesystems is:		 $LFSno" >> $LOGFILE_post
echo "Count of "$SID" Filesystems is:		 $SFSno" >> $LOGFILE_post


echo "COMPLETE! Please check results in $LOGFILE_post"
