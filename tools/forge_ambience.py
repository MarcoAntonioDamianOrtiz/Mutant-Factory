"""Efectos originales, sin música. La segunda sección es un bucle de motor."""
import wave,sys,numpy as np
r=44100
t=np.arange(4*r)/r
rng=np.random.default_rng(390)
low=np.convolve(rng.normal(size=t.size),np.ones(128)/128**.5,'same')
s=lambda phase:np.sin(2*np.pi*phase)
env=lambda x:np.clip(x*50,0,1)
boom=(low*.72+s(51*t+3*(1-np.exp(-32*t))))*np.exp(-7*t)
res=s(73*t+.07*s(t*4))*.35*env(t-.45)*np.clip(1.5-t,0,1)
hum=.32*s(t*72)+.17*s(t*146)+.07*s(t*218)
sound=(boom+res)*env(1.55-t)+hum*env(t-1.95)*env(4-t)
with wave.open(sys.argv[1],"wb") as w:
 w.setparams((1,2,r,0,'NONE','NONE'))
 w.writeframes((np.tanh(sound)*28000).astype('<i2').tobytes())
