"""48th-pass HW test: read the new SA: UART field (s80005c_cnt_r) after
the Wolf3D REU-load + freeze repro, to test whether MiSTer's CPU ever
opcode-fetches at SuperRAM bank $80 PC $005C -- the JML target right
after the bank-$20 clear loop identified in the 19th/20th-pass VICE
disassembly. RBF is already deployed via `python tools/mister_debug.py
deploy` before running this script; this script only drives the REU
load + loader autorun and samples UART.
"""
import os, time, paramiko

HOST, USER, PASS = '192.168.50.131', 'root', '1'
CFG = '/media/fat/config/C64.cfg'
LOADER_LOCAL = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'games', 'C64', 'wolf3d', 'loader.prg')
LOADER_REMOTE = '/tmp/wolf3d_loader.prg'
REU_REMOTE = '/media/fat/games/C64/wolf3d.reu'
REU_MGL = '/tmp/load_wolf3d_reu_48th.mgl'
LOADER_MGL = '/tmp/load_wolf3d_loader_48th.mgl'
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'wolf3d_full')

CFG_TURBO = bytes([
    0x00, 0x40, 0x00, 0x00,
    0x00, 0x40, 0x62, 0x00,
    0x00, 0x00, 0x84, 0x00,
    0x00, 0x00, 0x00, 0x00,
])


def run(c, cmd, t=25):
    _, o, _ = c.exec_command(cmd, timeout=t)
    return o.read().decode(errors='replace')


def uart_sample(c, label, seconds=6):
    out = run(c, 'stty -F /dev/ttyS1 115200 raw -echo; timeout %d cat /dev/ttyS1 2>&1 | head -c 20000' % seconds, t=seconds + 8)
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, label + '.txt'), 'w', errors='replace') as f:
        f.write(out)
    return out


def main():
    c = paramiko.SSHClient()
    c.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    c.connect(HOST, username=USER, password=PASS, timeout=15)

    cn = run(c, 'cat /tmp/CORENAME').strip()
    print('CORENAME =', cn)
    if cn and cn != 'C64' and not cn.startswith('C64'):
        print('ABORT: core not C64'); c.close(); return

    sftp = c.open_sftp()
    with open(LOADER_LOCAL, 'rb') as f:
        with sftp.open(LOADER_REMOTE, 'wb') as r: r.write(f.read())
    reu_mgl = ('<mistergamedescription>\n<rbf>_Test/C64</rbf>\n'
               '<file delay="3" type="f" index="1" path="' + REU_REMOTE + '"/>\n'
               '</mistergamedescription>\n')
    loader_mgl = ('<mistergamedescription>\n<rbf>_Test/C64</rbf>\n'
                  '<file delay="3" type="f" index="1" path="' + LOADER_REMOTE + '"/>\n'
                  '</mistergamedescription>\n')
    with sftp.open(REU_MGL, 'w') as f: f.write(reu_mgl)
    with sftp.open(LOADER_MGL, 'w') as f: f.write(loader_mgl)
    with sftp.open(CFG, 'wb') as f: f.write(CFG_TURBO)
    sftp.close()

    print('idle UART check ...')
    idle_txt = uart_sample(c, '48th_idle_uart', 3)
    print(idle_txt[-300:])

    print('load wolf3d.reu (16MB, ~50s) ...')
    run(c, 'echo load_core ' + REU_MGL + ' > /dev/MiSTer_cmd')
    time.sleep(55)

    print('load loader.prg (autorun) ...')
    run(c, 'echo load_core ' + LOADER_MGL + ' > /dev/MiSTer_cmd')

    print('wait 150s (freezes ~77s after loader autorun per prior passes; wait well past that) ...')
    time.sleep(150)

    print('sample UART for SA:/SB:/SC:/SD:/SE:/SF:/SG: fields ...')
    txt = uart_sample(c, '54th_pass_uart', 6)
    print(txt[-2000:])

    for tag in ('SA:', 'SB:', 'SC:', 'SD:', 'SE:', 'SF:', 'SG:'):
        lines = [L for L in txt.split('\n') if tag in L]
        print('\n=== %s lines found: %d ===' % (tag, len(lines)))
        for L in lines[:5]:
            print(L)

    c.close()
    print('\nDone. Captures in', OUT)


if __name__ == '__main__':
    main()
