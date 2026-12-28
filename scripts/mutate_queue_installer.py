import re, subprocess, sys
Q='Packages/LabelMac/Sources/LabelInstaller/QueueInstaller.swift'; L='Packages/LabelMac/Sources/LabelMac/QueueInstallationLock.swift'
M=[(Q,'guard isSigned(filterFile) else','guard true else'),
(Q,'== intent.filter.path else','!= nil else'),
(Q,'guard isAbsent(root) else { throw Failure.alreadyInstalled }\n        do','do'),
(Q,'if isAbsent(root) { try? removeSupport() }',''),
(Q,'guard name.hasPrefix(prefix), name.utf8.count == prefix.utf8.count + 32,','guard name.hasPrefix(prefix),'),
(Q,'guard name.hasPrefix(prefix), name.utf8.count','guard name.utf8.count'),
(Q,'name.utf8.suffix(32).allSatisfy({ (0x30...0x39).contains($0) || (0x61...0x66).contains($0) }),',''),
(Q,'return record.intent == expected','_ = expected; return true'),
(Q,'guard rmdir(root) == 0 else { throw Failure.needsManualCheck("\\(root) has no receipt") }\n','_ = rmdir(root)\n'),
(Q,'        } catch QueueCoordinationError.jobsOutstanding {\n            throw Failure.jobsOutstanding\n','\n'),
(Q,'            guard isAbsent(root) else { throw Failure.alreadyInstalled }\n            try forgetPackage()','            try forgetPackage()'),
(Q,'            guard isAbsent(root) else { throw Failure.alreadyInstalled }\n            try forgetPackage()','            guard isAbsent(root) else { throw Failure.alreadyInstalled }'),
(L,'guard Set(entries).isSubset(of: [companion, lock]) else','guard !entries.isEmpty else'),
]
def test():
    r=subprocess.run('xcrun swift test --package-path Packages/LabelMac --filter LabelInstallerTests.QueueInstallerTests',shell=True,capture_output=True,text=True)
    t=r.stdout+r.stderr
    return r.returncode,sorted(set(re.findall(r"QueueInstallerTests (test\w+)\]' failed",t))),[l for l in t.splitlines() if ': error:' in l and 'XCT' not in l][:2]
print('unchanged',test(),flush=True)
for i,(f,a,b) in enumerate(M):
    if i not in (4,5,6,7,10): continue
    s=open(f).read(); assert s.count(a)==1,(i,s.count(a),a)
    try: open(f,'w').write(s.replace(a,b)); print(i,a[:60].strip().replace('\n',' '),test(),flush=True)
    finally: open(f,'w').write(s)
