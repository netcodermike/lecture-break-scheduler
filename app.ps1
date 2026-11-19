param([Parameter(Mandatory=$true, Position=0)][string] $InputPath)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Invoke-Analysis($Payload) {
 foreach($key in @('totalMinutes','blocks','breakMinutes')){if($null -eq $Payload[$key] -or $Payload[$key] -isnot [long] -and $Payload[$key] -isnot [int]){throw 'Use integer minute and block values'}}
 $total=$Payload.totalMinutes;$blocks=$Payload.blocks;$pause=$Payload.breakMinutes
 if($blocks -lt 1 -or $blocks -gt 1000 -or $pause -lt 0 -or $total -lt 1){throw 'Invalid schedule bounds'}
 $study=$total-($blocks-1)*$pause;if($study -lt $blocks){throw 'The breaks leave insufficient study time'}
 $base=[math]::Floor($study/$blocks);$remaining=$study%$blocks;$lengths=@();$schedule=@();$offset=0
 for($i=0;$i -lt $blocks;$i++){ $length=$base;if($i -lt $remaining){$length++};$lengths+=,[long]$length;$schedule+=@{startMinute=$offset;endMinute=$offset+$length};$offset+=$length+$pause }
 @{studyMinutes=$study;blockMinutes=$lengths;schedule=$schedule}
}

try {
    $payload = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json -AsHashtable
    if ($payload -isnot [System.Collections.IDictionary]) { throw 'Input must be a JSON object' }
    Invoke-Analysis $payload | ConvertTo-Json -Depth 30 -Compress
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}
