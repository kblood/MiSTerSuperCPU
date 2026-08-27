"""17th-pass follow-up: set a VICE monitor watchpoint on SuperRAM bank $89
$D2F0-$D320 (STORE access) to find the exact loader PC that populates the
step-delta ramp table, so the same PC can be targeted with narrow HW
instrumentation instead of a broad byte-range dump.

UNRELIABLE / ABANDONED (2026-08-27): xscpu64 -remotemonitor consistently
failed to come up on retry (connection reset, then no process launching
at all) after the sibling script wolf3d_vice_peek_bank89table.py had
already run successfully once on the same machine/port range. Root cause
not investigated (probably a VICE single-instance/config-lock quirk).
Do not resume debugging this without a concrete reason -- the 17th-pass
finding didn't need it (went straight to new HW instrumentation instead,
see s89tbl_wr_*_r in fpga64_sid_iec.vhd / S9: UART field).
"""
import os, socket, subprocess, sys, time

VICE_EXE = r"C:\Users\Caldor\AppData\Local\Microsoft\WinGet\Packages\VICE-Team.VICE.GTK3_Microsoft.Winget.Source_8wekyb3d8bbwe\GTK3VICE-3.10-win64\bin\xscpu64.exe"
WOLF_REU = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\wolf3d.reu"
WOLF_LDR = r"C:\LLM\C64\MiSTerSuperCPU\games\C64\loader.prg"
PORT     = 6512
PROMPT   = b"(C:$"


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


def cmd(s, line, timeout=15.0):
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
    args = [VICE_EXE, "-reu", "-reusize", "16384", "+reuimagerw",
            "-reuimage", WOLF_REU, "-autostartprgmode", "1",
            "-autostart", WOLF_LDR, "-remotemonitor",
            "-remotemonitoraddress", f"127.0.0.1:{PORT}",
            "-warp", "+sound"]
    print("=== Launching VICE xscpu64 (warp mode) ===")
    p = subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    t0 = time.time()

    s = None
    deadline = time.time() + 60
    while time.time() < deadline:
        try:
            s2 = socket.socket(); s2.settimeout(2); s2.connect(("127.0.0.1", PORT))
            time.sleep(0.5)
            drain(s2)
            s2.sendall(b"\r\n"); time.sleep(0.3)
            buf = drain(s2, idle_s=0.3, max_s=1.0)
            if buf:
                s = s2
                break
            s2.close()
        except (socket.timeout, ConnectionRefusedError, ConnectionResetError, OSError):
            try:
                s2.close()
            except Exception:
                pass
            time.sleep(1)
    if not s:
        print("ERROR: VICE monitor never came up"); p.terminate(); return 1
    print(f"  monitor connected after {time.time()-t0:.1f}s")

    print(cmd(s, "help watch", timeout=5))
    print(cmd(s, "bank ram89", timeout=3))
    out = cmd(s, "watch store d2f0 d320", timeout=5)
    print("watch set:", safe(out))
    cmd(s, "bank ram00", timeout=3)

    print("Running for up to 200s wall (warp), watching for the hit ...")
    end = time.time() + 200
    hits = []
    cmd(s, "x", timeout=2)
    while time.time() < end and len(hits) < 8:
        time.sleep(2.0)
        try:
            s.sendall(b"\r\n")
        except Exception:
            break
        buf = drain(s, idle_s=0.5, max_s=2.5).decode(errors="replace")
        if "#1" in buf or "Watch" in buf or ".;" in buf:
            print("--- possible hit ---")
            print(safe(buf))
            hits.append(buf)
            out_r = cmd(s, "r", timeout=3)
            print(safe(out_r))
            cmd(s, "x", timeout=2)

    print(f"\nTotal hit events captured: {len(hits)}")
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
