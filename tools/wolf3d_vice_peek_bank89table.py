"""46th/47th-pass follow-up: check VICE's ground-truth content of SuperRAM
bank $89:$D2F0-$D320 (the step-delta table read by the $0855-$0876 writer
via `SBC $89D300,X` / `SBC $89D302,X`) at several checkpoints, and whether
$292E/$2930 (the frozen-at-0 destination on MiSTer HW) ever hold nonzero
values in VICE.

Context: HW UART decode (WB:/WB2: fields) shows the writer computing
0x0000 - word_at($89D300+X) and 0x0000 - word_at($89D302+X), storing to
$292E/$2930, both of which are observed frozen at 0 during the Wolf3D
bank-$28 freeze. Raw wolf3d.reu file bytes at bank-linear offset
0x89D300 show an alternating 0xFF00/0x00FF pattern (never literal 0x0000)
for even X — IF the REU file maps bank-linearly 1:1 onto SuperRAM bank
numbers (unverified assumption). This script checks the actual live
VICE runtime content instead of relying on that raw-file assumption.
"""
import os, socket, subprocess, sys, time

VICE_EXE = r"C:\Users\Caldor\AppData\Local\Microsoft\WinGet\Packages\VICE-Team.VICE.GTK3_Microsoft.Winget.Source_8wekyb3d8bbwe\GTK3VICE-3.10-win64\bin\xscpu64.exe"
WOLF_REU = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d\wolf3d.reu"
WOLF_LDR = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d\loader.prg"
OUT_DIR  = r"C:\LLM\C64\MiSTerSuperCPU\tools\wolf3d_full"
PORT     = 6511
PROMPT   = b"(C:$"

CHECKPOINTS = [30, 60, 120, 180]


def drain(s, idle_s=0.4, max_s=3.0):
    s.settimeout(idle_s)
    buf = b""
    end = time.time() + max_s
    while time.time() < end:
        try:
            ch = s.recv(65536)
        except socket.timeout:
            break
        if not ch:
            break
        buf += ch
    return buf


def cmd(s, line, timeout=10.0):
    s.sendall((line.rstrip() + "\r\n").encode())
    buf = b""
    end = time.time() + timeout
    last_t = time.time()
    s.settimeout(1.0)
    while time.time() < end:
        try:
            ch = s.recv(65536); last_t = time.time()
        except socket.timeout:
            if PROMPT in buf and (time.time() - last_t) > 0.3:
                return buf.decode(errors="replace")
            continue
        if not ch:
            break
        buf += ch
    return buf.decode(errors="replace")


def safe(s):
    return s.encode('ascii', 'replace').decode('ascii')


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    args = [VICE_EXE, "-reu", "-reusize", "16384", "+reuimagerw",
            "-reuimage", WOLF_REU, "-autostartprgmode", "1",
            "-autostart", WOLF_LDR, "-remotemonitor",
            "-remotemonitoraddress", f"127.0.0.1:{PORT}",
            "-warp", "+sound"]
    print("=== Launching VICE xscpu64 (warp mode) ===")
    p = subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    t0 = time.time()

    s = None
    deadline = time.time() + 30
    while time.time() < deadline:
        try:
            s = socket.socket(); s.settimeout(2); s.connect(("127.0.0.1", PORT)); break
        except (socket.timeout, ConnectionRefusedError):
            s = None; time.sleep(1)
    if not s:
        print("ERROR: VICE monitor never came up"); p.terminate(); return 1
    print(f"  monitor connected after {time.time()-t0:.1f}s")
    drain(s)
    s.sendall(b"\r\n"); time.sleep(0.1); drain(s, idle_s=0.2, max_s=0.5)
    cmd(s, "x", timeout=2)

    for cp_sec in CHECKPOINTS:
        wait = cp_sec - (time.time() - t0)
        if wait > 0:
            print(f"  sleeping {wait:.1f}s to reach t={cp_sec}s ...")
            time.sleep(wait)
        try:
            s.sendall(b"\r\n"); drain(s, idle_s=0.3, max_s=1.0)
        except Exception:
            s.close()
            s = socket.socket(); s.settimeout(3); s.connect(("127.0.0.1", PORT))

        print(f"\n--- t={cp_sec}s ---")

        out_r = cmd(s, "r", timeout=3)
        for L in out_r.split("\n"):
            L = L.strip()
            if L.startswith("."):
                print(f"  CPU: {safe(L)}")
                break

        bmp = os.path.join(OUT_DIR, f"vice_bank89_t{cp_sec:03d}s.bmp")
        cmd(s, f'screenshot "{bmp}" 0', timeout=5)
        print(f"  screenshot -> {bmp}")

        # bank $00 game-state accumulator/table addrs (default bank = $00)
        out00 = cmd(s, "m 2904 2908", timeout=5)
        out00b = cmd(s, "m 291e 2920", timeout=5)
        out00c = cmd(s, "m 292e 2932", timeout=5)
        out00d = cmd(s, "m 293e 2940", timeout=5)
        for L in (out00 + out00b + out00c + out00d).split("\n"):
            if "C:29" in L:
                print(f"  bank00: {safe(L.strip())}")

        # SuperRAM bank $89 step-delta table
        cmd(s, "bank ram89", timeout=3)
        out89 = cmd(s, "m d2f0 d320", timeout=5)
        for L in out89.split("\n"):
            if "C:d" in L or "C:D" in L:
                print(f"  bank89: {safe(L.strip())}")
        cmd(s, "bank ram00", timeout=3)  # restore default bank

        cmd(s, "x", timeout=2)

    print("\nDone — closing VICE.")
    try:
        cmd(s, "quit", timeout=2)
    except Exception:
        pass
    s.close()
    p.terminate()
    try: p.wait(timeout=5)
    except subprocess.TimeoutExpired: p.kill()
    return 0


if __name__ == "__main__":
    sys.exit(main())
