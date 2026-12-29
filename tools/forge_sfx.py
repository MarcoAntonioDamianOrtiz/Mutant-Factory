"""Synthesize seven short, non-musical effects in one seekable sound bank."""
import numpy as np, wave,sys
rng=np.random.default_rng(388)
r=44100
t=np.arange(r*2)/r
n=rng.normal(size=len(t))
def s(f):return np.sin(2*np.pi*f*t)
def decay(k):return np.exp(-k*t)
def low(n,size):return np.convolve(n,np.ones(size)/np.sqrt(size),'same')
def drop(f,a,k):return np.sin(2*np.pi*(f*t+a*(1-decay(k))/k))
rock=low(n,100)
def metal(fs):
 return sum(s(f)*decay(3+i*1.8) for i,f in enumerate(fs))/len(fs)**.5
bank=[drop(49,153,33)*decay(13)+low(n,20)*decay(32),
metal([305,612,1487,2641,4091])+rock*decay(19),
(n-low(n,3)/2)*(s(16)>.57)*decay(3)+s(720+91*s(6))*.3*decay(3),
low(n,21)*decay(3)+drop(80,106,7)*decay(5)+n*(rng.random(len(t))>.986)*decay(3),
rock*decay(2)+n*decay(21)+drop(41,166,11)*decay(2.4),
metal([1081,2523,4254,5904,7273])+np.roll(metal([1874,3011,5202])*decay(4),3800)+n*decay(20)*.41,
drop(50,503,4)*decay(2.9)+drop(88,511,4.3)*decay(3)+rock*decay(4)*.45]
with wave.open(sys.argv[1],"wb") as w:
 w.setparams((1,2,r,0,'NONE','NONE'))
 for a in bank:
  z=np.tanh(a*.74)*np.clip(t*850,0,1)*np.clip((1.67-t)*6,0,1)
  w.writeframes((z*29000).astype('<i2').tobytes())
