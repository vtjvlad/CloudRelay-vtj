#!/usr/bin/env python3
import sys, shutil, pathlib
src=pathlib.Path(sys.argv[1]).expanduser().resolve(); dst=src.with_name(src.name+'-v0.4')
if dst.exists(): sys.exit('Destination exists: '+str(dst))
e=src/'Sources/RcloneMac/Engine.swift'; d=src/'Sources/RcloneMac/Dashboard.swift'
if not e.is_file() or not d.is_file(): sys.exit('Expected CloudRelay v0.3 source folder')
a=e.read_text(); b=d.read_text()
def replace(s,old,new):
 if s.count(old)!=1: raise SystemExit('Unexpected source: '+old[:100])
 return s.replace(old,new,1)
a=replace(a,'let host: String }','let host: String; let extra: [String] }')
a=replace(a,'@Published var operation =','@Published var extraFlags = ""\n    @Published var excludes = ""\n    @Published var operation =')
a=replace(a,'func enqueue() { guard','func enqueue() { guard let extra = transferArguments() else { return }; guard')
a=replace(a,'dry: dryRun, host: host))','dry: dryRun, host: host, extra: extra))')
a=replace(a,'host = j.host; start()','host = j.host; start(extraOverride: j.extra)')
a=replace(a,'func start() {','func start(extraOverride: [String]? = nil) {\n        guard let extra = extraOverride ?? transferArguments() else { return }')
a=replace(a,'+ ["--", source, destination], host: host, port: port)','+ extra + ["--", source, destination], host: host, port: port)')
a=replace(a,'struct CloudEntry: Decodable, Identifiable {','struct CloudEntry: Decodable, Identifiable { var ModTime: String?; var MimeType: String?;')
# extensions require same file for private engine access, use public configure
b=replace(b,'            progressView\n','            Surface { ArgumentEditor(m: m) }\n            progressView\n')
start=b.index('    private var explorerView: some View {'); end=b.index('    private var logView:',start)
b=b[:start]+'''    private var explorerView: some View {
        Surface { CloudBrowser(m: m, onTransfer: { section = "Transfer" }) }
    }
'''+b[end:]
# check all anchors before copy
shutil.copytree(src,dst,ignore=shutil.ignore_patterns('.build','dist','.git','.swiftpm'))
base=dst/'Sources/RcloneMac'; (base/'Engine.swift').write_text(a); (base/'Dashboard.swift').write_text(b)
for f in ['ArgumentEditor.swift','CloudBrowser.swift']: shutil.copy2(pathlib.Path(__file__).parent/f,base/f)
p=dst/'build.sh'; p.write_text(p.read_text().replace('0.3.0','0.4.0')); print(dst)
