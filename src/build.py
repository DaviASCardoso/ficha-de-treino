import base64,sys
src,font,out=sys.argv[1:4]
b=base64.b64encode(open(font,'rb').read()).decode()
css='@font-face{font-family:"Bricolage";font-weight:200 800;font-stretch:75% 100%;font-style:normal;font-display:block;src:url(data:font/woff2;base64,'+b+') format("woff2")}'
s=open(src,encoding='utf-8').read()
assert '/*FONT*/' in s
open(out,'w',encoding='utf-8').write(s.replace('/*FONT*/',css))
