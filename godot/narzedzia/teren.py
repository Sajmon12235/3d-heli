#!/usr/bin/env python3
"""Z układu plansz (uklad.json, wyciągnięty ze starej wersji gry) robi:
dane/swiat<n>.txt   pozycje drzew, skał i budynków: nazwa x z skala obrót
grafika/mapa<n>.png cienie pod obiektami (R), wydeptanie przy drogach (G), 3 piksele na jednostkę
grafika/szum.png    kafelkowy szum: drobny (R), plamy (G), pęknięcia (B), zmarszczki piasku (A)
python3 narzedzia/teren.py   (z katalogu projektu)"""
import json,math,numpy as np
from PIL import Image
from scipy import ndimage as nd
U=json.load(open('narzedzia/uklad.json'))
X0,X1,Z0,Z1,S=-160,160,-450,90,3
R={'palm':1.5,'jtree':2.3,'tree':1.5,'pine':1.3,'fern':.7,'bush':.6,'stone':1.1,'jstone':1.1,'grass':0,'lamp':.25,'mast':.5,'goal':0,'bench':.8,'lw':0,'lb':0,'sock':.3,'fo':3.8,'tank':6.8,'tower':0}
B={'fa':(12,8),'fb':(9,9),'of':(9.4,9.4),'sh':(12,8),'ta':(12,6.6),'tb':(12,6.6),'house':(4.2,3.6),'hut':(3.8,4.4),'slab':(15,8),'c0':(1.8,3.9),'c1':(1.8,3.9),'c2':(1.8,3.9),'h0':(20.5,15),'h1':(20.5,15),'h2':(20.5,15),'term':(45,13),'conts':(20,12),'bow':(2.2,6),'cart':(1.6,9),'ja':(5,42),'jb':(5,42)}
def szum():
    n=512; r=np.random.default_rng(5)
    def fbm(lo,hi,p):
        f=np.fft.fftfreq(n)*n; k=np.hypot(*np.meshgrid(f,f)); a=np.where((k>=lo)&(k<=hi),1/np.maximum(k,1)**p,0)*np.exp(2j*np.pi*r.random((n,n))); v=np.fft.ifft2(a).real; v=(v-v.mean())/v.std(); return np.clip(.5+v*.19,0,1)
    y,x=np.mgrid[:n,:n]; pk=r.random((70,2))*n; d=np.full((2,n,n),1e9)
    wx,wy=(fbm(3,40,1.4)-.5)*46,(fbm(3,40,1.4)-.5)*46
    for q in pk:
        a=np.abs(x+wx-q[0])%n; b=np.abs(y+wy-q[1])%n; e=np.hypot(np.minimum(a,n-a),np.minimum(b,n-b)); m=e<d[0]; d[1]=np.where(m,d[0],np.minimum(d[1],e)); d[0]=np.where(m,e,d[0])
    pek=np.clip((d[1]-d[0])/7,0,1)
    fala=y*2*np.pi*22/n+(fbm(1,7,1.6)-.5)*26+(fbm(8,30,1.5)-.5)*3; s=np.sin(fala); zm=.5+.5*np.where(s>0,np.abs(s)**.8,-(np.abs(s)**1.0)*.75)
    return np.stack([fbm(16,220,.75),fbm(1,14,1.35),pek,zm],-1)
Image.fromarray((szum()*255).round().astype('uint8'),'RGBA').save('grafika/szum.png')
def prost(P,x,z,w,d,a,m=0): # odległość od prostokąta obróconego o a
    c,s=math.cos(a),math.sin(a); u=(P[0]-x)*c-(P[1]-z)*s; v=(P[0]-x)*s+(P[1]-z)*c; return np.hypot(np.maximum(np.abs(u)-w/2,0),np.maximum(np.abs(v)-d/2,0))
for w in range(4):
    W,H=(X1-X0)*S,(Z1-Z0)*S; zz,xx=np.mgrid[:H,:W]; P=(xx/S+X0+.5/S,zz/S+Z0+.5/S); ao=np.zeros((H,W)); dr=np.zeros((H,W)); lin=[]
    def okno(x,z,r):
        a,b,c,e=[int(v) for v in ((x-r-X0)*S,(x+r-X0)*S+2,(z-r-Z0)*S,(z+r-Z0)*S+2)]; a=max(a,0);c=max(c,0)
        return None if b<=a or e<=c or a>=W or c>=H else (slice(c,min(e,H)),slice(a,min(b,W)))
    def cien(x,z,f,sila,rozm,zasieg):
        o=okno(x,z,zasieg)
        if o: d=f((P[0][o],P[1][o])); ao[o]=np.maximum(ao[o],sila*np.clip(1-d/rozm,0,1)**1.6)
    for ww,n,l in U['put']:
        if ww!=w: continue
        for q in l:
            x,z,s,a=(q+[0])[:4] if n!='mesa' else (q[0],q[1],q[2],0)
            if n=='bridge': lin.append(('most',x,z,1,a)); continue
            if n=='mesa': lin.append((n,x,z,q[2],q[3])); cien(x,z,lambda p:np.maximum(np.hypot(p[0]-x,p[1]-z)-s*1.22,0),.62,s*.5+1.4,s*2+4); continue
            lin.append(({'tower':'wieza'}.get(n,n) if w==3 else n,x,z,s,a))
            if n in B: bw,bd=B[n]; cien(x,z,lambda p:prost(p,x,z,bw*s,bd*s,a),.72 if n not in('c0','c1','c2') else .8,2.3 if bw>3 else .8,(bw+bd)*s*.6+3)
            elif R.get(n,1): r=R.get(n,1)*s; cien(x,z,lambda p:np.maximum(np.hypot(p[0]-x,p[1]-z)-r*.35,0),.5,r*.95,r*2+1)
    if w<2:
        L=[l.split() for l in open(f'dane/plansza{w}.txt')]; N=[(float(q[1]),float(q[2])) for q in L if q and q[0]=='node']; D=np.full((H,W),99.)
        for a,b in [(int(q[1]),int(q[2])) for q in L if q and q[0]=='edge']:
            (ax,az),(bx,bz)=N[a],N[b]; dx,dz=bx-ax,bz-az; t=np.clip(((P[0]-ax)*dx+(P[1]-az)*dz)/(dx*dx+dz*dz),0,1); D=np.minimum(D,np.hypot(P[0]-ax-dx*t,P[1]-az-dz*t))
        dr=np.clip(1-(D-3)/5,0,1)
    Image.fromarray((np.stack([nd.gaussian_filter(ao,.7),dr,ao*0],-1)*255).round().clip(0,255).astype('uint8'),'RGB').save(f'grafika/mapa{w}.png',optimize=True)
    open(f'dane/swiat{w}.txt','w').write('\n'.join('%s %.2f %.2f %.3f %.3f'%q for q in lin)+'\n'); print(w,len(lin))
