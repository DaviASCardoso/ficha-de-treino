import zipfile,sys
src,dst=sys.argv[1:3]
zin=zipfile.ZipFile(src);f=open(dst,'wb');zout=zipfile.ZipFile(f,'w')
for info in zin.infolist():
    data=zin.read(info.filename)
    ni=zipfile.ZipInfo(info.filename,date_time=info.date_time);ni.external_attr=info.external_attr
    stored=info.compress_type==0 or info.filename=="resources.arsc" or info.filename.endswith(".png")
    ni.compress_type=zipfile.ZIP_STORED if stored else zipfile.ZIP_DEFLATED
    if stored:
        off=f.tell()+30+len(ni.filename.encode());ni.extra=b"\x00"*((-off)%4)
    zout.writestr(ni,data)
zout.close()
z=zipfile.ZipFile(dst)
assert all((i.header_offset+30+len(i.filename.encode())+len(zipfile.ZipFile(dst).open(i)._fileobj.name if False else b'')+0)>=0 for i in z.infolist())
import struct
raw=open(dst,'rb').read()
for i in z.infolist():
    if i.compress_type==0:
        n,e=struct.unpack('<HH',raw[i.header_offset+26:i.header_offset+30]);assert (i.header_offset+30+n+e)%4==0,i.filename
print('aligned ok')
