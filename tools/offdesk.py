"""Runs a program on a Windows desktop of its own, where no window of it can be seen or take focus.

    python tools/offdesk.py <program> [arguments...]

run.cmd --background launches Godot through this. A window marked no_focus and opened off screen
still became the foreground window as it opened (Godot 4.7.2, Windows 11), pulling whoever was
typing or playing out of what they were in. A window on another desktop cannot: the keyboard and
the foreground belong to the desktop on screen, and this one is never shown. The program renders
as it does anywhere (a --shot or a Movie Maker clip comes out the same), its output comes through
here, and its exit code is this script's. The programs it starts are on that desktop too.
"""
import ctypes
import subprocess
import sys
from ctypes import wintypes

DESKTOP = "DungeonsBackground"
GENERIC_ALL = 0x10000000
INFINITE = 0xFFFFFFFF


class STARTUPINFO(ctypes.Structure):
    _fields_ = [
        ("cb", wintypes.DWORD), ("lpReserved", wintypes.LPWSTR), ("lpDesktop", wintypes.LPWSTR),
        ("lpTitle", wintypes.LPWSTR), ("dwX", wintypes.DWORD), ("dwY", wintypes.DWORD),
        ("dwXSize", wintypes.DWORD), ("dwYSize", wintypes.DWORD), ("dwXCountChars", wintypes.DWORD),
        ("dwYCountChars", wintypes.DWORD), ("dwFillAttribute", wintypes.DWORD), ("dwFlags", wintypes.DWORD),
        ("wShowWindow", wintypes.WORD), ("cbReserved2", wintypes.WORD), ("lpReserved2", ctypes.c_void_p),
        ("hStdInput", wintypes.HANDLE), ("hStdOutput", wintypes.HANDLE), ("hStdError", wintypes.HANDLE),
    ]


class PROCESS_INFORMATION(ctypes.Structure):
    _fields_ = [("hProcess", wintypes.HANDLE), ("hThread", wintypes.HANDLE),
                ("dwProcessId", wintypes.DWORD), ("dwThreadId", wintypes.DWORD)]


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    user32 = ctypes.WinDLL("user32", use_last_error=True)
    kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    user32.CreateDesktopW.restype = wintypes.HANDLE
    user32.CreateDesktopW.argtypes = [wintypes.LPCWSTR, wintypes.LPCWSTR, ctypes.c_void_p, wintypes.DWORD,
                                      wintypes.DWORD, ctypes.c_void_p]
    user32.CloseDesktop.argtypes = [wintypes.HANDLE]
    kernel32.CreateProcessW.argtypes = [wintypes.LPCWSTR, wintypes.LPWSTR, ctypes.c_void_p, ctypes.c_void_p,
                                        wintypes.BOOL, wintypes.DWORD, ctypes.c_void_p, wintypes.LPCWSTR,
                                        ctypes.POINTER(STARTUPINFO), ctypes.POINTER(PROCESS_INFORMATION)]
    kernel32.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
    kernel32.GetExitCodeProcess.argtypes = [wintypes.HANDLE, ctypes.POINTER(wintypes.DWORD)]
    kernel32.CloseHandle.argtypes = [wintypes.HANDLE]

    # Opens the desktop if a run alongside this one has made it; it goes when its last window does.
    desktop = user32.CreateDesktopW(DESKTOP, None, None, 0, GENERIC_ALL, None)
    if not desktop:
        print(f"offdesk: no desktop ({ctypes.WinError(ctypes.get_last_error())})", file=sys.stderr)
        return 1
    startup = STARTUPINFO()
    startup.cb = ctypes.sizeof(startup)
    startup.lpDesktop = DESKTOP
    process = PROCESS_INFORMATION()
    command = ctypes.create_unicode_buffer(subprocess.list2cmdline(sys.argv[1:]))
    sys.stdout.flush()
    # Handles are inherited, so what the program prints comes out of this script's own output.
    if not kernel32.CreateProcessW(None, command, None, None, True, 0, None, None,
                                   ctypes.byref(startup), ctypes.byref(process)):
        print(f"offdesk: could not start {sys.argv[1]} ({ctypes.WinError(ctypes.get_last_error())})", file=sys.stderr)
        user32.CloseDesktop(desktop)
        return 1
    try:
        kernel32.WaitForSingleObject(process.hProcess, INFINITE)
    except KeyboardInterrupt:
        kernel32.WaitForSingleObject(process.hProcess, INFINITE)  # Ctrl+C reaches the program too
    code = wintypes.DWORD(1)
    kernel32.GetExitCodeProcess(process.hProcess, ctypes.byref(code))
    kernel32.CloseHandle(process.hThread)
    kernel32.CloseHandle(process.hProcess)
    user32.CloseDesktop(desktop)
    return code.value


if __name__ == "__main__":
    sys.exit(main())
