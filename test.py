# steers the real WebView through its debug socket (debug builds only)
import subprocess,json,urllib.request,time,sys
subprocess.run('pip install -q websocket-client',shell=True)
import websocket
sh=lambda c:subprocess.run(c,shell=True,capture_output=True,text=True).stdout
shot=lambda n:sh(f'adb exec-out screencap -p > out/{n}.png')
def ev(js):
    pid=sh('adb shell pidof pl.sajmon.heli3d').strip()
    sh(f'adb forward tcp:9222 localabstract:webview_devtools_remote_{pid}')
    t=json.load(urllib.request.urlopen('http://localhost:9222/json'))[0]
    w=websocket.create_connection(t['webSocketDebuggerUrl'],suppress_origin=True,timeout=60)
    w.send(json.dumps({'id':1,'method':'Runtime.evaluate','params':{'expression':js,'returnByValue':True}}))
    while True:
        m=json.loads(w.recv())
        if m.get('id')==1:w.close();return m['result']['result'].get('value',m)
S="JSON.stringify({url:location.href,upd:document.getElementById('mUpd').textContent,font:document.fonts.check('20px \"Saira Stencil One\"'),wh:[innerWidth,innerHeight],mode:apacheGame.mode})"
print('start',ev(S))
ev("localStorage.setItem('apache-best','777')")
ev("document.getElementById('mUpd').click()");time.sleep(12);shot(2)
print('page',ev("document.getElementById('page').innerText"))
ev("document.getElementById('updGo').click()");time.sleep(40);shot(3)
print('after',ev(S))
ev("document.getElementById('mUpd').click()");time.sleep(8);print('page',ev("document.getElementById('page').innerText"));shot(4)
sh('adb shell input keyevent 4');time.sleep(2);print('opt hidden',ev("document.getElementById('opt').hidden"))
sh('adb shell am force-stop pl.sajmon.heli3d');sh('adb shell am start -W -n pl.sajmon.heli3d/.MainActivity');time.sleep(25)
print('restart',ev(S),'best',ev("localStorage.getItem('apache-best')"))
ev("document.getElementById('go').click()");time.sleep(25);shot(5);print('mode',ev('apacheGame.mode'))
sh('adb shell input keyevent 4');time.sleep(3);print('back',ev('apacheGame.mode'))
