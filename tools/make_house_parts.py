#!/usr/bin/env python3
"""Potongan rumah modular. Ganti PNG dengan nama sama untuk memakai gambar sendiri."""
import random
from PIL import Image, ImageDraw
R=random.Random(4); K=(52,32,28,255); OUT='assets/env/rumah/'
def new(w,h,c=(0,0,0,0)): i=Image.new('RGBA',(w,h),c); return i,ImageDraw.Draw(i)
def sh(c,k): return tuple(max(0,min(255,int(v*k))) for v in c[:3])+(255,)
def save(i,n): i.save(OUT+n+'.png')
# tekstur 32x32 yang bisa diulang
i,d=new(32,32,(92,84,80,255))
for row in range(4):
    off=(row%2)*8
    for col in range(-1,3):
        x=col*16+off; y=row*8; c=sh((150,140,132),R.uniform(.85,1.1))
        d.rectangle([x+1,y+1,x+14,y+6],fill=c); d.line([x+1,y+1,x+14,y+1],fill=sh(c,1.2))
save(i,'batu')
i,d=new(32,32,(150,98,56,255))
for x in range(0,32,8):
    c=sh((156,102,58),R.uniform(.88,1.08)); d.rectangle([x,0,x+7,31],fill=c); d.line([x,0,x,31],fill=sh(c,.65)); d.line([x+2,0,x+2,31],fill=sh(c,1.1))
    d.point((x+4,R.randrange(32)),fill=K)
save(i,'kayu')
i,d=new(32,32,(222,202,168,255))
for _ in range(60): d.point((R.randrange(32),R.randrange(32)),fill=sh((222,202,168),R.uniform(.9,1.06)))
save(i,'plester')
for n,base in (('genteng_merah',(178,86,52)),('genteng_batu',(98,104,122))):
    i,d=new(32,32,sh(base,.6))
    for row in range(-1,5):
        for col in range(-1,5):
            x=col*8+(row%2)*4; y=row*8; c=sh(base,R.uniform(.88,1.12))
            d.rounded_rectangle([x,y,x+6,y+7],2,fill=c); d.line([x+1,y+1,x+5,y+1],fill=sh(c,1.2))
    save(i,n)
i,d=new(32,32,(196,150,66,255))
for _ in range(220):
    x,y=R.randrange(32),R.randrange(32); d.line([x,y,x+R.choice((-1,0,1)),y+5],fill=sh((208,164,74),R.uniform(.7,1.2)))
save(i,'jerami')
i,d=new(32,32,(168,122,80,255))
for y in range(0,32,8):
    d.rectangle([0,y,31,y+7],fill=sh((172,126,84),R.uniform(.92,1.06))); d.line([0,y,31,y],fill=(120,82,54,255)); x=R.randrange(32); d.line([x,y,x,y+7],fill=(120,82,54,255))
save(i,'lantai')
# pintu & jendela
i,d=new(34,46,(122,74,42,255))
for x in range(5,34,8): d.line([x,2,x,45],fill=(94,54,32,255))
for y in (9,33): d.rectangle([1,y,32,y+3],fill=(70,62,66,255))
d.ellipse([25,23,29,27],fill=(232,190,90,255)); d.rectangle([0,0,33,45],outline=K,width=2); save(i,'pintu')
i,d=new(24,24)
d.rectangle([0,0,23,23],fill=(112,72,44,255),outline=K); d.rectangle([3,3,20,20],fill=(110,170,200,255)); d.line([11,3,11,20],fill=K,width=2); d.line([3,11,20,11],fill=K,width=2); d.line([5,5,8,5],fill=(210,240,250,255)); save(i,'jendela')
# perabot
def box(d,xy,c,top=0):
    d.rectangle(xy,fill=c,outline=K)
    if top: d.rectangle([xy[0]+1,xy[1]+1,xy[2]-1,xy[1]+top],fill=sh(c,1.18))
W=(150,96,54,255)
i,d=new(44,58); box(d,[1,2,42,55],W); box(d,[4,6,39,50],(232,228,214,255)); box(d,[9,9,34,20],(250,248,240,255),3); box(d,[4,24,39,50],(74,104,168,255),6); box(d,[1,50,42,57],W,3); save(i,'kasur')
i,d=new(44,34); box(d,[2,4,41,22],(178,122,70,255),6); d.rectangle([5,23,9,33],fill=sh(W,.8),outline=K); d.rectangle([34,23,38,33],fill=sh(W,.8),outline=K); d.ellipse([10,9,20,15],fill=(224,230,236,255),outline=K); box(d,[27,7,32,14],(200,90,70,255)); save(i,'meja')
i,d=new(20,30); box(d,[3,1,16,15],W,3); box(d,[2,16,17,22],(188,132,78,255),2); d.line([4,23,4,29],fill=K,width=2); d.line([15,23,15,29],fill=K,width=2); save(i,'kursi')
i,d=new(34,54); box(d,[1,1,32,49],W,5); d.line([16,7,16,49],fill=K); d.rectangle([12,26,14,31],fill=(232,190,90,255)); d.rectangle([19,26,21,31],fill=(232,190,90,255)); box(d,[3,49,7,53],W); box(d,[26,49,30,53],W); save(i,'lemari')
i,d=new(36,50); box(d,[12,0,23,16],(120,112,108,255)); box(d,[1,14,34,49],(146,136,130,255),5); d.rectangle([8,28,27,44],fill=(40,26,22,255),outline=K); d.polygon([(11,43),(15,32),(19,39),(23,31),(25,43)],fill=(240,140,50,255)); d.polygon([(15,43),(18,37),(21,43)],fill=(255,220,110,255)); save(i,'tungku')
i,d=new(24,34); box(d,[4,1,19,15],(226,232,236,255),3); d.ellipse([2,13,21,26],fill=(244,246,248,255),outline=K); d.ellipse([6,16,17,22],fill=(120,180,210,255),outline=K); box(d,[7,25,16,32],(214,220,226,255)); save(i,'toilet')
i,d=new(10,56); box(d,[0,0,9,55],(176,128,84,255),6); d.line([4,8,4,54],fill=sh(W,.8)); save(i,'sekat')
i,d=new(44,56); box(d,[1,1,42,53],W,4)
for y in (8,23,38):
    d.rectangle([4,y,39,y+12],fill=(70,44,30,255)); x=5
    while x<36:
        w=R.choice((3,4,5)); d.rectangle([x,y+R.randrange(3),x+w,y+12],fill=R.choice(((186,70,62,255),(70,124,96,255),(88,100,160,255),(208,168,80,255))),outline=K); x+=w+1
save(i,'rak_buku')
i,d=new(72,44,(140,48,52,255)); d.rectangle([0,0,71,43],outline=(232,190,90,255),width=3); d.rectangle([7,7,64,36],outline=(232,190,90,255)); d.polygon([(36,11),(52,22),(36,33),(20,22)],fill=(178,72,60,255),outline=(232,190,90,255)); save(i,'karpet')
i,d=new(40,60); box(d,[6,1,33,40],(212,160,62,255),4); box(d,[10,8,29,36],(150,44,50,255)); box(d,[2,30,9,52],(212,160,62,255),3); box(d,[30,30,37,52],(212,160,62,255),3); box(d,[9,40,30,52],(178,56,58,255),4); box(d,[4,52,35,59],(150,140,132,255),2); save(i,'tahta')
