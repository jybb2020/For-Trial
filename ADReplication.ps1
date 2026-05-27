
#############################################################################
#       Author: Anoop M C
#       Reviewer:    
#       Date: 03/03/2019
#       Description: AD Replication Status
#       What it does:  This script reports the Replication status of ACSIND.COM domain.
#
#############################################################################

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

######## Check Replication Status #############


$workfile = Invoke-Command -ComputerName BLR-ETS-VDC02.acsind.com -ScriptBlock { repadmin.exe /showrepl * /csv }

$results = ConvertFrom-Csv -InputObject $workfile 
$result1 = $results | where { $_.'Number of Failures' -ne '0'}
#$results1 = $results1 | where {$_.'Number of Failures' -gt 1 }

if ($result1 -ne $null ) {
    $Err = "<font face='tahoma' color='#cc2900' size='3'><strong>Replication Error</strong></font>"
    $results1 = $result1 | select "Source DSA", "Naming Context", "Destination DSA" ,"Number of Failures", "Last Failure Time", "Last Success Time", "Last Failure Status"
    $body = $results1 | select "Source DSA", "Naming Context", "Destination DSA" ,"Number of Failures", "Last Failure Time", "Last Success Time", "Last Failure Status" | ConvertTo-HTML -Head $Header -As Table -PreContent "<h2>$Err</h2>" | Out-String    

    } else {
    
    $results1 = "<font face='tahoma' color='#1e621e' size='4'><strong>Result: There were no Replication Errors</strong></font>" 
    $body = $results1
}
 
#$results = ConvertFrom-Csv -InputObject $workfile  
 
# $results = $results 
 
    $bdy = "<font face='tahoma' color='#404040' size='3'><strong>Replication Status</strong></font>"
    $results = $results | select "Source DSA", "Naming Context", "Destination DSA" ,"Number of Failures", "Last Failure Time", "Last Success Time", "Last Failure Status"
    $body+= $results | select "Source DSA", "Naming Context", "Destination DSA" ,"Number of Failures", "Last Failure Time", "Last Success Time", "Last Failure Status" | ConvertTo-HTML -Head $Header -As Table -PreContent "<h2>$bdy</h2>" | Out-String    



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
 

$bd = "<font face='tahoma' color='#003399' size='5'><strong>Active Directory Replication Checklist</strong></font>"
$body1 = ConvertTo-HTML -head $head -PostContent $body -Body "<center><h1><u>$bd</u></h1></center>" | Out-string



$PSEmailServer = "itoc-san-smtp.itocservices.com" # 10.138.112.12
$From = "NoReply_ACSIND_DirectoryServices@conduent.com"
$To = "Rajeevanand.Sivananthan@conduent.com", "DL-ITS-India-Server-Team@conduent.com"
$Subj = "Replication Status of ACSIND.COM Domain_$(Get-Date -Format 'dd/MM/yyyy')"

Send-MailMessage -From $From -To $To -Subject $Subj -BodyAsHtml $body1



<#
$emailFrom = "NoReply_ACSIND_DirectoryServices@conduent.com" 
$emailTo = "Anoop.ChellappanPillai@conduent.com"

$smtpserver= "smtprelay.acshcp.com" 
$smtp=new-object Net.Mail.SmtpClient($smtpServer)

$msg = new-object Net.Mail.MailMessage
$msg.From = $emailFrom
$msg.To.Add($emailTo)
$msg.IsBodyHTML = $true
$msg.subject="Forest Replication Status of ACSIND.COM Domain_$(Get-Date -Format 'dd_MM_yyyy')" 
$msg.Body = $s
$smtp.Send($msg)

#>

<#
    Edited by Arunkumar on 12-Oct-2021
    1. Edited PDC server name
    2. Updated exchange server fqdn

    Edited by Arunkumar on 05-June-2023
    1. Replaced the $PSEmailServer from "forwarder.mail.conduent.com" to "itoc-san-smtp.itocservices.com" # 10.138.112.12
#>