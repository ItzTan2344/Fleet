# Embeds an .ico file into a Windows executable as RT_GROUP_ICON #1 so Explorer, the taskbar and the window use it.
param(
    [Parameter(Mandatory)][string]$Exe,
    [Parameter(Mandatory)][string]$Icon
)
$ErrorActionPreference = 'Stop'

$exePath = (Resolve-Path $Exe).Path
$icoBytes = [IO.File]::ReadAllBytes((Resolve-Path $Icon).Path)
if ($icoBytes.Length -lt 6) { throw "Invalid icon file: $Icon" }
$count = [BitConverter]::ToUInt16($icoBytes, 4)
if ($count -eq 0 -or $icoBytes.Length -lt 6 + 16 * $count) { throw "Invalid icon directory: $Icon" }

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class Win32Icon {
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr BeginUpdateResourceW(string pFileName, bool bDeleteExistingResources);

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool UpdateResourceW(IntPtr hUpdate, IntPtr lpType, IntPtr lpName, ushort wLanguage, byte[] lpData, uint cbData);

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool EndUpdateResourceW(IntPtr hUpdate, bool fDiscard);
}
"@

$RT_ICON = [IntPtr]3
$RT_GROUP_ICON = [IntPtr]14
$handle = [Win32Icon]::BeginUpdateResourceW($exePath, $false)
if ($handle -eq [IntPtr]::Zero) { throw "BeginUpdateResourceW failed for $exePath (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))" }

$ok = $false
try {
    $group = New-Object byte[] (6 + 14 * $count)
    [Array]::Copy($icoBytes, 0, $group, 0, 6)
    for ($i = 0; $i -lt $count; $i++) {
        $src = 6 + 16 * $i
        $dst = 6 + 14 * $i
        $size = [BitConverter]::ToUInt32($icoBytes, $src + 8)
        $offset = [BitConverter]::ToUInt32($icoBytes, $src + 12)
        $img = New-Object byte[] $size
        [Array]::Copy($icoBytes, [int]$offset, $img, 0, [int]$size)
        $id = $i + 1
        if (-not [Win32Icon]::UpdateResourceW($handle, $RT_ICON, [IntPtr]$id, 0, $img, $size)) {
            throw "UpdateResourceW(RT_ICON $id) failed (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))"
        }
        [Array]::Copy($icoBytes, $src, $group, $dst, 12)
        [Array]::Copy([BitConverter]::GetBytes([uint16]$id), 0, $group, $dst + 12, 2)
    }
    if (-not [Win32Icon]::UpdateResourceW($handle, $RT_GROUP_ICON, [IntPtr]1, 0, $group, [uint32]$group.Length)) {
        throw "UpdateResourceW(RT_GROUP_ICON) failed (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))"
    }
    $ok = [Win32Icon]::EndUpdateResourceW($handle, $false)
    if (-not $ok) { throw "EndUpdateResourceW failed (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))" }
} finally {
    if (-not $ok) { [void][Win32Icon]::EndUpdateResourceW($handle, $true) }
}
