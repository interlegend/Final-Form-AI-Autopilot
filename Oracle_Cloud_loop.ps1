# Ampere VM Auto-Retry Script
# InterLegend's Final Form AI - Phase 0

$COMPARTMENT_ID = "ocid1.tenancy.oc1..aaaaaaaablzgff4d4yxnp337vdj7cgbt4bttf7dpinfvot5wtg2gswonftta"
$SUBNET_ID = "ocid1.subnet.oc1.ap-mumbai-1.aaaaaaaal2zveg4tkz3p2wyzk3kfe7n5hsklqwazxuywr42tlqfezqqqydda"
$IMAGE_ID = "ocid1.image.oc1.ap-mumbai-1.aaaaaaaaohman5szirc6pao66iw4xiyi7wrknar66xmy7t3hf7yxx7eoplqa"

Write-Host "🔥 AMPERE VM HUNT INITIATED 🔥" -ForegroundColor Green
Write-Host "Target: VM.Standard.A1.Flex | 4 OCPU | 24GB RAM | 200GB Storage" -ForegroundColor Cyan
Write-Host "Region: Mumbai (ap-mumbai-1)" -ForegroundColor Cyan
Write-Host "Press Ctrl+C to stop anytime`n" -ForegroundColor Yellow

$attempt = 1
$startTime = Get-Date

while ($true) {
    $elapsed = (Get-Date) - $startTime
    Write-Host "`n[Attempt $attempt] $(Get-Date -Format 'HH:mm:ss') | Elapsed: $($elapsed.ToString('hh\:mm\:ss'))" -ForegroundColor Cyan
    
    # Create temp JSON file (BOM-less for OCI CLI compatibility)
    $shapeConfigPath = Join-Path $env:TEMP "shape_config.json"
    '{"ocpus":4,"memoryInGBs":24}' | Set-Content -Path $shapeConfigPath -Encoding Ascii
    
    $result = oci compute instance launch `
        --compartment-id $COMPARTMENT_ID `
        --availability-domain "aAUE:AP-MUMBAI-1-AD-1" `
        --shape "VM.Standard.A1.Flex" `
        --shape-config "file://$($shapeConfigPath.Replace('\','/'))" `
        --image-id $IMAGE_ID `
        --subnet-id $SUBNET_ID `
        --assign-public-ip true `
        --boot-volume-size-in-gbs 200 `
        --display-name "InterLegend-AI-Brain" `
        --ssh-authorized-keys-file "$env:USERPROFILE\.ssh\oracle_vm_key.pub" `
        2>&1

    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "`n🎉🎉🎉 SUCCESS! AMPERE VM CREATED! 🎉🎉🎉" -ForegroundColor Green
        Write-Host "Your permanent 24/7 AI brain is now LIVE!" -ForegroundColor Green
        Write-Host "`n$result" -ForegroundColor White
        
        # Play a beep to notify
        [Console]::Beep(1000, 500)
        [Console]::Beep(1200, 500)
        [Console]::Beep(1500, 1000)
        
        break
    }
    
    $resultString = $result | Out-String
    
    if ($resultString -like "*OutOfCapacity*" -or $resultString -like "*out of capacity*" -or $resultString -like "*Out of host capacity*") {
        Write-Host "❌ Out of capacity in AD-1" -ForegroundColor Red
    } elseif ($resultString -like "*LimitExceeded*") {
        Write-Host "❌ Limit exceeded" -ForegroundColor Red
    } else {
        Write-Host "❌ Error occurred" -ForegroundColor Red
        Write-Host $resultString -ForegroundColor DarkRed
    }
    
    Write-Host "⏳ Retrying in 5 minutes... (Next attempt at $($(Get-Date).AddMinutes(5).ToString('HH:mm:ss')))" -ForegroundColor Yellow
    
    $attempt++
    Start-Sleep -Seconds 300
}

Write-Host "`n✅ Script completed after $attempt attempts" -ForegroundColor Green
Write-Host "Total time: $($elapsed.ToString('hh\:mm\:ss'))" -ForegroundColor Green

#92.4.86.237