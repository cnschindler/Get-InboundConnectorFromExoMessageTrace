[cmdletbinding()]
Param
(
    [string]$Sender,
    [string]$Recipient,
    [string]$Subject,
    [dateTime]$StartDate,
    [dateTime]$EndDate,
    [ValidateSet("contains", "startswith", "endswith")]
    $SubjectFilterType

)

if ($Subject -and -Not $SubjectFilterType)
{
    Write-Warning -Message "If you use the 'Subject' parameter, please also specify 'SubjectFilterType'"
    Exit
}

if ($Startdate -and -Not $Enddate)
{
    Write-Warning -Message "If you use the 'StartDate' parameter, please also specify 'EndDate'"
    Exit
}

if ($Enddate -and -Not $Startdate)
{
    Write-Warning -Message "If you use the 'EndDate' parameter, please also specify 'StartDate'"
    Exit
}

# Initialize parameter hashtable
$ValidParameters = @{}

# Add only parameters specified by the user to the Validparameters Hashtable
foreach ($Entry in $PSBoundParameters.GetEnumerator())
{
    # Add the propertyname and it's value to the hashtable
    $ValidParameters.Add($Entry.Key,$Entry.Value)
}

$TraceDetail = Get-MessageTraceV2 @ValidParameters | Get-MessageTraceDetailV2 -Event Receive

if ($TraceDetail)
{
    $ConnectorData = $TraceDetail.data.split(";") | Where-Object {$_ -match "InboundConnectorData"}

    if ($ConnectorData)
    {
        $Name = $ConnectorData.Replace("'S:","").Split("=")[-1]
        Write-Host -ForegroundColor Green -Object "`nReceiving Inbound Connector Name is: $($Name).`n"
    }

    Else
    {
        Write-Warning -Message "No specific connector data was found."
    }
}

Else
{
    Write-Warning -Message "No Events with the specified criteria were found."
}