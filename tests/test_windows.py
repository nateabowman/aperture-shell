import importlib.util,json,subprocess,sys,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('preferences',ROOT/'shell/scripts/preferences.py');prefs=importlib.util.module_from_spec(spec);spec.loader.exec_module(prefs);sys.modules['preferences']=prefs
spec=importlib.util.spec_from_file_location('windowops',ROOT/'shell/scripts/window-ops.py');ops=importlib.util.module_from_spec(spec);spec.loader.exec_module(ops)
class WindowTests(unittest.TestCase):
 def test_scaled_reserved_and_rotated_bounds(self):
  m={'x':0,'y':0,'width':2560,'height':1600,'scale':1.6,'reserved':[0,56,0,0]}
  self.assertEqual(ops.area(m),[0,56,1600,944]);m['transform']=1;self.assertEqual(ops.area(m),[0,56,1000,1544])
 def test_clamp_snap(self):
  bounds=[0,56,800,544]
  for zone in ('left','right','tl','tr','bl','br','center'):
   b=ops.snap_box(bounds,zone);self.assertEqual(b,ops.clamp(b,bounds))
  with self.assertRaises(ValueError):ops.snap_box(bounds,'invalid')
 def test_window_identity_reorder_close_reopen(self):
  source=(ROOT/'shell/services/WindowModel.js').read_text().replace('.pragma library','')
  program=source+'''\nconst assert=require('assert');
const w=(address,title,focus)=>({address,title,class:'App',mapped:true,workspace:{name:'1'},focusHistoryID:focus});
let a=snapshot([w('0xa','A',0),w('0xb','B',1)],[],'');
let b=snapshot([w('0xb','B',0),w('0xa','Changed',1)],a.order,'');
assert.deepEqual(b.order,['0xa','0xb']);assert.equal(b.active.address,'0xb');assert.equal(b.byAddress['0xa'].title,'Changed');
let c=snapshot([w('0xb','B',0)],b.order,'');assert.deepEqual(c.order,['0xb']);
let d=snapshot([w('0xa','Reopened',0),w('0xb','B',1)],c.order,'');assert.deepEqual(d.order,['0xb','0xa']);
assert.equal(snapshot([w('0xa','A',0)],[],'0xa').list.length,0);
'''
  result=subprocess.run(['node','-e',program],capture_output=True,text=True);self.assertEqual(result.returncode,0,result.stderr)
 def test_invalid_stale_window_and_escaped_dispatch(self):
  w=ops.Windows.__new__(ops.Windows);w.clients=[{'address':'0xaa','mapped':True}]
  for address in ['0xaa;rm -rf /','0xbb','']:
   with self.assertRaises(ValueError):w.window(address)
  calls=[];w.dispatch=calls.append;w.expression('move',w.window('0xaa'),workspace='special:aperture-minimized',follow=False)
  self.assertIn('window = "address:0xaa"',calls[0]);self.assertIn('follow = false',calls[0])
if __name__=='__main__':unittest.main()
