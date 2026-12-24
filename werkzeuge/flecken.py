import numpy as np
from PIL import Image, ImageDraw, ImageFilter
r=np.random.default_rng(4); N=512
def rausch(s,o=5):
    a=np.zeros((N,N))
    for i in range(o):
        k=s*2**i; b=Image.fromarray((r.random((k+1,k+1))*255).astype('u1')).resize((N,N),3); a+=np.asarray(b)/255./2**i
    return (a-a.min())/(a.max()-a.min())
y,x=np.mgrid[-1:1:N*1j,-1:1:N*1j]; d=np.hypot(x,y)
def spei(n,rgb,a): Image.fromarray(np.dstack([np.broadcast_to(c,(N,N)) if np.isscalar(c) else c for c in rgb]+[np.clip(a,0,1)*255]).astype('u1')).save(f'texturen/{n}.png')
for i in (1,2):
    n=rausch(4); f=rausch(24,3); a=np.clip((1-d*1.05)*1.3+(n-.55)*1.6,0,1)*(.35+.65*f); g=rausch(8)*26
    spei(f'fleck{i}',(34+g,30+g,26+g),a*.8*np.clip((1-d)*6,0,1))
# Laufspuren an Waenden
sp=np.asarray(Image.fromarray((r.random((1,90))*255).astype('u1')).resize((N,N),3))/255.; l=np.asarray(Image.fromarray((r.random((1,60))*255).astype('u1')).resize((N,N),3))/255.
v=(y+1)/2; a=np.clip(sp*1.5-.6,0,1)*np.clip(1-v/(.25+.75*l),0,1)*np.clip((1-abs(x))*5,0,1)*(.6+.4*rausch(30,2)); spei('laufspur',(44,34,26),a*.75)
# Papiere und Muell auf dem Boden
im=Image.new('RGBA',(1024,1024),(0,0,0,0))
for i in range(15):
    w,h=[(150,212),(90,60),(130,184),(70,180)][i%4]; b=int(r.integers(150,205)); p=Image.new('RGBA',(w,h),(b,b-4,b-14,255)); q=ImageDraw.Draw(p)
    for k in range(16,h-14,11): q.line((12,k,12+int((w-26)*r.uniform(.5,1)),k),(90,90,94,255),3)
    if i%3==0: q.rectangle((12,12,w//2,34),(60,80,120,255))
    p=p.rotate(float(r.uniform(0,360)),expand=True,resample=3); c=r.normal(0,190,2)+512; im.alpha_composite(p,(int(np.clip(c[0]-p.width/2,0,1023-p.width)),int(np.clip(c[1]-p.height/2,0,1023-p.height))))
im.save('texturen/papiere.png')
# feine Risse
im=Image.new('L',(N,N),0); q=ImageDraw.Draw(im)
def riss(p,w,b,t):
    for i in range(t):
        w+=r.normal(0,.35); e=(p[0]+np.cos(w)*9,p[1]+np.sin(w)*9); q.line((*p,*e),255,max(1,int(b*(1-i/t))+1)); p=e
        if r.random()<.07 and b>1: riss(p,w+r.choice([-.9,.9]),b-1,t//2)
for k in range(3): riss((256,256),k*2.1+r.random(),3,30)
a=np.asarray(im.filter(ImageFilter.GaussianBlur(.7)))/255.; spei('riss',(12,12,12),a*.85)
# Reif und festgetretener Schnee auf dem Boden
n=rausch(5); f=rausch(40,3); a=np.clip((1-d*1.02)*1.5+(n-.5)*1.7,0,1)*(.55+.45*f)*np.clip((1-d)*6,0,1); g=rausch(10)*18; spei('reif',(196+g,208+g,220+g),a*.92)
