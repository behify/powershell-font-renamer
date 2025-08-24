# Font Renamer Script - Renames fonts with Family (Subfamily) (vVersion) structure
Add-Type -AssemblyName System.Drawing

function Get-FontInfo {
    param([string]$FontPath)
    
    try {
        $fontCollection = New-Object System.Drawing.Text.PrivateFontCollection
        $fontCollection.AddFontFile($FontPath)
        
        if ($fontCollection.Families.Count -eq 0) {
            return $null
        }
        
        $fontFamily = $fontCollection.Families[0]
        $fileName = [System.IO.Path]::GetFileNameWithoutExtension($FontPath)
        
        # Default values
        $fontInfo = @{
            Family = $fontFamily.Name
            Subfamily = "Regular"
            Version = "1.0"
        }
        
        # Try to extract version from font metadata or filename patterns
        try {
            # Look for version patterns in filename
            if ($fileName -match "(?i)version?[_\-\s]*(\d+\.?\d*)") {
                $fontInfo.Version = $matches[1]
            }
            elseif ($fileName -match "(?i)v[_\-\s]*(\d+\.?\d*)") {
                $fontInfo.Version = $matches[1]
            }
            elseif ($fileName -match "\b(\d+\.\d+)\b") {
                $fontInfo.Version = $matches[1]
            }
            elseif ($fileName -match "\b(\d+)\b" -and $matches[1] -match "^\d{1,2}$") {
                $fontInfo.Version = $matches[1] + ".0"
            }
            
            # Try to read actual font version from font tables (basic attempt)
            $bytes = [System.IO.File]::ReadAllBytes($FontPath)
            if ($bytes.Length -gt 100) {
                # Look for version string in font data (simplified approach)
                $fontString = [System.Text.Encoding]::ASCII.GetString($bytes)
                if ($fontString -match "Version\s+(\d+\.\d+)") {
                    $fontInfo.Version = $matches[1]
                }
            }
        }
        catch {
            # Keep default version if extraction fails
        }
        
        # Detect subfamily from filename (case-insensitive)
        $fileNameLower = $fileName.ToLower()
        
        # Check for combinations first
        if ($fileNameLower -match "bolditalic|bold.*italic|italic.*bold") {
            $fontInfo.Subfamily = "Bold Italic"
        }
        elseif ($fileNameLower -match "lightitalic|light.*italic|italic.*light") {
            $fontInfo.Subfamily = "Light Italic"
        }
        elseif ($fileNameLower -match "mediumitalic|medium.*italic|italic.*medium") {
            $fontInfo.Subfamily = "Medium Italic"
        }
        elseif ($fileNameLower -match "thinitalic|thin.*italic|italic.*thin") {
            $fontInfo.Subfamily = "Thin Italic"
        }
        elseif ($fileNameLower -match "blackitalic|black.*italic|italic.*black") {
            $fontInfo.Subfamily = "Black Italic"
        }
        # Single styles
        elseif ($fileNameLower -match "bold") {
            $fontInfo.Subfamily = "Bold"
        }
        elseif ($fileNameLower -match "italic") {
            $fontInfo.Subfamily = "Italic"
        }
        elseif ($fileNameLower -match "light") {
            $fontInfo.Subfamily = "Light"
        }
        elseif ($fileNameLower -match "thin") {
            $fontInfo.Subfamily = "Thin"
        }
        elseif ($fileNameLower -match "medium") {
            $fontInfo.Subfamily = "Medium"
        }
        elseif ($fileNameLower -match "black") {
            $fontInfo.Subfamily = "Black"
        }
        elseif ($fileNameLower -match "regular") {
            $fontInfo.Subfamily = "Regular"
        }
        elseif ($fileNameLower -match "semibold") {
            $fontInfo.Subfamily = "SemiBold"
        }
        elseif ($fileNameLower -match "extrabold") {
            $fontInfo.Subfamily = "ExtraBold"
        }
        elseif ($fileNameLower -match "ultralight") {
            $fontInfo.Subfamily = "UltraLight"
        }
        
        # Clean invalid characters
        $fontInfo.Family = $fontInfo.Family -replace '[\\/:*?"<>|]', ''
        $fontInfo.Subfamily = $fontInfo.Subfamily -replace '[\\/:*?"<>|]', ''
        $fontInfo.Version = $fontInfo.Version -replace '[\\/:*?"<>|]', ''
        
        return $fontInfo
    }
    catch {
        Write-Error "Error processing font: $($_.Exception.Message)"
        return $null
    }
}

