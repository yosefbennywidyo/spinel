# Fork-only: is the C bin/spinel emits byte-identical to bin/spinel.base's, over the corpus? argv: shard k n
import glob,re,subprocess,sys,time
from concurrent.futures import ThreadPoolExecutor, as_completed
k,n=int(sys.argv[1]),int(sys.argv[2])
files=sorted(glob.glob('test/*.rb')+glob.glob('test/infer/*.rb')+glob.glob('packages/*/test/*.rb')+glob.glob('benchmark/*.rb'))[k-1::n]
rev=re.compile(rb'\d{4}\.\d\d\.\d\d\+\d+ revision [0-9a-f]+(-dirty)?')
def run(exe,f):
    try: r=subprocess.run([exe,'-S','--no-line-map',f],capture_output=True,timeout=600)
    except subprocess.TimeoutExpired: return ('timeout',b'',b'')
    return (r.returncode,rev.sub(b'REV',r.stdout),rev.sub(b'REV',r.stderr))
t=time.time(); diff=[]; bad=0
with ThreadPoolExecutor(4) as ex:
    fs={ex.submit(lambda f:(f,run('bin/spinel.base',f),run('bin/spinel',f)),f) for f in files}
    for i,x in enumerate(as_completed(fs),1):
        f,a,b=x.result()
        if a!=b: diff.append(f); print('DIFF',f,flush=True)
        if a[0]!=0: bad+=1
        if i%200==0 or i==len(files):
            el=time.time()-t; print(f'cdiff {i}/{len(files)} elapsed {el/60:.1f}m left {el/i*(len(files)-i)/60:.1f}m diff {len(diff)}',flush=True)
print(f'cdiff: {len(files)} programs, {len(diff)} differ, {bad} nonzero exit')
sys.exit(1 if diff else 0)
