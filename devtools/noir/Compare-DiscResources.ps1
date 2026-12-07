param(
    [Parameter(Mandatory)][string]$Disc1,
    [Parameter(Mandatory)][string]$Disc2,
    [Parameter(Mandatory)][string]$GameDirectory
)

$ErrorActionPreference = 'Stop'

function Get-DiscResources([string]$Directory) {
    $root = (Get-Item -LiteralPath $Directory).FullName.TrimEnd('\') + '\'
    $resources = @{}
    Get-ChildItem -LiteralPath $root -File -Recurse |
        Where-Object Extension -In '.DIR', '.CST', '.SMK' |
        ForEach-Object {
            $relativePath = $_.FullName.Substring($root.Length)
            $resources[$relativePath] = $_
        }
    return $resources
}

$disc1Files = Get-DiscResources $Disc1
$disc2Files = Get-DiscResources $Disc2
$localFiles = Get-DiscResources $GameDirectory
$paths = @($disc1Files.Keys) + @($disc2Files.Keys)

foreach ($path in ($paths | Sort-Object -Unique)) {
    $first = $disc1Files[$path]
    $second = $disc2Files[$path]
    $local = $localFiles[$path]
    $firstHash = if ($first) { (Get-FileHash -LiteralPath $first.FullName).Hash }
    $secondHash = if ($second) { (Get-FileHash -LiteralPath $second.FullName).Hash }
    $localHash = if ($local) { (Get-FileHash -LiteralPath $local.FullName).Hash }

    [pscustomobject]@{
        Path = $path
        Disc1SHA256 = $firstHash
        Disc2SHA256 = $secondHash
        LocalSHA256 = $localHash
        ConflictingDiscs = [bool]($firstHash -and $secondHash -and $firstHash -ne $secondHash)
        MatchesDisc1 = [bool]($localHash -and $localHash -eq $firstHash)
        MatchesDisc2 = [bool]($localHash -and $localHash -eq $secondHash)
        Missing = !$local
    }
}
