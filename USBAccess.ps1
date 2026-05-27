####################################################################################################
#       Author: Anoop M C
#       Reviewer:    
#       Date: 04/01/2019
#       Description: USB access monitoring
#       What it does:  This script will monitor the USB access in ACSIND.COM domain.  send the mail 
#
####################################################################################################



import-module activedirectory
$date = get-date

$Header = @"
<style>
TABLE {border-width: 1px;border-style: solid;border-color: black;border-collapse: collapse;}
TH {border-width: 2px;padding: 3px;border-style: solid;border-color: black;background-color: #6495ED;}
TD {border-width: 2px;padding: 3px;border-style: solid;border-color: black;}
.odd  { background-color:#ffffff; }
.even { background-color:#dddddd; }
</style>
<title>
Title of my Report
</title>
"@

###############################
# Monitor Temporary USB access#
###############################

$users = Import-Csv "C:\ACSIND\USB\USB_Access_Temporary.csv"
If ($users.samaccountname.count -ne "0" ) 

{

$old1 = $users | ? {
                    ([System.DateTime]$_.date).AddDays($_.Duration) -le $date
                   } | select samaccountname, date, duration, GrantedBy, TicketNo

$old1 | % {
            Remove-ADGroupMember -Identity "USB_Enable_Temporary" -Members $_.samaccountname-Confirm:$false
          }

$users1 = $users | ? {
                       ([System.DateTime]$_.date).AddDays($_.Duration) -gt $date
                     } | select samaccountname, date, duration, GrantedBy, TicketNo

If ($old1.samaccountname.count -ne "0")

    {
      $users1 | export-csv "C:\ACSIND\USB\USB_Access_Temporary.csv"-NoTypeInformation
      $old1 | select samaccountname, date, duration, GrantedBy, TicketNo, @{n="DelDate";e={Get-Date -Format g}}
      $old1 | export-csv "C:\ACSIND\USB\USB_Access_Removed.csv"-NoTypeInformation -Append
     }
}

#########################################
# Compare Temporary USB access with list#
#########################################

$group =  Get-ADGroupMember -Identity "USB_Enable_Temporary"
$matchUsers = @()

$notMatchUsers = @()

foreach ($us in $group){
 if ($users.samaccountname -eq $us.samaccountname) {
        $matchUsers += $us
    } 
    else {

    $notMatchUsers += $us
    }
}

 
If ($notMatchUsers.samaccountname.count -ne "0") 
     {   
    
     $body = $notMatchUsers | select name, Samaccountname 
     
     $Rep = "<font face='tahoma' color='#cc2900' size='3'><strong>Found new Unauthorized Temporary USB access</strong></font>"
     $body = $body | ConvertTo-HTML -Head $Header -As Table -PreContent "<h2>$rep</h2>" | Out-String    
     }
 <#     
else {
    
    $results1 = "<p><font face='tahoma' color='#1e621e' size='4'><strong> All the Temporary USB access are authorized </strong></font></p>" 
    $body = $results1
}
#>  

##############################
# Monitor Complete USB access#
##############################

$group = Get-ADGroup -SearchBase "OU=USB_Access,OU=Groups,OU=SuperUsers,DC=acsind,DC=com" -Filter {samaccountname -ne "USB_Enable" -and samaccountname -ne "USB_Enable_Temporary"} -Properties samaccountname
$group = $group | select name, samaccountname

for ($x = 0 ; $x -lt $group.count ; $x = $x + 1)
    {
    $gro = $group.samaccountname[$x]

    $GMember = Get-ADGroupMember -Identity $gro
    $GM+= $GMember | select samaccountname, @{n="Group";e={$gro}}
    }

$UsersPer = Import-Csv "C:\ACSIND\USB\USB_Access_Permenent.csv"

$matchUSB = @()

$notMatchUSB = @()

foreach ($GMS in $GM){
                       if ($UsersPer.samaccountname -eq $GMS.samaccountname) 
                             {
                               $matchUSB += $GMS
                              } 
                     else    {

                               $notMatchUSB += $GMS
                              }
                      }
 
If ($notMatchUSB.samaccountname.count -ne "0") 
     {    
     $result1 = $notMatchUSB | select Samaccountname, group 
      
     $Rep = "<font face='tahoma' color='#cc2900' size='3'><strong>Found new Unauthorized Permanent USB access.</strong></font>"
     $body += $result1 | ConvertTo-HTML -Head $Header -As Table -PreContent "<h2>$rep</h2>" | Out-String    
     } 
<#
 else {
                
        $results2 = "<p><font face='tahoma' color='#1e621e' size='4'><strong>Permanent USB access are granted as per the allowed User Access List</strong></font></p>" 
        $body += $results2  
    }
    #>
   
#########################
# Multiple Group Members#
#########################

$dup = $GM.samaccountname | Group-Object | Where-Object {$_.Count -gt 1}

    If ($dup.name.count -ne "0") 
     {    
     $result3 = $dup | Select Name 
      
     $Redup = "<font face='tahoma' color='#cc2900' size='3'><strong>Below users/computers are member of multiple USB access Group</strong></font>"
     $body += $result3 | ConvertTo-HTML -Head $Header -As Table -PreContent "<h2>$Redup</h2>" | Out-String    
     } 

##########################################
# Monitoring "USB_Enable" Group's members#
##########################################

$group2 = Get-ADGroup -SearchBase "OU=USB_Access,OU=Groups,OU=SuperUsers,DC=acsind,DC=com" -Filter {samaccountname -ne "USB_Enable"} -Properties samaccountname
$group2 = $group2 | select name, samaccountname


$MGMember = Get-ADGroupMember -Identity USB_Enable
$MGM = $MGMember | select name, samaccountname

$matchGM = @()

$notMatchGM = @()

foreach ($MGMS in $MGM){
                       if ($group2.samaccountname -eq $MGMS.samaccountname) 
                             {
                               $matchGM += $MGMS
                              } 
                     else    {

                               $notMatchGM += $MGMS
                              }
                      } 

$notMatchGM | select name, Samaccountname

If ($notMatchGM.name.count -ne "0") 
     {    
     $result4 = $notMatchGM | select name, Samaccountname 
      
     $ReMGM = "<font face='tahoma' color='#cc2900' size='3'><strong>Please add below users/computers in the correct USB access group insted of adding to USB_Enable Group</strong></font>"
     $body += $result4 | ConvertTo-HTML -Head $Header -As Table -PreContent "<h2>$ReMGM</h2>" | Out-String    
     }
    

If ($body.count -ne "0") {
    
$head = @'
<style>
body { font-family:Tahoma;
       font-size:12pt; }
td, th { border:1px solid black; 
         border-collapse:collapse; }
th { color:white;
     background-color:black; }
table, tr, td, th { padding: 2px; margin: 0px }
table { margin-left:50px; }
</style>
'@

$bd = "<font face='tahoma' color='#003399' size='5'><strong>USB Access</strong></font>"
$body1 = ConvertTo-HTML -head $head -PostContent $body -Body "<center><h1><u>$bd</u></h1></center>" | Out-string

$PSEmailServer = "itoc-san-smtp.itocservices.com" # 10.138.112.12
$From = "NoReply_ACSIND_DirectoryServices@conduent.com"
$To = "Rajeevanand.Sivananthan@conduent.com", "jackson.thomas@conduent.com" , "vishnu.venugopal2@conduent.com" , "jijo.antony@conduent.com"
$Subj = "USB Access List"

Send-MailMessage -From $From -To $To -Subject $Subj -BodyAsHtml $body1
}


$shortdate = $date.ToString("MM-dd-yyyy")
$mailhtmlfile = "Monitoring_"
$body1 | Out-File -FilePath "C:\ACSIND\DailyMonitoringUsb-temp\$mailhtmlfile$shortdate.html"

<#
    Edit made by Arunkumar on 12-Oct-2021
    1. Edited Exchange server name
    2. Updated mail TO address

    Edited by Arunkumar on 05-June-2023
    1. Replaced the $PSEmailServer from "forwarder.mail.conduent.com" to "itoc-san-smtp.itocservices.com" # 10.138.112.12
#>