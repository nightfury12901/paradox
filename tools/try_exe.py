"""Starts the real Windows copy with an empty settings folder, presses keys by message (it need not be in front), films it.
python tools/try_exe.py ../paradox_export/PARADOX_0.9.0/PARADOX.exe _captures/exe"""
import ctypes, subprocess, sys, os, time
from ctypes import wintypes as w
exe, out = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
os.makedirs(out, exist_ok=True)
u = ctypes.windll.user32
env = dict(os.environ, APPDATA=os.path.join(out, 'settings_%d' % int(time.time())))
os.makedirs(env['APPDATA'])
p = subprocess.Popen([exe, '--resolution', '960x540', '--write-movie', os.path.join(out, 'real.avi'), '--fixed-fps', '30', '--quit-after', '1500'], env=env, cwd=os.path.dirname(exe), stdout=open(os.path.join(out, 'log.txt'), 'w'), stderr=subprocess.STDOUT)
found = []
@ctypes.WINFUNCTYPE(ctypes.c_bool, w.HWND, w.LPARAM)
def each(h, _):
    pid = w.DWORD(); u.GetWindowThreadProcessId(h, ctypes.byref(pid))
    if pid.value == p.pid and u.IsWindowVisible(h): found.append(h)
    return True
t = time.time()
while not found and time.time() - t < 20: time.sleep(.3); u.EnumWindows(each, 0)
def key(vk, hold=.1):
    sc = u.MapVirtualKeyW(vk, 0)
    u.PostMessageW(found[0], 0x100, vk, 1 | sc << 16); time.sleep(hold); u.PostMessageW(found[0], 0x101, vk, 1 | sc << 16 | 3 << 30)
time.sleep(5); key(0x0D)
time.sleep(8)
for i in range(6): key(0x57, 1.2); key(0x45); time.sleep(.5)
try: print('exit', p.wait(70))
except subprocess.TimeoutExpired: p.kill(); print('stopped by the time limit')
