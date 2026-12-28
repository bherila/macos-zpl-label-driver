#!/usr/bin/env python3
"""Standard-library fixture integrity/metadata checks. Does not parse/render PDFs."""
from __future__ import annotations
import hashlib
import json
import math
import re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]

def validate(root=ROOT):
    manifest=json.loads((root/'Fixtures/generated/manifest.json').read_text())
    if manifest['schemaVersion'] != 1: raise ValueError('Unsupported fixture schema')
    seen=set();pdfs=pages=html=0;annotation_form=encrypted_input=False
    for f in manifest['fixtures']:
        path=(root/f['path']).resolve()
        if not path.is_relative_to((root/'Fixtures/generated').resolve()) or f['id'] in seen:
            raise ValueError('Duplicate/escaping fixture')
        seen.add(f['id']);data=path.read_bytes()
        if len(data)!=f['bytes'] or hashlib.sha256(data).hexdigest()!=f['sha256']:
            raise ValueError('Fixture content differs from committed manifest')
        if f['license']!='MIT': raise ValueError('Unexpected generated fixture license')
        if path.suffix=='.pdf':
            pdfs+=1;pages+=f['pageCount']
            if not data.startswith(b'%PDF-') or b'%%EOF' not in data[-30:]: raise ValueError('PDF envelope mismatch')
            if len(f['pages'])!=f['pageCount']: raise ValueError('Page metadata mismatch')
            for p in f['pages']:
                if p['rotation'] not in [0,90,180,270] or p['userUnit'] not in [1,2]: raise ValueError('Unsupported synthetic geometry')
                for box in [p['mediaBox'],p['cropBox']]:
                    if len(box)!=4 or not all(math.isfinite(v) for v in box) or box[2]<=box[0] or box[3]<=box[1]: raise ValueError('Bad box')
                for r in p['regions']:
                    x,y,w,h=r['uprightNormalizedRect']
                    if not all(math.isfinite(v) for v in (x,y,w,h)) or x < -1e-9 or y < -1e-9 or w<=0 or h<=0 or x+w>1+1e-9 or y+h>1+1e-9: raise ValueError('Bad normalized region')
            if f['id']=='annotation-form':
                annotation_form=True
                if f.get('annotationPolicyExpectation')!='reject' or f.get('expectedFormFields')!={'synthetic_reference':'FORM-TEST-123'}:
                    raise ValueError('Annotation/form fixture contract mismatch')
            if f['id']=='encrypted-input':
                encrypted_input=True
                if f.get('family')!='damaged-encrypted' or f.get('encryptionExpectation')!='reject-without-password' or f.get('syntheticFixturePassword')!='LPD-TEST-ONLY':
                    raise ValueError('Encrypted fixture contract mismatch')
        elif path.suffix=='.html':
            html+=1
            if b'<script' in data or b'http://' in data.replace(b'http://www.w3.org/2000/svg',b'') or b'https://' in data: raise ValueError('Unexpected external/active fixture asset')
    if not pdfs or not html or not annotation_form or not encrypted_input: raise ValueError('Missing concrete fixtures')
    return pdfs,pages,html

def validate_labelmerge(root=ROOT):
    """PDFs produced by LabelMerge's own code. Every file present must be listed, and the reverse."""
    directory=root/'Fixtures/labelmerge'
    manifest=json.loads((directory/'manifest.json').read_text())
    if manifest['schemaVersion'] != 1: raise ValueError('Unsupported LabelMerge fixture schema')
    if manifest['license'] != 'MIT' or manifest['physicalQualification'] != 'not-run': raise ValueError('Unexpected LabelMerge fixture claim')
    source=manifest['source']
    if source['repository'] != 'https://github.com/bherila/labelmerge' or not re.fullmatch('[0-9a-f]{40}',source['commit']): raise ValueError('LabelMerge source commit is not recorded')
    seen=set();pages=0
    for f in manifest['fixtures']:
        name=f['path'].removeprefix('Fixtures/labelmerge/')
        if not re.fullmatch(r'[a-z0-9-]+\.pdf',name) or name in seen: raise ValueError('Duplicate/escaping LabelMerge fixture')
        seen.add(name);pages+=f['pageCount'];data=(directory/name).read_bytes()
        if len(data)!=f['bytes'] or hashlib.sha256(data).hexdigest()!=f['sha256']: raise ValueError('LabelMerge fixture content differs from committed manifest')
        if not data.startswith(b'%PDF-') or b'%%EOF' not in data[-30:]: raise ValueError('LabelMerge PDF envelope mismatch')
        width,height=f['pageSize']
        if f['pageCount']<1 or not f['labels']: raise ValueError('LabelMerge fixture describes no label')
        for x,y,w,h in f['labels']:
            if not all(math.isfinite(v) for v in (x,y,w,h)) or x<0 or y<0 or w<=0 or h<=0 or x+w>width or y+h>height: raise ValueError('LabelMerge label lies outside its page')
    present={p.name for p in directory.iterdir()}-{'manifest.json'}
    if present!=seen: raise ValueError('LabelMerge fixture directory and manifest disagree')
    return len(seen),pages
if __name__=='__main__':
    p,n,h=validate();print(f'Fixture integrity: {p} PDFs / {n} pages + {h} standalone HTML files')
    p,n=validate_labelmerge();print(f'LabelMerge fixture integrity: {p} PDFs / {n} pages')
