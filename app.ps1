param([Parameter(Mandatory=$true, Position=0)][string] $InputPath)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Invoke-Analysis($Payload) {
    foreach ($key in 'totalMinutes', 'blocks', 'breakMinutes') {
        if ($Payload[$key] -isnot [long] -and $Payload[$key] -isnot [int]) {
            throw 'Use integer minute and block values'
        }
    }
    $total = [long]$Payload.totalMinutes
    $blocks = [long]$Payload.blocks
    $pause = [long]$Payload.breakMinutes
    if ($blocks -lt 1 -or $blocks -gt 1000 -or $pause -lt 0 -or $total -lt 1) {
        throw 'Invalid schedule bounds'
    }
    $breakTime = [decimal]$pause * ($blocks - 1)
    if ($breakTime -gt $total - $blocks) { throw 'The breaks leave insufficient study time' }
    $study = $total - [long]$breakTime
    $remaining = 0L
    $base = [Math]::DivRem($study, $blocks, [ref]$remaining)
    $lengths = [System.Collections.Generic.List[long]]::new()
    $schedule = [System.Collections.Generic.List[object]]::new()
    $breaks = [System.Collections.Generic.List[object]]::new()
    $offset = 0L
    for ($i = 0; $i -lt $blocks; $i++) {
        $length = $base
        if ($i -lt $remaining) { $length++ }
        $end = $offset + $length
        $lengths.Add($length)
        $schedule.Add([ordered]@{ startMinute = $offset; endMinute = $end })
        $offset = $end
        if ($pause -gt 0 -and $i + 1 -lt $blocks) {
            $offset += $pause
            $breaks.Add([ordered]@{ startMinute = $end; endMinute = $offset })
        }
    }
    [ordered]@{ studyMinutes = $study; blockMinutes = $lengths.ToArray()
        schedule = $schedule.ToArray(); breaks = $breaks.ToArray() }
}

try {
    $payload = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json -AsHashtable -NoEnumerate
    if ($payload -isnot [System.Collections.IDictionary]) { throw 'Input must be a JSON object' }
    Invoke-Analysis $payload | ConvertTo-Json -Depth 30 -Compress
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}
