#!/usr/bin/env python3
"""Virtual mouse via /dev/uinput + hyprctl (Hyprland/Wayland keypad navigation)."""
import fcntl, os, struct, subprocess, sys, time

EV_SYN, EV_KEY, EV_REL = 0, 1, 2
REL_X, REL_Y, REL_WHEEL = 0, 1, 8
BTN_LEFT, BTN_RIGHT, BTN_MIDDLE = 0x110, 0x111, 0x112
SYN_REPORT = 0
UI_SET_EVBIT, UI_SET_KEYBIT, UI_SET_RELBIT = 0x40045564, 0x40045565, 0x40045566
UI_DEV_CREATE, UI_DEV_DESTROY = 0x5501, 0x5502


def hypr(*args):
    env = os.environ.copy()
    if "XDG_RUNTIME_DIR" not in env:
        env["XDG_RUNTIME_DIR"] = f"/run/user/{os.getuid()}"
    if "HYPRLAND_INSTANCE_SIGNATURE" not in env:
        hypr_dir = os.path.join(env["XDG_RUNTIME_DIR"], "hypr")
        if os.path.isdir(hypr_dir):
            names = os.listdir(hypr_dir)
            if names:
                env["HYPRLAND_INSTANCE_SIGNATURE"] = names[0]
    return subprocess.run(["hyprctl", *args], capture_output=True, text=True, env=env)


def cursor_pos():
    out = hypr("cursorpos").stdout.strip()
    x_s, y_s = out.split(",")
    return int(x_s.strip()), int(y_s.strip())


def nudge(dx, dy):
    x, y = cursor_pos()
    hypr("dispatch", "movecursor", str(x + int(dx)), str(y + int(dy)))


class Mouse:
    def __init__(self):
        self.fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
        for b in (EV_KEY, EV_REL, EV_SYN):
            fcntl.ioctl(self.fd, UI_SET_EVBIT, b)
        for b in (BTN_LEFT, BTN_RIGHT, BTN_MIDDLE):
            fcntl.ioctl(self.fd, UI_SET_KEYBIT, b)
        for b in (REL_X, REL_Y, REL_WHEEL):
            fcntl.ioctl(self.fd, UI_SET_RELBIT, b)
        dev = struct.pack("80sHHHHi", b"wayland-virtual-mouse", 0x03, 0x1234, 0x5678, 1, 0)
        dev += struct.pack("64i" * 4, *([0] * 256))
        os.write(self.fd, dev)
        fcntl.ioctl(self.fd, UI_DEV_CREATE)
        time.sleep(0.05)

    def _emit(self, typ, code, val):
        os.write(self.fd, struct.pack("llHHi", 0, 0, typ, code, val))

    def _syn(self):
        self._emit(EV_SYN, SYN_REPORT, 0)

    def move_to(self, x, y):
        hypr("dispatch", "movecursor", str(int(x)), str(int(y)))
        time.sleep(0.08)

    def click(self, x=None, y=None, button=BTN_LEFT, double=False):
        if x is not None:
            self.move_to(x, y)
        n = 2 if double else 1
        for i in range(n):
            self._emit(EV_KEY, button, 1); self._syn()
            time.sleep(0.04)
            self._emit(EV_KEY, button, 0); self._syn()
            if i == 0 and double:
                time.sleep(0.06)

    def scroll(self, amount):
        self._emit(EV_REL, REL_WHEEL, amount); self._syn()

    def click_here(self, button=BTN_LEFT, double=False):
        n = 2 if double else 1
        for i in range(n):
            self._emit(EV_KEY, button, 1); self._syn()
            time.sleep(0.035)
            self._emit(EV_KEY, button, 0); self._syn()
            if i == 0 and double:
                time.sleep(0.05)

    def close(self):
        fcntl.ioctl(self.fd, UI_DEV_DESTROY)
        os.close(self.fd)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("usage: ptmouse.py nudge|clickhere|rclickhere|dclickhere|scroll|move|click ...")
        sys.exit(1)
    cmd = sys.argv[1]
    a = [int(v) for v in sys.argv[2:]]

    if cmd == "nudge":
        nudge(a[0], a[1])
        sys.exit(0)

    m = Mouse()
    try:
        if cmd == "click":
            m.click(a[0], a[1])
        elif cmd == "dclick":
            m.click(a[0], a[1], double=True)
        elif cmd == "rclick":
            m.click(a[0], a[1], button=BTN_RIGHT)
        elif cmd == "move":
            m.move_to(a[0], a[1])
        elif cmd == "scroll":
            m.scroll(a[0])
        elif cmd == "clickhere":
            m.click_here()
        elif cmd == "rclickhere":
            m.click_here(button=BTN_RIGHT)
        elif cmd == "dclickhere":
            m.click_here(double=True)
        else:
            print("unknown command:", cmd)
            sys.exit(1)
    finally:
        m.close()
