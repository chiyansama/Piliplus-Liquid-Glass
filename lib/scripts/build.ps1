param(
    [string]$Arg = ''
)

try {
    $versionName = $null

    $versionCode = [int](git rev-list --count HEAD).Trim()

    $commitHash = (git rev-parse HEAD).Trim()

    $updatedContent = foreach ($line in (Get-Content -Path 'pubspec.yaml' -Encoding UTF8)) {
        if ($line -match '^\s*version:\s*([\d\.]+)') {
            $versionName = $matches[1]
            if ($Arg -eq 'android') {
                $versionName += '-' + $commitHash.Substring(0, 9)
            }
            "version: $versionName+$versionCode"
        }
        else {
            $line
        }
    }

    if ($null -eq $versionName) {
        throw 'version not found'
    }

    $updatedContent | Set-Content -Path 'pubspec.yaml' -Encoding UTF8

    # Fork release version (e.g. 2.2.2-pre2-L1.1 -> 2.2.2.1.1) is set in the iOS xcconfig
    # because iOS only accepts dot-separated numeric version strings. Keep the in-app
    # version name aligned with CFBundleShortVersionString / CFBundleVersion.
    $iosVersionMatch = Select-String -Path 'ios/Flutter/Release.xcconfig' -Pattern '^\s*FLUTTER_BUILD_NAME\s*=\s*([\d\.]+)' | Select-Object -First 1
    if ($null -ne $iosVersionMatch) {
        $versionName = $iosVersionMatch.Matches[0].Groups[1].Value
    }

    # GitHub release tag of this fork, shown on the About page
    $releaseMatch = Select-String -Path 'ios/Flutter/Release.xcconfig' -Pattern '^\s*FORK_RELEASE\s*=\s*(\S+)' | Select-Object -First 1
    $releaseTag = if ($null -ne $releaseMatch) { $releaseMatch.Matches[0].Groups[1].Value } else { '' }

    $baseMatch = Select-String -Path 'ios/Flutter/Release.xcconfig' -Pattern '^\s*UPSTREAM_BASE_TIME\s*=\s*(\d+)' | Select-Object -First 1
    $upstreamTime = if ($null -ne $baseMatch) { [int]$baseMatch.Matches[0].Groups[1].Value } else { 0 }

    $buildTime = [int]([DateTimeOffset]::Now.ToUnixTimeSeconds())

    $data = @{
        'pili.release' = $releaseTag
        'pili.upstream' = $upstreamTime
        'pili.name' = $versionName
        'pili.code' = $versionCode
        'pili.hash' = $commitHash
        'pili.time' = $buildTime
    }

    $data | ConvertTo-Json -Compress | Out-File 'pili_release.json' -Encoding UTF8

    Add-Content -Path $env:GITHUB_ENV -Value "version=$versionName+$versionCode"
}
catch {
    Write-Error "Prebuild Error: $($_.Exception.Message)"
    exit 1
}