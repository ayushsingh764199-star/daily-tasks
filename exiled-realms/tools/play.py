import sys,asyncio,os
from playwright.async_api import async_playwright
ROOT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game')
CT={'html':'text/html','js':'text/javascript','json':'application/json','jpg':'image/jpeg','woff2':'font/woff2'}
async def page(p,w=800,h=380):
    b=await p.chromium.launch(args=['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--autoplay-policy=no-user-gesture-required']); c=await b.new_context(viewport={'width':w,'height':h},has_touch=True); pg=await c.new_page()
    pg.on('console',lambda m:print('LOG',m.text[:600]) if m.type=='error' or (m.type=='warning' and 'GPU stall' not in m.text) else None); pg.on('pageerror',lambda e:print('ERR',str(e)[:500], (e.stack or '')[:300]))
    async def r(rt):
        f=ROOT+rt.request.url[8:].split('?')[0].split('#')[0]; f+='index.html' if f.endswith('/') else ''
        await (rt.fulfill(path=f,content_type=CT.get(f.split('.')[-1],'application/octet-stream')) if os.path.exists(f) else rt.fulfill(status=404))
    await pg.route('http://g/**',r); await pg.goto('http://g/#test'); await pg.wait_for_function('window.G||document.getElementById("lt").textContent.includes("couldn")',timeout=120000); return b,pg
