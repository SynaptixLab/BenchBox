"""Run geometry smoke tests; requires OpenSCAD CLI and trimesh (pip install trimesh)."""
from pathlib import Path
import subprocess, tempfile, shutil
import trimesh
import numpy as np
ROOT = Path(__file__).resolve().parent
SCAD = ROOT / 'BenchBox.scad'
CASES = {
    'default': {},
    'compact': {'inner_x':40,'inner_y':25,'pcb_holes':[[12,12],[28,12]],'usb_x':20,'vent_count':3},
    'large': {'inner_x':100,'inner_y':70,'inner_z':30,'pcb_holes':[[15,15],[85,15],[15,55],[85,55]],'usb_x':50},
    'solid': {'vented':False},
}
BAD = {
    'overlap': ({'pcb_holes':[[4,4]]}, 'PCB post conflicts with lid boss'),
    'oversize_vent': ({'vent_count':30}, 'Vent pattern too large'),
    'duplicate_post': ({'pcb_holes':[[20,15],[20,15]]}, 'PCB posts overlap'),
    'invalid_part': ({'part':'other'}, 'Unknown part'),
    # Default boss is 0.5 mm from wall, so a cut cannot reach it with default dimensions.
    'outside_connector': ({'usb_x':1}, 'Connector outside safe wall area'),
}
import json

def run(out, values):
    args=['openscad','-o',str(out)]
    for key,val in values.items(): args.extend(['-D',f'{key}={json.dumps(val)}'])
    return subprocess.run(args+[str(SCAD)],capture_output=True,text=True)

def main():
    with tempfile.TemporaryDirectory() as td:
        tmp=Path(td)
        for name, vals in CASES.items():
            for part in ['base','lid']:
                out=tmp/f'{name}-{part}.stl'
                r=run(out,dict(vals,part=part))
                assert r.returncode==0 and 'ERROR:' not in r.stderr and out.exists(),r.stderr
                m=trimesh.load_mesh(out)
                expected=[vals.get('inner_x',60)+4.8,vals.get('inner_y',35)+4.8,vals.get('inner_z',18)+2.4 if part=='base' else 2.4]
                assert m.is_watertight and m.is_winding_consistent and m.volume>0 and len(m.split())==1,(name,part)
                assert np.allclose(m.extents,expected,atol=.002),(m.extents,expected)
                if name=='default': shutil.copyfile(out,ROOT/'examples'/out.name)
                print(f'PASS {name}/{part}: watertight, single body, dimensions {m.extents.round(3)} mm')
        for name,(vals,reason) in BAD.items():
            out=tmp/f'{name}.stl'
            r=run(out,vals)
            assert 'ERROR:' in r.stderr and reason in r.stderr and not out.exists(),r.stderr
            print(f'PASS {name}: rejected ({reason})')
if __name__=='__main__': main()
