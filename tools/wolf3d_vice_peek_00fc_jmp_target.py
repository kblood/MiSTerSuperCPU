"""19th-pass follow-up #2: hand-decoding the bank-$80:$005C code (raw
bytes from wolf3d_vice_peek_bank80_005c.py, SEP #$20 puts M=1 so the two
CPX #imm / LDX #imm loops are 16-bit X immediates, not the misdecoded
8-bit BRK-riddled disasm) shows THREE long-address copy loops:
  X in [0,0x20DB): $80:043D+X -> $00:0800+X   (~8.4KB)
  X in [0,0x1010): $80:2518+X -> $00:2900+X   (~4.1KB -- covers $292E/
                                                $2930, the frozen step
                                                deltas!)
  X in [0,0x0008): $80:3528+X -> $00:0010+X   (8 bytes, zero page)
...then REP #$20; JMP [$00FC] -- an indirect LONG jump via a 3-byte
pointer stored in BANK $00 at $00FC-$00FE. This is a real branch point:
if MiSTer's copies into bank $00 don't populate correctly, or whatever
sets up $00FC beforehand fails, this jump could misfire straight into
the observed $0AC3-$0B10 freeze zone. Dump the pointer value + target
disassembly from VICE ground truth.
"""
import os, socket, subprocess, sys, time

VICE_EXE = r"C:\Users\Caldor\AppData\Local\Microsoft\WinGet\Packages\VICE-Team.VICE.GTK3_Microsoft.Winget.Source_8wekyb3d8bbwe\GTK3VICE-3.10-win64\bin\xscpu64.exe"
WOLF_REU = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d\wolf3d.reu"
WOLF_LDR = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d\loader.prg"
OUT_DIR  = r"C:\LLM\C64\MiSTerSuperCPU\tools\wolf3d_full"
PORT     = 6515
PROMPT   = b"(C:$"

CHECKPOINTS = [30, 60]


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

        # bank $00 pointer at $00FC-$00FE (JMP [$00FC] target)
        out_ptr = cmd(s, "m 00f0 0110", timeout=5)
        for L in out_ptr.split("\n"):
            if "C:0" in L:
                print(f"  bank00 $F0-$110: {safe(L.strip())}")

        # step-delta region $2900-$2940 (confirm the copy loop landed)
        out_delta = cmd(s, "m 2900 2940", timeout=5)
        for L in out_delta.split("\n"):
            if "C:2" in L:
                print(f"  bank00 $2900-$2940: {safe(L.strip())}")

        # the observed HW freeze zone $0AC0-$0B20, for reference
        out_freeze = cmd(s, "m 0ac0 0b20", timeout=5)
        for L in out_freeze.split("\n"):
            if "C:0" in L:
                print(f"  bank00 $0AC0-$0B20: {safe(L.strip())}")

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
