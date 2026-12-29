param(
    [string]$TargetsJson,
    [int]$IntervalMs = 500
)

$ErrorActionPreference = 'Stop'

$targets = [ordered]@{}
if ($TargetsJson) {
    $parsed = $TargetsJson | ConvertFrom-Json
    foreach ($prop in $parsed.PSObject.Properties) {
        $targets[$prop.Name] = [int]$prop.Value
    }
}

$epoch = [DateTime]'1970-01-01T00:00:00Z'

while ($true) {
    $wallMs = [long](([DateTime]::UtcNow - $epoch).TotalMilliseconds)
    $targetRows = [ordered]@{}
    $gpuRows = [ordered]@{}

    $gpuSample = $null
    $gpuSupported = $true
    try {
        $gpuSample = Get-Counter -Counter @(
            '\GPU Engine(*)\Utilization Percentage',
            '\GPU Process Memory(*)\Dedicated Usage',
            '\GPU Process Memory(*)\Shared Usage'
        ) -ErrorAction Stop
    } catch {
        $gpuSupported = $false
    }

    foreach ($role in @($targets.Keys)) {
        $procId = [int]$targets[$role]
        $proc = $null
        try {
            $proc = Get-Process -Id $procId -ErrorAction Stop
        } catch {
            $proc = $null
        }
        if ($null -eq $proc) {
            $targetRows[$role] = [ordered]@{
                pid     = $procId
                cpu_s   = $null
                rss_mib = $null
            }
            continue
        }

        $cpuSeconds = $null
        if ($null -ne $proc.CPU) {
            $cpuSeconds = [math]::Round([double]$proc.CPU, 4)
        }
        $targetRows[$role] = [ordered]@{
            pid     = $procId
            cpu_s   = $cpuSeconds
            rss_mib = [math]::Round([double]$proc.WorkingSet64 / 1MB, 3)
        }

        if (-not $gpuSupported) {
            continue
        }

        $engines = @{}
        $dedicated = 0.0
        $shared = 0.0
        if ($null -ne $gpuSample) {
            $prefix = 'pid_' + $procId + '_'
            foreach ($sample in $gpuSample.CounterSamples) {
                $instance = [string]$sample.InstanceName
                if (-not $instance.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                    continue
                }
                $path = ([string]$sample.Path).ToLowerInvariant()
                $value = [double]$sample.CookedValue
                if ($path -like '*utilization percentage*') {
                    if ($instance -match 'engtype_([a-z0-9]+)') {
                        $type = $Matches[1]
                        if ($engines.ContainsKey($type)) {
                            $engines[$type] += $value
                        } else {
                            $engines[$type] = $value
                        }
                    }
                } elseif ($path -like '*dedicated usage*') {
                    $dedicated += $value
                } elseif ($path -like '*shared usage*') {
                    $shared += $value
                }
            }
        }

        $engineOut = [ordered]@{}
        $maxPct = 0.0
        foreach ($key in @($engines.Keys | Sort-Object)) {
            $sum = [math]::Round([double]$engines[$key], 3)
            $engineOut[$key] = $sum
            if ($sum -gt $maxPct) {
                $maxPct = $sum
            }
        }
        $gpuRows[$role] = [ordered]@{
            engines_pct    = $engineOut
            max_pct        = [math]::Round($maxPct, 3)
            dedicated_mib  = [math]::Round($dedicated / 1MB, 3)
            shared_mib     = [math]::Round($shared / 1MB, 3)
        }
    }

    $payload = [ordered]@{
        wall_ms       = $wallMs
        targets       = $targetRows
        gpu           = $gpuRows
        gpu_supported = $gpuSupported
    }
    [Console]::Out.WriteLine(($payload | ConvertTo-Json -Depth 6 -Compress))
    [Console]::Out.Flush()
    Start-Sleep -Milliseconds $IntervalMs
}
