"""Temporary, never merged: break each safeguard and see whether a test notices."""
import re, subprocess, sys
F='Packages/LabelMac/Sources/LabelInstaller/QueueInstallationFiles.swift'
M={
'parent identity':('              Self.identity(info) == identity else { return .parentIdentityChanged }','              Self.identity(info) != nil else { return .parentIdentityChanged }'),
'exclusive create':('O_RDWR | O_CREAT | O_EXCL | O_NOFOLLOW','O_RDWR | O_CREAT | O_NOFOLLOW'),
'links in the path':('O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW_ANY','O_RDONLY | O_DIRECTORY | O_CLOEXEC'),
'file mode':('fchmod(file.value, mode_t(artifact.mode.rawValue)) == 0, ',''),
'root mode':('fchmod(root.value, mode_t(artifact.mode.rawValue)) == 0,\n              ',''),
'checked before removal':('              artifact.validationFailure(against: .present(state)) == nil,\n',''),
'only the receipt left':('              entries(of: directory) == [journalName],\n',''),
'receipt contents':('              text.utf8.elementsEqual(contents.utf8),\n',''),
'not empty':('            if errno == ENOTEMPTY { return .artifactChanged }\n',''),
'access entries':('noExtendedACL(file.value) ? .noWriteGrantsBeyondOwner : .unknown','.noWriteGrantsBeyondOwner'),
'signature':('== errSecSuccess ? .valid : .invalidOrAbsent','== errSecSuccess ? .valid : .valid'),
'payload digest':('where Self.digest(contents[artifact.path]!) != artifact.contentSHA256','where false'),
'owner':('        id == root ? 0 : id == 0 ? Int(Int32.max) : Int(exactly: id).map { min($0, Int(Int32.max)) }!','        0'),
}
def run():
    r=subprocess.run(['xcrun','swift','test','--package-path','Packages/LabelMac','--filter','LabelInstallerTests.QueueInstallationFilesTests'],capture_output=True,text=True)
    return r.returncode,r.stdout+r.stderr
code,text=run(); print('baseline',code,flush=True)
if code: print(text[-6000:]); sys.exit(1)
source=open(F).read(); survived=[]
for name,(a,b) in [(k,M[k]) for k in ('checked before removal',)]:
    assert source.count(a)==1,(name,source.count(a))
    open(F,'w').write(source.replace(a,b)); code,text=run(); open(F,'w').write(source)
    hits=sorted(set(re.findall(r'error: -\[LabelInstallerTests\.\w+ (\w+)\]',text)))
    print(name,'CAUGHT' if hits else 'SURVIVED',hits,'' if hits else text[-1500:],flush=True)
    if not hits: survived.append(name)
sys.exit(bool(survived))
