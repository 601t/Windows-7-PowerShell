$targetDir = Get-Location
$outputFile = Join-Path $targetDir "filelist.txt"
$scriptName = $MyInvocation.MyCommand.Name

[Console]::WriteLine("Target: $targetDir")
[Console]::WriteLine("Recursively scanning files and sorting them by filename...")

# Recursively retrieve files and sort them by name
$fileList = Get-ChildItem -Path $targetDir -Recurse | Where-Object { -not $_.PSIsContainer } | Sort-Object Name

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("=== By filename ===")
[void]$sb.AppendLine("Target: $targetDir")
[void]$sb.AppendLine("--------------------------------------------------")
[void]$sb.AppendLine("")

$count = 0
foreach ($item in $fileList) {
    $fileName = $item.Name
    $filePath = $item.FullName
    
    # Exclude the script itself, output files, and other administrative scripts
    if ($fileName -ne "filelist.txt" -and 
        $fileName -ne "duplicate_file.txt" -and 
        $fileName -ne "duplicate_check.bat" -and 
        $fileName -ne "duplicate_check.ps1" -and 
        $fileName -ne "get_filelist.bat" -and 
        $fileName -ne $scriptName) {
        
        [void]$sb.AppendLine("$fileName`t$filePath")
        $count++
    }
}

# Output to text
$sb.ToString() | Out-File -FilePath $outputFile -Encoding Default

[Console]::WriteLine("Process completed (Total: $count)。")
[Console]::WriteLine("Out: $outputFile")
