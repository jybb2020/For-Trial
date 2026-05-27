##########################################################################################################
#       Author: Anoop M C
#       Reviewer:    
#       Date: 19/04/2019
#       Description: Service Accounts monitoring
#       What it does:  This script will monitor the service accounts in ACSIND.COM domain and send the mail 
#
##########################################################################################################


$Header = @"
<style>
TABLE {border-width: 1px;border-style: solid;border-color: black;border-collapse: collapse;}
TH {border-width: 2px;padding: 3px;border-style: solid;border-color: black;background-color: #6495ED;}
TD {border-width: 2px;padding: 3px;border-style: solid;border-color: black;}
.odd  { background-color:#ffffff; }
.even { background-color:#dddddd; }
</style>
"@

$progresspreference='silentlycontinue'
$ErrorActionPreference = 'silentlycontinue'
Import-Module ActiveDirectory

#################
# Monitoring SA #
#################

$SAs = Get-ADUser -filter {PasswordNeverExpires -eq $true} -Properties name
$SVSAs = Import-Csv "C:\ACSIND\ServiceAccounts\ServiceAccount.csv"

$matchSA = @()

$notMatchSA = @()

foreach ($SA in $SAS)
   {
    if ($SVSAs.samaccountname -eq $SA.samaccountname) 
         {
           $matchSA += $SA
         } 
    else {
           $notMatchSA += $SA
         }
   }


If ($notMatchSA.samaccountname.count -ne "0") 
     {    
       $body = $notMatchSA | select name, Samaccountname 
     
       $Rep = "<font face='tahoma' color='#cc2900' size='3'><strong>Found new Unauthorized Service Account</strong></font>"
       $body = $body | ConvertTo-HTML -Head $Header -As Table -PreContent "<h2>$rep</h2>" | Out-String    
     }


##############################
#Interative login not enabled
###############################

$SAIntlog = Get-ADGroupMember -Identity "ACSIND-ServiceAccounts"
$matchSAInt = @()
$notmatchSAInt = @()

foreach ($SAIL in $SAS)
                     {
                      if   ($SAIntlog.samaccountname -eq $SAIL.samaccountname)
                           {
                            $matchSAInt += $SAIL
                            }
                      else {
                            $notmatchSAInt +=$SAIL
                            }  
    
                     }

If ($notmatchSAInt.samaccountname.count -ne "0") 
   {    
       $IntLog = $notmatchSAInt | select name, Samaccountname 
     
       $RepIL = "<font face='tahoma' color='#cc2900' size='3'><strong> The Service Accounts which are not disabled Intractive Log on </strong></font>"
       $body += $IntLog | ConvertTo-HTML -Head $Header -As Table -PreContent "<h2>$repIL</h2>" | Out-String    
     }

################
#Sending E-mail
################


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

$bd = "<font face='tahoma' color='#003399' size='5'><strong>Monitoring Service Accounts</strong></font>"
$body1 = ConvertTo-HTML -head $head -PostContent $body -Body "<center><h1><u>$bd</u></h1></center>" | Out-string

$PSEmailServer = "itoc-san-smtp.itocservices.com" # 10.138.112.12
$From = "NoReply_ACSIND_DirectoryServices@conduent.com"
$To = "Rajeevanand.Sivananthan@conduent.com",  "arunkumar.pu@conduent.com" , "somesh.r@conduent.com"
$Subj = "Unauthorized Servicess Accounts"

Send-MailMessage -From $From -To $To -Subject $Subj -BodyAsHtml $body1
}

#$sas | select name, samaccountname, enabled | 
#export-csv "C:\ACSIND\ServiceAccounts\ServiceAccount_new.csv" -NoTypeInformation

<#
    Edit made by Arunkumar on 12-Oct-2021
    1. Edited Exchange server name
    2. Updated mail TO address

    Edited by Arunkumar on 05-June-2023
    1. Replaced the $PSEmailServer from "forwarder.mail.conduent.com" to "itoc-san-smtp.itocservices.com" # 10.138.112.12
#>