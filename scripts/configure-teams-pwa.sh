#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
[[ $EUID != 0 ]] || exit 1
[[ $# == 1 ]] || { echo 'Usage: configure-teams-pwa.sh /path/to/Teams.desktop'; exit 1; }
python3 - "$1" <<'PY'
import pathlib,sys,re,shutil
p=pathlib.Path(sys.argv[1]).resolve()
base=(pathlib.Path.home()/'.local/share/applications').resolve()
if p.parent != base or p.suffix != '.desktop': sys.exit('Not a user desktop launcher')
s=p.read_text(); lines=s.splitlines(keepends=True)
indices=[i for i,l in enumerate(lines) if l.startswith('Exec=')]
if len(indices)!=1 or not re.search(r'^Name=.*Teams',s,re.M): sys.exit('Unexpected launcher')
i=indices[0]; line=lines[i]
if 'WebRtcPipeWireCamera' in line: sys.exit('Feature already present; inspect manually')
if '--enable-features' in line or '--disable-features' in line: sys.exit('Existing feature flags; merge manually')
new=re.sub(r'^(Exec=/opt/microsoft/msedge/microsoft-edge) ',r'\1 --enable-features=WebRtcPipeWireCamera ',line)
if new==line or '--app-id=' not in line: sys.exit('Unexpected Edge launcher')
backup=p.with_suffix('.desktop.latitude-bak')
if backup.exists(): sys.exit('Backup exists; refusing overwrite')
print(new.strip())
if input('Apply change? Type yes: ')!='yes': sys.exit('Cancelled')
shutil.copy2(p,backup); lines[i]=new; p.write_text(''.join(lines)); print('Backup:',backup)
PY
