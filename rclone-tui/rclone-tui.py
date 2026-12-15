#!/usr/bin/env python3
import argparse, base64, collections, json, os, secrets, shutil, socket, subprocess, sys, time, urllib.request
from pathlib import Path
from rich.console import Console, Group
from rich.live import Live
from rich.panel import Panel
from rich.table import Table
from rich.text import Text
from rich.progress_bar import ProgressBar

C={'mauve':'#cba6f7','green':'#a6e3a1','blue':'#89b4fa','yellow':'#f9e2af','muted':'#9399b2','text':'#cdd6f4','red':'#f38ba8'}
def size(n):
    n=float(n or 0)
    for u in ('B','KiB','MiB','GiB','TiB'):
        if abs(n)<1024 or u=='TiB': return f'{n:.1f} {u}'
        n/=1024

def duration(n):
    if n is None: return '—'
    n=max(0,int(n)); return f'{n//3600:02}:{n//60%60:02}:{n%60:02}'
def pct(a,b): return max(0,min(100,100*a/b)) if b else 0

def render(s,history,source,dest,state,logs):
    b=s.get('bytes',0); total=s.get('totalBytes',0); p=pct(b,total); speed=s.get('speed',0)
    title=Text.assemble(('RCLONE / TRANSFER',C['mauve']),('    '+state,C['green'] if state=='ACTIVE' or state=='DONE' else C['yellow']))
    route=Text.assemble((source,C['blue']),('  →  ',C['muted']),(dest,'#89dceb'))
    summary=Table.grid(expand=True); summary.add_column(ratio=1); summary.add_column(justify='right')
    summary.add_row(Text(f'{p:.1f}%' if total else '—',style='bold '+C['mauve']),Text(f'{size(b)} / {size(total) if total else "—"}',style=C['text']))
    metrics=Table.grid(expand=True)
    for _ in range(4): metrics.add_column(ratio=1)
    for labels in [('SPEED','ETA','FILES','ELAPSED'),(size(speed)+'/s',duration(s.get('eta')),f"{s.get('transfers',0)}/{s.get('totalTransfers',0)}",duration(s.get('elapsedTime')))]: metrics.add_row(*(Text(x,style=C['muted'] if labels[0]=='SPEED' else C['green']) for x in labels))
    peak=max(history,default=0); chars='▁▂▃▄▅▆▇█'; graph=''.join(chars[min(7,int(7*v/peak))] if peak else chars[0] for v in history)
    files=Table(expand=True,box=None,header_style=C['muted']); files.add_column('FILE',ratio=4,overflow='ellipsis',no_wrap=True); files.add_column('PROGRESS',ratio=2); files.add_column('%',justify='right'); files.add_column('SPEED',justify='right'); files.add_column('ETA',justify='right')
    active=s.get('transferring') or []
    for f in active[:8]:
        fp=f.get('percentage',0) or 0; files.add_row(Text(str(f.get('name','')),style=C['text']),ProgressBar(total=100,completed=fp,complete_style=C['blue'],finished_style=C['green']),f'{fp:.0f}%',size(f.get('speedAvg',f.get('speed',0)))+'/s',duration(f.get('eta')))
    if not active: files.add_row('No active transfers','', '', '', '')
    footer=Text(f"Errors: {s.get('errors',0)}    Checks: {s.get('checks',0)}    Active: {len(active)}    Ctrl+C: stop",style=C['red'] if s.get('errors') else C['muted'])
    parts=[route,summary,ProgressBar(total=100,completed=p,complete_style=C['mauve'],finished_style=C['green']),metrics,Text(graph,style=C['green']),Text('Speed history (60 samples)   Peak '+size(peak)+'/s',style=C['muted']),files,footer]
    if s.get('lastError'): parts.append(Text(str(s['lastError']),style=C['red']))
    if logs: parts.append(Text('\n'.join(logs[-3:]),style=C['muted'],overflow='fold'))
    return Panel(Group(*parts),title=title,border_style=C['mauve'],padding=(1,2))

