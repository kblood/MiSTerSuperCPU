import paramiko, os, sys
c = paramiko.SSHClient()
c.set_missing_host_key_policy(paramiko.AutoAddPolicy())
c.connect(os.environ.get('MISTER_HOST', '192.168.50.131'), username='root', password='1', timeout=5)
task = sys.argv[1] if len(sys.argv) > 1 else 'option-c-step2-alt-slot'
cmd = 'echo "agent=c64 task=%s since=$(date -Iseconds)" > /tmp/mister_session.lock && cat /tmp/mister_session.lock' % task
s, o, e = c.exec_command(cmd)
print(o.read().decode())
print(e.read().decode())
c.close()
