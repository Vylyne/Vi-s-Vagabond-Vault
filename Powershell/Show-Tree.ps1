function Show-Tree {
    param(
        [Parameter(Mandatory=$false)]
        [string]$Path = (Get-Location).Path,
        [int]$Depth = 0,
        [Parameter(Mandatory=$false)]
        [string[]]$ExcludeDirectory = @(),
        [Parameter(Mandatory=$false)]
        [string[]]$IncludeExtension = @(),
        [Parameter(Mandatory=$false)]
        [switch]$DirectoryOnly,
        [Parameter(Mandatory=$false)]
        [string]$IndentationPrefix = "" # NEW: Tracks the vertical lines from parent calls
    )

    # 1. Get and filter items
    $items = Get-ChildItem -Path $Path -Force -Exclude '.' , '..' | Sort-Object PSIsContainer, Name
    
    $filteredItems = @()
    foreach ($item in $items) {
        # Check exclusion for directories
        if ($item.PSIsContainer -and $ExcludeDirectory -contains $item.Name) { continue }

        # Check Directory Only flag
        if ($DirectoryOnly -and -not $item.PSIsContainer) { continue }

        # Check File Extension Filtering (only applies to files, and only if DirectoryOnly is false)
        if (-not $DirectoryOnly -and -not $item.PSIsContainer -and $IncludeExtension.Count -gt 0) {
            $extensionMatch = $IncludeExtension -contains $item.Extension.TrimStart('.')
            if (-not $extensionMatch) { continue }
        }
        
        $filteredItems += $item
    }

    # 2. Iterate and Display
    for ($i = 0; $i -lt $filteredItems.Count; $i++) {
        $item = $filteredItems[$i]
        $isLast = ($i -eq ($filteredItems.Count - 1))

        # Determine the visual branching characters
        $branch = if ($isLast) { "└── " } else { "├── " }
        Write-Host "$IndentationPrefix$branch$($item.Name)"

        # 3. Recursion: ONLY recurse on directories
        if ($item.PSIsContainer) {
            # Build the new IndentationPrefix for the next level
            # If the current item is the LAST, the next level gets four spaces (no vertical line)
            # If the current item is NOT the last, the next level gets a vertical line (│   )
            $nextPrefix = if ($isLast) { "$IndentationPrefix    " } else { "$IndentationPrefix│   " }

            Show-Tree -Path $item.FullName -Depth ($Depth + 1) `
                      -ExcludeDirectory $ExcludeDirectory `
                      -IncludeExtension $IncludeExtension `
                      -DirectoryOnly:$DirectoryOnly `
                      -IndentationPrefix $nextPrefix # Pass the calculated prefix
        }
    }
}
