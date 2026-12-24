#!/usr/bin/env python3
"""KHAN Buyer/Seller/Rider install icons: distinct, full-bleed, PNG 192/512/maskable."""
import os
from PIL import Image, ImageDraw, ImageFont
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SS=4
def font(sz):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf","/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"):
        if os.path.exists(p): return ImageFont.truetype(p,sz)
    return ImageFont.load_default()
GREEN=(8,110,55); GREEN2=(11,150,75); GOLD=(247,183,49); WHITE=(255,255,255); DARK=(20,45,35)
TEAL=(7,149,132); ORANGE=(245,124,32); NAVY=(18,52,96); RED=(220,60,50)

def canvas(size,top,bottom,maskable):
    s=size*SS; img=Image.new("RGB",(s,s),top); d=ImageDraw.Draw(img,'RGBA')
    for y in range(s):
        t=y/s; d.line([(0,y),(s,y)],fill=tuple(int(top[i]+(bottom[i]-top[i])*t) for i in range(3)))
    # soft circles
    d.ellipse([s*.62,-s*.28,s*1.25,s*.35],fill=(255,255,255,28))
    d.ellipse([-s*.3,s*.68,s*.32,s*1.3],fill=(255,255,255,22))
    sc=(0.78 if maskable else 0.96)*s/512; off=(s-512*sc)/2
    P=lambda x,y:(off+x*sc,off+y*sc)
    return img,d,P,sc

def text(d,P,sc,x,y,t,sz,fill=WHITE,spacing=0):
    d.text(P(x,y),t,font=font(int(sz*sc)),fill=fill,anchor="mm")

def buyer(size,maskable=False):
    img,d,P,sc=canvas(size,GREEN,GREEN2,maskable)
    # bag handle
    d.arc([P(176,78)[0],P(176,78)[1],P(336,238)[0],P(336,238)[1]],180,360,fill=GOLD,width=int(26*sc))
    # bag body trapezoid rounded
    pts=[P(118,168),P(394,168),P(372,438),P(140,438)]
    d.polygon(pts,fill=WHITE)
    d.rounded_rectangle([P(118,158)[0],P(118,158)[1],P(394,205)[0],P(394,205)[1]],radius=18*sc,fill=(232,246,236))
    for cx in (196,316):
        x,y=P(cx,192); r=15*sc; d.ellipse([x-r,y-r,x+r,y+r],fill=GOLD,outline=GREEN,width=int(5*sc))
    text(d,P,sc,256,292,"KHAN",82,GREEN)
    # pakol cap on A approx: gold arc above text center-right
    d.arc([P(272,232)[0],P(272,232)[1],P(330,272)[0],P(330,272)[1]],180,360,fill=GOLD,width=int(13*sc))
    d.line([P(168,352),P(344,352)],fill=GOLD,width=int(9*sc))
    text(d,P,sc,256,392,"SHOPPING",34,(90,120,100))
    return img.resize((size,size),Image.LANCZOS)

def seller(size,maskable=False):
    img,d,P,sc=canvas(size,TEAL,(0,140,120),maskable)
    # shop body
    d.rounded_rectangle([P(104,218)[0],P(104,218)[1],P(408,452)[0],P(408,452)[1]],radius=16*sc,fill=WHITE)
    # awning stripes
    for i in range(6):
        x0=88+i*56; col=(11,179,155) if i%2==0 else (217,255,244)
        d.polygon([P(x0,128),P(x0+56,128),P(x0+48,226),P(x0+8,226)],fill=col)
        x,y=P(x0+28,226); r=28*sc; d.pieslice([x-r,y-r,x+r,y+r],0,180,fill=col)
    d.rounded_rectangle([P(88,108)[0],P(88,108)[1],P(424,140)[0],P(424,140)[1]],radius=14*sc,fill=DARK)
    text(d,P,sc,256,318,"KHAN",72,TEAL)
    # door/window
    d.rounded_rectangle([P(206,368)[0],P(206,368)[1],P(306,452)[0],P(306,452)[1]],radius=12*sc,fill=(210,238,232),outline=TEAL,width=int(6*sc))
    text(d,P,sc,256,482,"SELLER",40,WHITE)
    return img.resize((size,size),Image.LANCZOS)

def rider(size,maskable=False):
    img,d,P,sc=canvas(size,NAVY,(25,95,160),maskable)
    # delivery box
    d.rounded_rectangle([P(92,118)[0],P(92,118)[1],P(252,262)[0],P(252,262)[1]],radius=20*sc,fill=GOLD)
    text(d,P,sc,172,178,"KHAN",44,DARK); text(d,P,sc,172,222,"RIDER",30,DARK)
    # wheels
    for cx in (148,374):
        x,y=P(cx,392); r=58*sc
        d.ellipse([x-r,y-r,x+r,y+r],fill=DARK,outline=WHITE,width=int(12*sc))
        r2=20*sc; d.ellipse([x-r2,y-r2,x+r2,y+r2],fill=GOLD)
    # bike body
    d.line([P(148,392),P(238,292),P(330,292),P(374,392)],fill=WHITE,width=int(24*sc),joint="curve")
    d.line([P(238,292),P(282,392)],fill=RED,width=int(22*sc))
    d.polygon([P(215,282),P(345,282),P(315,330),P(240,330)],fill=RED)
    d.line([P(330,292),P(368,238)],fill=WHITE,width=int(18*sc))
    d.line([P(338,232),P(392,232)],fill=GOLD,width=int(16*sc))
    # helmet
    d.pieslice([P(292,128)[0],P(292,128)[1],P(428,264)[0],P(428,264)[1]],180,360,fill=RED)
    d.rounded_rectangle([P(292,188)[0],P(292,188)[1],P(428,214)[0],P(428,214)[1]],radius=10*sc,fill=WHITE)
    d.rounded_rectangle([P(356,160)[0],P(356,160)[1],P(428,196)[0],P(428,196)[1]],radius=12*sc,fill=(170,220,245))
    text(d,P,sc,256,482,"KHAN RIDER",38,WHITE)
    return img.resize((size,size),Image.LANCZOS)

SETS={"buyer":(buyer,"icon"),"seller":(seller,"seller-icon"),"rider":(rider,"rider-icon")}
if __name__=="__main__":
    out=os.path.join(ROOT,"app-icons"); os.makedirs(out,exist_ok=True)
    for name,(fn,prefix) in SETS.items():
        fn(192).save(f"{out}/{prefix}-192.png"); fn(512).save(f"{out}/{prefix}-512.png"); fn(512,True).save(f"{out}/{prefix}-maskable-512.png")
    sheet=Image.new("RGB",(1536,512),(240,240,240))
    for i,(fn,_) in enumerate(SETS.values()): sheet.paste(fn(512),(i*512,0))
    sheet.save(f"{out}/preview.png"); print("icons written",out)
