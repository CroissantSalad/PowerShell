# Work Hours Calculator with Auto-Start from Last Boot

# Get last startup event (6005)
$bootEvent = Get-WinEvent -FilterHashtable @{LogName='System'; Id=6005} -MaxEvents 1
$startTime = $bootEvent.TimeCreated

Write-Host "Detected PC startup time: $startTime"

# Ask for end + break
$end   = Read-Host "Enter end time (HH:mm, 24h format)"
$break = Read-Host "Enter break length in minutes"

# Convert to DateTime
$endTime = [DateTime]::ParseExact($end, "HH:mm", $null)

# Calculate total
$workDuration = $endTime - $startTime
$breakTime    = [TimeSpan]::FromMinutes([double]$break)
$netDuration  = $workDuration - $breakTime

# Output
$decimalHours = [Math]::Round($netDuration.TotalHours, 2)

Write-Host "`n==== Work Time Report ===="
Write-Host "Start:  $startTime"
Write-Host "End:    $endTime"
Write-Host "Break:  $break minutes"
Write-Host "Net Time: $($netDuration.Hours)h $($netDuration.Minutes)m [$decimalHours hours in decimal]"

# Compare with required hours (8.26h)
$requiredHours = 8.26
$diff = $decimalHours - $requiredHours
$diffRounded = [Math]::Round($diff, 2)


if ($diff -ge 0) {
    Write-Host "Overtime: +$diffRounded"
} else {
    #Write-Host "Still need: $diffRounded"

     # Calculate required leave time
    $neededHours   = $requiredHours - $decimalHours
    $neededMinutes = [Math]::Round($neededHours * 60)

    # Time needed left in minutes, if requiredHours not met
    $neededMinutes = [Math]::Round(($requiredHours - $decimalHours) * 60)
    if ($neededMinutes -gt 0) {
        Write-Host "Still need: $neededMinutes minutes"
        Write-Host "Due: $diffRounded"
    }

    $leaveTime = $endTime.AddMinutes($neededMinutes)
    Write-Host "You should leave at: $($leaveTime.ToString('HH:mm')) to reach 8.26h"

}
