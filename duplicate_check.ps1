$targetDir = Get-Location
$outputFile = Join-Path $targetDir "duplicate_file.txt"

[Console]::WriteLine("Target: $targetDir")
[Console]::WriteLine("Calculating Hash...")

# Recursively retrieve files, calculate their hashes using certutil, and convert them into objects
$fileList = Get-ChildItem -Path $targetDir -Recurse | Where-Object { -not $_.PSIsContainer } | ForEach-Object {
    $filePath = $_.FullName
    
    $certUtilOutput = certutil -hashfile "$filePath" SHA256 2>&1
    if ($LASTEXITCODE -eq 0) {
        $hashStr = ($certUtilOutput[1] -replace '\s', '').ToLower()
        
        $obj = New-Object PSObject
        $obj | Add-Member NoteProperty Hash $hashStr
        $obj | Add-Member NoteProperty Path $filePath
        $obj
    }
}

[Console]::WriteLine("The hash calculation is complete. Detecting duplicates...")

# Extract duplicates by sorting and grouping by hash values
$duplicates = $fileList | Sort-Object Hash | Group-Object Hash | Where-Object { $_.Count -gt 1 }

$output = New-Object System.Text.StringBuilder
[void]$output.AppendLine("=== Result ===")
[void]$output.AppendLine("Target: $targetDir")
[void]$output.AppendLine("--------------------------------------------------")

if ($duplicates) {
    foreach ($group in $duplicates) {
        [void]$output.AppendLine("SHA256 hash: $($group.Name) (Match: $($group.Count)File(s))")
        foreach ($item in $group.Group) {
            [void]$output.AppendLine("    $($item.Path)")
        }
        [void]$output.AppendLine("")
    }
    [Console]::WriteLine("Duplicate files have been detected. Please review the results.")

    # Output to text
    $output.ToString() | Out-File -FilePath $outputFile -Encoding Default

    [Console]::WriteLine("Process completed.")
    [Console]::WriteLine("Out: $outputFile")
} else {
    if (Test-Path $outputFile) {
        Remove-Item $outputFile
    }

    [Console]::WriteLine("No duplicate files were found.")
}
