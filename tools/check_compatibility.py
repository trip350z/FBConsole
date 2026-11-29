"""Run GUI regressions against disposable embedded databases for all five engines.

Engine kits are private test dependencies under tmp/compat-engines (not shipped).
"""
import json, os, pathlib, shutil, subprocess, uuid
root = pathlib.Path(__file__).resolve().parents[1]
matrix = json.loads((root/'tmp/compat-runs/results.json').read_text())
results = []
for item in matrix:
    version = item['version']
    folder = root/'tmp/compat-runs'/version
    exe = folder/'FBConsole.exe'
    shutil.copy2(root/'bin/FBConsole-0.3.80.exe', exe)
    database = folder/('final-'+uuid.uuid4().hex+'.fdb')
    env = os.environ.copy()
    env['FIREBIRD'] = str(pathlib.Path(item['library']).parent)
    env['PATH'] = env['FIREBIRD'] + os.pathsep + env.get('PATH','')
    seed = subprocess.run([str(root/'tmp/compat-seed/CreateCompatibilityDB.exe'), item['library'], str(database)], capture_output=True, env=env)
    report = folder/'smoke-final.txt'
    result = subprocess.run([str(exe),'--smoke-test',item['library'],str(database),str(report)], timeout=90, env=env) if seed.returncode==0 else None
    row = dict(version=version, seed=seed.returncode, smoke=result.returncode if result else -1,
               library=item['library'], database=str(database), report=str(report))
    results.append(row)
    print(version, 'seed',row['seed'],'smoke',row['smoke'],flush=True)
(root/'tmp/compat-runs/final-results.json').write_text(json.dumps(results,indent=2))
if any(r['seed'] or r['smoke'] for r in results):raise SystemExit(1)
