"""24th-pass follow-up (pre-HW-result cheap check, no Quartus rebuild
needed): the new 52nd-pass SE: field snoops MiSTer bank $00 address
$28DA -- the LAST byte loop 1 (`$80:$043D -> $00:$0800,X` for X in
[0,0x20DB)) writes if it completes its full range. Before spending
another ~35-min HW rebuild+deploy cycle waiting on that result, use
VICE as an oracle to characterize what SHOULD be there: does VICE's
own (known-correct) execution ever populate bank $00 $28DA, and with
what value, so the eventual SE:cnt/val/pc HW result can be judged
against a real expected value instead of guessing.

Also peeks bank $80 $2517 (the source loop 1 reads on its last
iteration, $80:$043D + 0x20DA) to sanity-check the 20th-pass address
arithmetic: loop 1's source range should end exactly where loop 2's
source range begins ($80:$2518), i.e. one contiguous source table
split across multiple destination-copy loops.
"""
import os, socket, subprocess, sys, time

VICE_EXE = r"C:\Users\Caldor\AppData\Local\Microsoft\WinGet\Packages\VICE-Team.VICE.GTK3_Microsoft.Winget.Source_8wekyb3d8bbwe\GTK3VICE-3.10-win64\bin\xscpu64.exe"
WOLF_REU = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d\wolf3d.reu"
WOLF_LDR = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d\loader.prg"
OUT_DIR  = r"C:\LLM\C64\MiSTerSuperCPU\tools\wolf3d_full"
PORT     = 6515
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

        # loop 1's destination end: bank $00 $28D0-$28E0 (around $28DA)
        cmd(s, "bank ram00", timeout=3)
        out_dst = cmd(s, "m 28d0 28e0", timeout=5)
        for L in out_dst.split("\n"):
            if "C:2" in L:
                print(f"  bank00 $28D0-28E0: {safe(L.strip())}")

        # loop 1's source end / loop 2's source start: bank $80 $2510-2520
        cmd(s, "bank ram80", timeout=3)
        out_src = cmd(s, "m 2510 2520", timeout=5)
        for L in out_src.split("\n"):
            if "C:2" in L:
                print(f"  bank80 $2510-2520: {safe(L.strip())}")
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