function Rename-Fonts {
    param(
        [string]$Path = (Get-Location).Path,
        [switch]$WhatIf = $false
    )
    
    $fontExtensions = @("*.ttf", "*.otf", "*.woff", "*.woff2", "*.fon", "*.ttc")
    $timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $logFile = Join-Path $Path "FontRenamer_Log_$timestamp.txt"
    $processedFolder = Join-Path $Path "Processed_Fonts"
    
    # Create processed folder if not in simulation mode
    if (-not $WhatIf) {
        if (-not (Test-Path $processedFolder)) {
            New-Item -Path $processedFolder -ItemType Directory | Out-Null
        }
    }
    
    # Initialize log file
    $logHeader = @"
Font Renamer Log - $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
Directory: $Path
Processed Folder: $processedFolder
Mode: $(if($WhatIf){"SIMULATION"}else{"EXECUTION"})
============================================

"@
    
    $logHeader | Out-File -FilePath $logFile -Encoding UTF8
    
    function Write-Log {
        param([string]$Message, [string]$Color = "White")
        Write-Host $Message -ForegroundColor $Color
        $Message | Out-File -FilePath $logFile -Append -Encoding UTF8
    }
    
    Write-Log "Processing fonts in: $Path" "Green"
    
    $processedCount = 0
    $errorCount = 0
    $skippedCount = 0
    
    foreach ($extension in $fontExtensions) {
        $fonts = Get-ChildItem -Path $Path -Filter $extension -File
        
        foreach ($font in $fonts) {
            Write-Log "`nProcessing: $($font.Name)" "Cyan"
            
            $fontInfo = Get-FontInfo -FontPath $font.FullName
            
            if ($null -eq $fontInfo) {
                Write-Log "  ERROR: Cannot extract font info - Skipped" "Red"
                $errorCount++
                continue
            }
            
            $newName = "$($fontInfo.Family) ($($fontInfo.Subfamily)) (v$($fontInfo.Version))$($font.Extension)"
            Write-Log "  Detected: Family='$($fontInfo.Family)', Subfamily='$($fontInfo.Subfamily)', Version='$($fontInfo.Version)'" "Gray"
            
            if ($font.Name -eq $newName) {
                Write-Log "  SKIPPED: No change needed" "Yellow"
                $skippedCount++
                
                # Move unchanged files to processed folder too
                if ($WhatIf) {
                    Write-Log "  SIMULATION: Would move unchanged file to: $processedFolder" "Magenta"
                }
                else {
                    try {
                        $finalPath = Join-Path $processedFolder $font.Name
                        Move-Item -Path $font.FullName -Destination $finalPath
                        Write-Log "  MOVED: Unchanged file moved to: $finalPath" "Yellow"
                    }
                    catch {
                        Write-Log "  ERROR: Failed to move unchanged file - $($_.Exception.Message)" "Red"
                        $errorCount++
                    }
                }
                continue
            }
            
            $newPath = Join-Path $Path $newName
            
            if (Test-Path $newPath) {
                Write-Log "  ERROR: Target file already exists: $newName" "Red"
                $errorCount++
                continue
            }
            
            if ($WhatIf) {
                Write-Log "  SIMULATION: Would rename to: $newName" "Magenta"
                Write-Log "  SIMULATION: Would move to: $processedFolder" "Magenta"
                $processedCount++
            }
            else {
                try {
                    # Rename the file first
                    Rename-Item -Path $font.FullName -NewName $newName
                    $renamedPath = Join-Path $Path $newName
                    
                    # Move to processed folder
                    $finalPath = Join-Path $processedFolder $newName
                    Move-Item -Path $renamedPath -Destination $finalPath
                    
                    Write-Log "  SUCCESS: Renamed and moved to: $finalPath" "Green"
                    $processedCount++
                }
                catch {
                    Write-Log "  ERROR: Rename/Move failed - $($_.Exception.Message)" "Red"
                    $errorCount++
                }
            }
        }
    }
    
    # Final report
    Write-Log "`n=== SUMMARY ===" "Blue"
    Write-Log "Total fonts found: $($processedCount + $skippedCount + $errorCount)" "White"
    Write-Log "Renamed and moved: $processedCount" "Green"
    Write-Log "Moved unchanged: $skippedCount" "Yellow"
    Write-Log "Errors (remained in original folder): $errorCount" "Red"
    
    if ($WhatIf) {
        Write-Log "`nThis was a SIMULATION. Remove -WhatIf to apply changes." "Yellow"
        Write-Log "All processed fonts would be moved to: $processedFolder" "Yellow"
        Write-Log "Only error fonts would remain in: $Path" "Yellow"
    }
    else {
        if (($processedCount + $skippedCount) -gt 0) {
            Write-Log "`nAll processed fonts moved to: $processedFolder" "Cyan"
            Write-Log "Only fonts with errors remain in: $Path" "Cyan"
        }
    }
    
    Write-Log "`nLog file saved: $logFile" "Cyan"
}

function Show-Help {
    Write-Host "Font Renamer Script" -ForegroundColor Blue
    Write-Host ""
    Write-Host "Commands:"
    Write-Host "  Rename-Fonts                   # Process current directory"
    Write-Host "  Rename-Fonts -WhatIf          # Simulation mode"
    Write-Host "  Rename-Fonts -Path 'C:\Fonts' # Process specific directory"
    Write-Host "  Show-Help                     # Show this help"
    Write-Host ""
    Write-Host "Supported: .ttf, .otf, .woff, .woff2"
    Write-Host "Output format: Family (Subfamily) (vVersion).ext"
    Write-Host ""
    Write-Host "All valid fonts moved to Processed folder, only problematic fonts remain"
    Write-Host "Example: Arial-Bold.ttf -> Arial (Bold) (v1.0).ttf -> Moved to Processed folder"
}

# Main execution
Write-Host "Font Renamer Script Loaded" -ForegroundColor Blue
Write-Host "Type 'Show-Help' for usage information" -ForegroundColor Gray
Write-Host "Type 'Rename-Fonts -WhatIf' to simulate" -ForegroundColor Gray
Write-Host "Type 'Rename-Fonts' to execute" -ForegroundColor Gray