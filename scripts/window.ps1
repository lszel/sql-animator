param([ValidateSet('starwars','shining','fire','plasma')][string]$Movie)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
$cols, $rows, $height, $query = switch ($Movie) {
    starwars { 69, 14, 28, 'CALL play_starwars();' }
    shining  { 161, 46, 18, 'CALL play_shining();' }
    fire     { 77, 17, 26, 'CALL fire_for(120);' }
    plasma   { 77, 17, 26, 'CALL plasma_for(120);' }
}
$Host.UI.RawUI.WindowTitle = "SQL Animator - $Movie"
docker compose up -d --wait db
if ($LASTEXITCODE) {
    Read-Host "MariaDB startup failed. Press Enter"
    exit 1
}
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class PlayerConsole {
    [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
    struct Font {
        public uint Size, Index;
        public short Width, Height;
        public int Family, Weight;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string Name;
    }
    [DllImport("kernel32.dll")] static extern IntPtr GetStdHandle(int id);
    [DllImport("kernel32.dll")] static extern bool SetCurrentConsoleFontEx(IntPtr h, bool max, ref Font f);
    [DllImport("kernel32.dll")] static extern bool GetConsoleMode(IntPtr h, out uint mode);
    [DllImport("kernel32.dll")] static extern bool SetConsoleMode(IntPtr h, uint mode);
    [StructLayout(LayoutKind.Sequential)] struct Rect { public int Left,Top,Right,Bottom; }
    [DllImport("kernel32.dll")] static extern IntPtr GetConsoleWindow();
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out Rect r);
    [DllImport("user32.dll")] static extern bool SystemParametersInfo(int action,int param,out Rect r,int flags);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h,IntPtr after,int x,int y,int w,int height,int flags);
    public static void Center() {
        Rect area, win;
        IntPtr h=GetConsoleWindow();
        if (SystemParametersInfo(48,0,out area,0) && GetWindowRect(h,out win))
            SetWindowPos(h,IntPtr.Zero,(area.Left+area.Right-win.Right+win.Left)/2,
                (area.Top+area.Bottom-win.Bottom+win.Top)/2,0,0,5);
    }
    static IntPtr output = GetStdHandle(-11);
    public static void EnableAnsi() {
        uint flags;
        if (!GetConsoleMode(output,out flags) || !SetConsoleMode(output,flags|5))
            throw new Exception("ANSI output unavailable");
    }
    public static bool SetFont(short height) {
        Font f = new Font { Size=(uint)Marshal.SizeOf(typeof(Font)), Height=height,
                            Family=54, Weight=400, Name="Consolas" };
        return SetCurrentConsoleFontEx(output,false,ref f);
    }
}
"@
# Shrink the viewport before resizing the font and buffer.
[Console]::SetWindowSize(40,8)
while ($height -ge 5) {
    if ([PlayerConsole]::SetFont($height) -and
        [Console]::LargestWindowWidth -ge $cols -and
        [Console]::LargestWindowHeight -ge $rows+2) { break }
    $height--
}
if ($height -lt 5) { throw 'The available screen is too small.' }
[Console]::SetBufferSize($cols,$rows)
[Console]::SetWindowSize($cols,$rows)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
[PlayerConsole]::EnableAnsi()
[PlayerConsole]::Center()
[Console]::Clear()
[Console]::CursorVisible = $false
try {
    $query | docker compose exec -T db sh /client.sh -BNr --quick --unbuffered
    if ($LASTEXITCODE) { Read-Host 'Playback failed. Press Enter' }
} finally {
    [Console]::CursorVisible = $true
}
