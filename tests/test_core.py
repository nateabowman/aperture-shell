import copy,hashlib,importlib.util,json,os,stat,subprocess,tempfile,unittest
from pathlib import Path
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('preferences',ROOT/'shell/scripts/preferences.py');prefs=importlib.util.module_from_spec(spec);spec.loader.exec_module(prefs)
class Preferences(unittest.TestCase):
 def setUp(self):
  self.tmp=tempfile.TemporaryDirectory();self.addCleanup(self.tmp.cleanup);self.store=prefs.Store(Path(self.tmp.name)/'config',Path(self.tmp.name)/'state')
 def test_atomic_restart_and_private_permissions(self):
  v=copy.deepcopy(self.store.value);v['appearance']['dark']=True;self.store.save(v)
  self.assertTrue(prefs.Store(self.store.path.parents[1]).value['appearance']['dark'])
  self.assertEqual(stat.S_IMODE(self.store.path.stat().st_mode),0o600)
 def test_last_good_corruption_recovery(self):
  v=copy.deepcopy(self.store.value);v['appearance']['dark']=True;self.store.save(v)
  v['appearance']['dark']=False;self.store.save(v);self.store.path.write_text('{broken')
  s=prefs.Store(self.store.path.parents[1]);self.assertTrue(s.value['appearance']['dark']);self.assertIn('Recovered',s.message);self.assertEqual(self.store.path.read_text(),'{broken')
 def test_failed_write_preserves_preferences(self):
  self.store.save(self.store.value);before=self.store.path.read_bytes()
  with patch.object(prefs.os,'replace',side_effect=PermissionError('denied')):
   with self.assertRaises(PermissionError):self.store.save(self.store.value)
  self.assertEqual(before,self.store.path.read_bytes());self.assertFalse(list(self.store.path.parent.glob('.*')))
 def test_reject_secrets_wrong_types_ranges_and_order(self):
  for section,key,value in [('appearance','dark',1),('appearance','textScale',float('nan')),('appearance','textScale',20),('motion','mode','invalid'),('sound','password','secret'),('idle','lockAfter',86400)]:
   v=copy.deepcopy(self.store.value);v[section][key]=value
   with self.assertRaises(ValueError):prefs.validate(v)
 def test_import_export_reset(self):
  self.store.request({'action':'set','section':'appearance','key':'work','value':True});out=Path(self.tmp.name)/'export.json';self.store.request({'action':'export','path':str(out)})
  self.store.request({'action':'reset','section':'appearance'});self.assertFalse(self.store.value['appearance']['work'])
  self.store.request({'action':'import','path':str(out)});self.assertTrue(self.store.value['appearance']['work'])
 def test_duplicate_keys_and_oversize_rejected(self):
  self.store.path.parent.mkdir(parents=True);self.store.path.write_text('{"version":1,"version":1}')
  with self.assertRaises(ValueError):prefs.read_json(self.store.path)
  self.store.path.write_bytes(b' '* (prefs.MAX_BYTES+1))
  with self.assertRaises(ValueError):prefs.read_json(self.store.path)
class Installer(unittest.TestCase):
 def run_installer(self,root,*args):return subprocess.run(['python3',str(ROOT/'install.py'),*args,'--root',str(root)],capture_output=True,text=True)
 def test_user_system_install_reinstall_remove_restore(self):
  for scope in ('user','system'):
   with tempfile.TemporaryDirectory() as td:
    root=Path(td);prior=root/('.local/bin/aperturectl' if scope=='user' else 'etc/greetd/aperture.toml');prior.parent.mkdir(parents=True);prior.write_text('prior\n');prior.chmod(0o640)
    self.assertEqual(self.run_installer(root,'install','--scope',scope).returncode,0);self.assertEqual(prior.read_text(),'prior\n')
    for _ in range(2):self.assertEqual(self.run_installer(root,'install','--scope',scope,'--apply').returncode,0)
    self.assertEqual(self.run_installer(root,'remove','--scope',scope,'--apply').returncode,0);self.assertEqual(prior.read_text(),'prior\n');self.assertEqual(stat.S_IMODE(prior.stat().st_mode),0o640)
 def test_refuse_locally_changed_files(self):
  with tempfile.TemporaryDirectory() as td:
   root=Path(td);self.run_installer(root,'install','--apply');f=root/'.local/bin/aperturectl';f.write_text('custom')
   self.assertNotEqual(self.run_installer(root,'remove','--apply').returncode,0);self.assertEqual(f.read_text(),'custom')
if __name__=='__main__':unittest.main()
