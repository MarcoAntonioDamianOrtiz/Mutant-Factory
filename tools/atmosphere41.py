"""Mezclas de Invernadero y efectos propios. Usar con la carpeta de audio original."""
import wave,sys,numpy as np
from pathlib import Path
root=Path(sys.argv[1])
with wave.open(str(next(root.glob("music-40s*.wav")))) as w:
    r=w.getframerate()
    src=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,w.getnchannels()).mean(1)
rng=np.random.default_rng(412)
def save(name,x):
    with wave.open(str(root/(name+".wav")),"wb") as w:
        w.setparams((1,2,r,0,"NONE","NONE"))
        w.writeframes((x*26000/max(abs(x))).astype("<i2").tobytes())
def band(x,c,width):
    f=np.fft.rfftfreq(len(x),1/r)
    return np.fft.irfft(np.fft.rfft(x)*np.exp(-.5*((f-c)/width)**2))
def echo(x):
    return sum(np.roll(x,int(r*.57*i))*.59**i for i in range(6))
# Dos arreglos ambientales a partir de las pistas originales de la fábrica.
x=src[:r*30]
def stretch(x,k):
    return np.interp(np.arange(int(len(x)*k))/k,np.arange(len(x)),x)
save("Boreal41",echo(band(stretch(x[::-1],1.3),350,640)))
save("Cumbre41",echo(stretch(np.roll(x,12*r),.875))+.32*stretch(np.roll(x,14*r),.875))
t=np.arange(r*10)/r
n=rng.normal(size=len(t))
bass=band(n,73,32)
save("Caldera41",bass*(.8+.24*np.sin(t*np.pi*1.2))+.17*band(n,190,80))
save("Trueno41",echo((bass+.18*band(n,720,620))*np.minimum(1,t*42)*np.exp(-t*.89)))
save("Vacio41",echo(band(n,198,8)+.6*band(n,435,10))*(.6+.35*np.cos(t*np.pi*.4)))
