#!/usr/bin/env python3
"""Robi dźwięki wybuchów: dzwieki/wybuch0-2.wav (pojazdy), wybuch_d0-1.wav (duże cele), wybuch_p0-1.wav (trafienie w powietrzu).
Główna energia leży między 100 Hz a 3 kHz, bo głośnik telefonu nie gra niższych tonów. python3 narzedzia/wybuchy.py (z katalogu projektu)"""
import numpy as np, wave
from scipy import signal as sg
R=32000
def pas(x,lo,hi): return sg.sosfilt(sg.butter(2,[lo,hi],'band',fs=R,output='sos'),x)
def wybuch(ziarno,dl,cialo,basy,odl,drugi,pogl):
    r=np.random.default_rng(ziarno); n=int(R*dl); t=np.arange(n)/R; sz=lambda: r.normal(size=n)
    def huk(t0,k): # uderzenie, kula ognia i pomruk
        u=np.maximum(t-t0,0); m=(t>=t0).astype(float)
        trzask=sg.sosfilt(sg.butter(2,1400,'high',fs=R,output='sos'),sz())*np.exp(-u/.011)*m*.9
        f=basy*(.34+.66*np.exp(-u/.055)); grzmot=np.tanh(3.2*np.sin(2*np.pi*np.cumsum(f*m)/R))*np.exp(-u/(.13*cialo))*m*.75
        s=sz(); war=[(3800,.05),(1700,.13),(800,.3),(380,.6)]; ogien=sum(pas(s,g*.28,g)/np.std(pas(s,g*.28,g))*np.exp(-u/(z*cialo))*(1-np.exp(-u/.003))*w for (g,z),w in zip(war,[.34,.36,.34,.26]))*m
        return k*(trzask+grzmot+ogien)
    x=huk(.0,1.0)
    if drugi: x+=huk(drugi,.62) # zapala się paliwo
    # trzask ognia i odłamki blachy spadające na ziemię
    imp=np.zeros(n); 
    for a in r.uniform(.12,dl*.75,int(46*odl)): imp[int(a*R)]=r.normal()*np.exp(-a/.55)
    x+=pas(imp,900,5200)*3.4*odl
    for a in r.uniform(.28,dl*.62,int(7*odl)):
        i=int(a*R); u=t[:n-i]; b=r.uniform(420,900); x[i:]+=sum(np.sin(2*np.pi*b*q*u+r.uniform(0,6))*np.exp(-u/r.uniform(.03,.11))/(j+1) for j,q in enumerate([1,1.53,2.41,3.17]))*.085*np.exp(-a/.7)
    # echo otwartej przestrzeni
    m=int(R*.9); ir=r.normal(size=m)*np.exp(-np.arange(m)/R/.24); ir=sg.sosfilt(sg.butter(2,[160,1500],'band',fs=R,output='sos'),ir); ir/=np.sqrt((ir**2).sum()); x=x+pogl*sg.fftconvolve(x,ir)[:n]
    x=sg.sosfilt(sg.butter(2,55,'high',fs=R,output='sos'),x); x=np.tanh(x/np.abs(x).max()*2.6); x*=np.minimum(1,(dl-t)/.35); return x/np.abs(x).max()*.94
def zapisz(n,x):
    w=wave.open(f'dzwieki/{n}.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
    F=np.abs(np.fft.rfft(x))**2; f=np.fft.rfftfreq(len(x),1/R); print(n,'%.1f s, rms %.2f, powyżej 150 Hz: %d%%'%(len(x)/R,(x**2).mean()**.5,100*F[f>150].sum()/F.sum()))
for i,(b,d) in enumerate([(210,.13),(180,0),(235,.19)]): zapisz(f'wybuch{i}',wybuch(11+i,1.7,1.0,b,1.0,d,.3))
for i,(b,d) in enumerate([(150,.22),(135,.31)]): zapisz(f'wybuch_d{i}',wybuch(31+i,2.9,1.75,b,1.5,d,.45))
for i,b in enumerate([260,300]): zapisz(f'wybuch_p{i}',wybuch(51+i,1.4,.8,b,.5,0,.5))
