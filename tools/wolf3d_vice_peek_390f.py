"""25th-pass follow-up (pre-HW-result cheap check, no Quartus rebuild
needed): the new 53rd-pass SF: field snoops MiSTer bank $00 address
$390F -- the LAST byte loop 2 (`$80:$2518 -> $00:$2900,X` for X in
[0,0x1010)) writes if it completes its full range. Loop 1's analogous
far-end check (SE:, $28DA) is HW-confirmed clean (25th pass) -- this
script establishes the same kind of VICE ground truth for loop 2 before
spending another HW rebuild+deploy cycle.

Also peeks bank $80 $3520-3530 (source range around loop 2's last byte,
$80:2518 + 0x100F = $80:3527) for a sanity cross-check, and bank $00
$2900-2940 (start of loop 2's destination range, containing the
original symptom bytes $292E/$2930) to see whether VICE's own reference
trace shows those bytes as nonzero (per the 17th-pass oracle finding
that a static nonzero ramp there is legitimate, not corruption).
"""
import os, socket, subprocess, sys, time

VICE_EXE = r"C:\Users\Caldor\AppData\Local\Microsoft\WinGet\Packages\VICE-Team.VICE.GTK3_Microsoft.Winget.Source_8wekyb3d8bbwe\GTK3VICE-3.10-win64\bin\xscpu64.exe"
WOLF_REU = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d\wolf3d.reu"
WOLF_LDR = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d\loader.prg"
OUT_DIR  = r"C:\LLM\C64\MiSTerSuperCPU\tools\wolf3d_full"
PORT     = 6516
PROMPT   = b"(C:$"

CHECKPOINTS = [10, 30, 60]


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

        # loop 2's destination end: bank $00 $3900-$3910 (around $390F)
        cmd(s, "bank ram00", timeout=3)
        out_dst = cmd(s, "m 3900 3910", timeout=5)
        for L in out_dst.split("\n"):
            if "C:3" in L:
                print(f"  bank00 $3900-3910: {safe(L.strip())}")

        # loop 2's destination START: bank $00 $2900-$2940 (contains the
        # original symptom bytes $292E/$2930)
        out_dst0 = cmd(s, "m 2900 2940", timeout=5)
        for L in out_dst0.split("\n"):
            if "C:2" in L:
                print(f"  bank00 $2900-2940: {safe(L.strip())}")

        # loop 2's source end: bank $80 $3520-3530 (around $3527)
        cmd(s, "bank ram80", timeout=3)
        out_src = cmd(s, "m 3520 3530", timeout=5)
        for L in out_src.split("\n"):
            if "C:3" in L:
                print(f"  bank80 $3520-3530: {safe(L.strip())}")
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
