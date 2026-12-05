#!/usr/bin/env python3
"""Verifica metadados do repositório; os gates de linguagens de programação ficam em quality_gates.py."""
import argparse
import json
from pathlib import Path
import re
import sys

REQUIRED=['README.md','LICENSE','NOTICE','SECURITY.md','CONTRIBUTING.md','CHANGELOG.md','.gitignore','.editorconfig','.github/CODEOWNERS','.github/pull_request_template.md']
# Exigidos somente nos repositórios que distribuem o Quality Framework.
FRAMEWORK=['Makefile','.terraform-version','governance/repository.json','governance/portable-toolchain.lock.json','governance/quality-requirements.lock','governance/tflint-builtin.hcl']

def check(root):
    problems=[]
    framework=(root/'scripts/quality_gates.py').is_file()
    for name in REQUIRED+(FRAMEWORK if framework else []):
        if not (root/name).is_file() or not (root/name).read_text().strip():problems.append('Missing/empty required file: '+name)
    for path in root.rglob('*'):
        if not path.is_file() or any(p in {'.git','local','__pycache__','.terraform'} for p in path.relative_to(root).parts):continue
        if path.suffix not in {'.md','.py','.tf','.json','.example','.hcl','.yml'}:continue
        text=path.read_text()
        if re.search(r'/home/[A-Za-z0-9_.-]+/',text):problems.append('Personal host path: '+str(path.relative_to(root)))
        if path.suffix=='.tf':
            for source in re.findall(r'source\s*=\s*"(git::[^"]+)"',text):
                if not re.search(r'[?&]ref=[0-9a-f]{40}(?:&|$)',source):problems.append('Mutable remote module reference: '+str(path.relative_to(root)))
        if path.name.endswith('.yml') or path.name.endswith('.yml.example'):
            if re.search(r'pull_request_target|id-token:\s*write|secrets:\s*inherit',text):problems.append('Unsafe workflow boundary')
            for action in re.findall(r'uses:\s*(\S+)',text):
                if not action.startswith('./') and not re.search(r'@[0-9a-f]{40}$',action):problems.append('Unpinned action: '+action)
    if (root/'.terraform-version').is_file() and (root/'.terraform-version').read_text().strip()!='1.15.8':problems.append('Unapproved Terraform CLI version')
    return {'status':'FAIL' if problems else 'PASS','problems':problems,'remote_operations':False,'coverage':'Metadata, host-path hygiene, Git-source immutability and workflow textual controls; not an HCL/YAML semantic parser or secret scanner'}

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--root',type=Path,default=Path.cwd());a=p.parse_args();r=check(a.root);print(json.dumps(r,indent=2));sys.exit(r['status']!='PASS')