def main():
    parser=argparse.ArgumentParser(description='Catppuccin transfer monitor for rclone')
    parser.add_argument('command',choices=['copy','sync','move','demo']); parser.add_argument('source',nargs='?'); parser.add_argument('destination',nargs='?'); parser.add_argument('--yes',action='store_true',help='allow destructive sync/move'); parser.add_argument('--transfers',type=int,default=8); parser.add_argument('--checkers',type=int,default=16); parser.add_argument('--retries',type=int,default=10)
    args,extra=parser.parse_known_args(); console=Console(); history=collections.deque(maxlen=60)
    if args.command=='demo':
        with Live(console=console,refresh_per_second=4) as live:
            for i in range(101):
                speed=(20+i%13)*1024**2; history.append(speed); s={'bytes':i*1024**3,'totalBytes':100*1024**3,'speed':speed,'eta':(100-i)*40,'transfers':i*8,'totalTransfers':800,'elapsedTime':i*40,'transferring':[{'name':f'video_{j:03}.mp4','percentage':min(100,(i+j*13)%101),'speedAvg':speed/4,'eta':15+j} for j in range(4)] if i<100 else []}; live.update(render(s,history,'gdrive:Upload','icloud:Upload','DEMO',[])); time.sleep(.10)
        return 0
    if not args.source or not args.destination: parser.error('source and destination required')
    if args.command!='copy' and not args.yes: parser.error('sync/move may delete files; pass --yes explicitly')
    if not shutil.which('rclone'): parser.error('rclone not found; install it first')
    if args.transfers<1 or args.checkers<1 or args.retries<1: parser.error('positive transfer/checker/retry counts required')
    for x in extra:
        if x.startswith(('--rc','--log-file','--stats','--progress','--use-json-log')) or x=='-P': parser.error('monitor controls RC, logs and progress options')
    with socket.socket() as sock: sock.bind(('127.0.0.1',0)); port=sock.getsockname()[1]
    password=secrets.token_urlsafe(24); auth=base64.b64encode(('tui:'+password).encode()).decode(); env=dict(os.environ,RCLONE_RC_USER='tui',RCLONE_RC_PASS=password)
    logdir=Path.home()/'.local/state/rclone-tui'; logdir.mkdir(parents=True,exist_ok=True,mode=0o700); logpath=logdir/f'{time.time_ns()}.log'
    cmd=['rclone',args.command,args.source,args.destination,'--transfers',str(args.transfers),'--checkers',str(args.checkers),'--retries',str(args.retries),'--rc','--rc-addr',f'127.0.0.1:{port}','--stats','0',*extra]
    s={}; logs=[]; state='STARTING'
    def poll():
        req=urllib.request.Request(f'http://127.0.0.1:{port}/core/stats',data=b'{}',headers={'Authorization':'Basic '+auth,'Content-Type':'application/json'})
        with urllib.request.urlopen(req,timeout=1) as response: return json.load(response)
    with logpath.open('w',encoding='utf-8',opener=lambda path,flags:os.open(path,flags,0o600)) as log:
        proc=subprocess.Popen(cmd,stdout=log,stderr=subprocess.STDOUT,env=env)
        try:
            with Live(console=console,refresh_per_second=4,vertical_overflow='crop') as live:
                while proc.poll() is None:
                    try: s=poll(); history.append(s.get('speed',0)); state='ACTIVE'
                    except (OSError,ValueError): state='WAITING FOR RC'
                    with logpath.open('rb') as r: r.seek(max(0,logpath.stat().st_size-4096)); logs=r.read().decode(errors='replace').splitlines()
                    live.update(render(s,history,args.source,args.destination,state,logs)); time.sleep(1)
                state='DONE' if proc.returncode==0 else f'FAILED ({proc.returncode})'; live.update(render(s,history,args.source,args.destination,state,logs))
        except KeyboardInterrupt:
            proc.terminate()
            try: proc.wait(timeout=10)
            except subprocess.TimeoutExpired: proc.kill(); proc.wait()
            console.print('Stopped. Re-run copy to retry remaining files.'); return 130
        finally:
            if proc.poll() is None: proc.terminate(); proc.wait()
    console.print(f'Exit code: {proc.returncode} | Log: {logpath}'); return proc.returncode
if __name__=='__main__': sys.exit(main())
