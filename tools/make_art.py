# 마지막 봉화 도트 그림 2판: 두 배로 촘촘한 지형, 시설, 병사 떼, 요괴 떼
import re,math,random
from PIL import Image
SRC='tools/art_src/';OUT=''
INK=(43,27,46)
def hx(s,a=255):
    if isinstance(s,tuple):return s if len(s)==4 else s+(a,)
    s=s.lstrip('#');s=s if len(s)>3 else ''.join(c*2 for c in s);return tuple(int(s[i:i+2],16) for i in(0,2,4))+(a,)
def mix(a,b,t):return tuple(round(a[i]+(b[i]-a[i])*t) for i in range(3))
def lit(c,t):return mix(c,(255,246,205),t) if t>0 else mix(c,(44,24,74),-t)
class Q:
    def __init__(s,w,h,seed=1):s.w,s.h=w,h;s.im=Image.new('RGBA',(w,h));s.p=s.im.load();s.r=random.Random(seed);s.post=[]
    def px(s,x,y,c):
        x,y=int(x),int(y)
        if 0<=x<s.w and 0<=y<s.h:
            c=hx(c)
            if c[3]<255 and s.p[x,y][3]:c=mix(s.p[x,y],c,c[3]/255)+(255,)
            s.p[x,y]=c
    def R(s,x,y,w,h,c):
        for j in range(int(h)):
            for i in range(int(w)):s.px(x+i,y+j,c)
    def X(s,x,y,w,h):
        for j in range(h):
            for i in range(w):
                if 0<=x+i<s.w and 0<=y+j<s.h:s.p[x+i,y+j]=(0,0,0,0)
    def E(s,x,y,a,b,c):
        for j in range(-b,b+1):
            v=round(a*math.sqrt(max(0,1-(j*j)/((b+.4)**2))));s.R(x-v,y+j,v*2+1,1,c)
    def C(s,x,y,r,c):s.E(x,y,r,r,c)
    def T(s,cx,y0,w0,y1,w1,c):
        for j in range(y1-y0+1):v=round((w0+(w1-w0)*j/max(1,y1-y0))/2);s.R(cx-v,y0+j,v*2,1,c)
    def L(s,x0,y0,x1,y1,c,t=1):
        n=int(max(abs(x1-x0),abs(y1-y0),1))
        for i in range(n+1):s.R(round(x0+(x1-x0)*i/n),round(y0+(y1-y0)*i/n),t,t,c)
    def P(s,f):s.post.append(f)
def finish(q,line=True,shade=True,ink=INK):
    """빛은 왼쪽 위에서. 덩어리 가장자리를 밝히고 어둡게 한 뒤, 이웃 색을 머금은 외곽선을 두른다"""
    w,h,p=q.w,q.h,q.p;a=[[p[x,y] for x in range(w)] for y in range(h)];g=lambda x,y:a[y][x] if 0<=x<w and 0<=y<h else(0,0,0,0)
    if shade:
        for y in range(h):
            for x in range(w):
                c=a[y][x]
                if c[3]<200:continue
                t=0
                if g(x,y-1)[3]<100:t+=.24
                if g(x-1,y)[3]<100:t+=.13
                if g(x+1,y)[3]<100:t-=.2
                if g(x,y+1)[3]<100:t-=.24
                elif g(x,y+2)[3]<100:t-=.1
                if t:p[x,y]=lit(c,max(-.34,min(.3,t)))+(255,)
    if line:
        for y in range(h):
            for x in range(w):
                if g(x,y)[3]>100:continue
                n=[g(x+i,y+j) for i,j in((0,1),(1,0),(-1,0),(0,-1)) if g(x+i,y+j)[3]>100]
                if n:p[x,y]=mix(mix(n[0],(0,0,0),.55),ink,.72)+(255,)
    for f in q.post:f()
    return q.im
S={};FIRE={}
def add(k,q,ax,ay,**o):
    im=q if isinstance(q,Image.Image) else finish(q,**o);b=im.getbbox();S[k]=(im.crop(b),ax-b[0],ay-b[1])
# ---- 예전 그림 읽기와 다듬기 ----
old=Image.open(SRC+'sprites.png').convert('RGBA');OA={m[0]:tuple(map(int,m[1].split(','))) for m in re.findall(r'\["(.+?)"\]=\{([-\d,]+)\}',open(SRC+'atlas.lua').read())}
def oldq(k):
    x,y,w,h,ax,ay=OA[k];return old.crop((x,y,x+w,y+h)),ax,ay
def epx(im): # 계단을 부드럽게 깎는 두 배 키우기
    w,h=im.size;s=im.load();o=Image.new('RGBA',(w*2,h*2));d=o.load();g=lambda x,y:s[x,y] if 0<=x<w and 0<=y<h else(0,0,0,0)
    for y in range(h):
        for x in range(w):
            c,a,b,l,r=s[x,y],g(x,y-1),g(x,y+1),g(x-1,y),g(x+1,y);d[x*2,y*2]=a if l==a!=b and l!=r else c;d[x*2+1,y*2]=a if a==r!=b and l!=r else c;d[x*2,y*2+1]=l if l==b!=a and l!=r else c;d[x*2+1,y*2+1]=r if b==r!=a and l!=r else c
    return o
def polish(im,line=INK):
    """같은 색 덩어리 안에서 빛과 그늘을 넣고, 검은 선을 옆 색에 물들인다"""
    im=im.copy();w,h=im.size;p=im.load();a=[[p[x,y] for x in range(w)] for y in range(h)];g=lambda x,y:a[y][x] if 0<=x<w and 0<=y<h else(0,0,0,0)
    dark=lambda c:c[3]>99 and sum(c[:3])<190
    for y in range(h):
        for x in range(w):
            c=a[y][x]
            if c[3]<100:continue
            if dark(c):
                n=[g(x+i,y+j) for i,j in((0,1),(1,0),(-1,0),(0,-1)) if g(x+i,y+j)[3]>99 and not dark(g(x+i,y+j))]
                if n:p[x,y]=mix(c,n[0],.2)+(c[3],)
                continue
            t=0
            if dark(g(x,y-1)) or dark(g(x,y-2)):t+=.17
            if dark(g(x-1,y)):t+=.1
            if dark(g(x+1,y)):t-=.13
            if dark(g(x,y+1)):t-=.2
            elif dark(g(x,y+2)):t-=.1
            if t:p[x,y]=lit(c,t)+(c[3],)
    return im
KEEP=['fire','blade','bolt','ring','haste','ward','crit','frost','wealth','luck','coin','wood','food','sp','wild','bag','chest']
BOSS=['boss','tiger','horse','imugi','bulg','dark'];HE=['hangyeol','yunseo','haeun','seorin']
for k in OA:
    b=re.split(r'[@/!]',k)[0]
    if b in KEEP or b in BOSS:
        im,ax,ay=oldq(k);add(k,polish(epx(im)),ax*2,ay*2)
    elif b[:-1] in HE or b in('archer','spear','monk'): # 주인공과 장수
        im,ax,ay=oldq(k);add(k,polish(im),ax,ay)
    elif b in('spirit','fly','fast'):im,ax,ay=oldq(k);add(k,polish(epx(im)),ax*2,ay*2)
    elif b.startswith('m_') or b.startswith('arrow'):im,ax,ay=oldq(k);add(k,epx(im) if b.startswith('arrow') or b=='m_up' else im,ax*(2 if b.startswith('arrow') or b=='m_up' else 1),ay*(2 if b.startswith('arrow') or b=='m_up' else 1))
f=Image.open(SRC+'faces.png').convert('RGBA');polish(epx(f)).save(OUT+'assets/faces.png')
# ---- 육각 칸 56x48 ----
hw=lambda y:14+int((y if y<24 else 47-y)*14/23.5+.01)
def hexim(fn):
    im=Image.new('RGBA',(56,48));p=im.load()
    for y in range(48):
        for x in range(28-hw(y),28+hw(y)):
            c=fn(x,y)
            if c:p[x,y]=c
    return im
WH=(255,255,255,255);add('hex',hexim(lambda x,y:WH),28,24)
add('hexedge',hexim(lambda x,y:WH if y<2 or y>45 or x<28-hw(y)+3 or x>=28+hw(y)-3 else None),28,24)
def ground(base,seed,sp,rough=.07,kind='grass'):
    r=random.Random(seed);b=hx(base);N=[[r.random() for _ in range(9)] for _ in range(8)]
    def n(x,y):
        u,v=x/8,y/8;i,j=int(u),int(v);u-=i;v-=j;return(N[j][i]*(1-u)+N[j][i+1]*u)*(1-v)+(N[j+1][i]*(1-u)+N[j+1][i+1]*u)*v
    def fn(x,y):
        t=(n(x,y)-.5)*2*rough;t=round(t/.035)*.035
        e=min(x-(28-hw(y)),28+hw(y)-1-x,y,47-y)
        if e<1:t-=.16
        elif y<3 or x<28-hw(y)+3:t+=.08
        elif y>44:t-=.1
        return lit(b,t)+(255,)
    im=hexim(fn);q=Q(56,48);q.im=im;q.p=im.load();q.r=r
    def free(x,y,m=5):return y>m and y<47-m and 28-hw(y)+m<x<28+hw(y)-m
    for _ in range(sp):
        x,y=r.randrange(4,52),r.randrange(4,44)
        if not free(x,y):continue
        if kind=='grass':q.px(x,y,lit(b,-.2));q.px(x,y-1,lit(b,.16));q.px(x+1,y,lit(b,-.12))
        elif kind=='dirt':q.R(x,y,r.choice([1,2]),1,lit(b,r.choice([-.2,.16])))
        elif kind=='rock':q.R(x,y,2,1,lit(b,.2));q.R(x,y+1,3,1,lit(b,-.22))
    return q,free,r
G={'plain':'#9ccf68','forest':'#7dba5a','mount':'#b2b48c','field':'#dfc667','sea':'#3f9fd6','ruin':'#bac293'}
for v in range(3):
    q,free,r=ground(G['plain'],10+v,34)
    for _ in range(5):
        x,y=r.randrange(8,48),r.randrange(8,40)
        if free(x,y,7):c=r.choice(['#ffffff','#ffd0e0','#fff0a0']);q.px(x,y-1,c);q.px(x-1,y,c);q.px(x+1,y,c);q.px(x,y+1,'#5f9a45');q.px(x,y,'#ffb52e')
    add(f'g_plain{v}',q.im,28,24)
    q,_,_=ground(G['forest'],20+v,44,.1);add(f'g_forest{v}',q.im,28,24)
    q,_,_=ground(G['mount'],30+v,26,.1,'rock');add(f'g_mount{v}',q.im,28,24)
    q,free,r=ground(G['field'],40+v,10,.05,'dirt')
    for y in range(7,44,5):
        for x in range(28-hw(y)+4,28+hw(y)-4):q.px(x,y+2,'#b9983f');q.px(x,y+1,lit(hx(G['field']),-.1))
    add(f'g_field{v}',q.im,28,24)
    q,_,_=ground(G['ruin'],50+v,26,.09,'dirt');add(f'g_ruin{v}',q.im,28,24)
    q,free,r=ground(G['sea'],60,0,.1)
    for i in range(11):
        x,y=(i*37+v*7)%46+4,(i*17)%38+5
        if free(x,y,4):q.R(x,y,4+i%4,1,'#8fd8f5');q.R(x+1,y+1,3+i%3,1,'#2f86c0')
        if free(x+2,y-1,5) and i%3==v:q.R(x+1,y-1,3,1,'#e8fbff')
    add(f'g_sea{v}',q.im,28,24)
q=Q(56,62)
for y in range(48):q.R(28-hw(y),y,hw(y)*2,1,'#8a5a3a')
for y in range(24,48): # 땅의 두께
    for z in range(1,13):
        for x in(28-hw(y),28+hw(y)-1):pass
for z in range(12):
    for y in range(24,48):
        c='#8fbf52' if z<2 else '#9a6540' if z<7 else '#744830'
        q.R(28-hw(y),y+z,hw(y)*2,1,c)
for _ in range(26):q.R(q.r.randrange(8,46),q.r.randrange(46,58),3,1,q.r.choice(['#b57c50','#5e3826']))
im=q.im;add('cliff',im,28,24)
# ---- 자연물 ----
def tree(k,c,seed,w=9,h=20,pine=False):
    q=Q(30,36,seed);b=hx(c);q.R(14,24,3,8,'#7d4e30');q.px(14,26,'#a06a42');q.px(14,29,'#a06a42')
    if pine:
        for i in range(4):q.T(15,5+i*5,3,13+i*5,10+i*4,lit(b,.1-.07*i))
        for _ in range(16):x,y=q.r.randrange(8,23),q.r.randrange(10,28);(q.p[x,y][3] and q.px(x,y,lit(b,q.r.choice([.24,-.2]))))
    else:
        for x,y,r,t in((15,17,8,-.12),(10,17,6,-.05),(20,18,6,-.18),(13,11,7,.04),(18,12,6,-.02),(12,9,4,.14)):q.C(x,y,r,lit(b,t))
        for _ in range(30):
            x,y=q.r.randrange(5,26),q.r.randrange(5,25)
            if q.p[x,y][3]:q.px(x,y,lit(b,.22 if x+y<28 else -.22));q.px(x+1,y,lit(b,.12 if x+y<28 else -.14))
    add(k,q,15,31,ink=(24,52,40))
tree('d_tree0','#5cae55',1);tree('d_tree1','#74bd4f',2);tree('d_tree2','#4b9a62',3);tree('d_pine0','#3f8a5a',4,pine=True);tree('d_pine1','#357a58',5,pine=True);tree('d_bloom','#f5a6c4',6)
def rock(k,seed,s):
    q=Q(44,44,seed);b=hx('#9d9aae')
    for cx,top,w in s:
        for y in range(top,38):
            v=round((y-top)*w/(38-top)/2+1);q.R(cx-v,y,v,1,lit(b,.14));q.R(cx,y,v,1,lit(b,-.2))
        for _ in range(9):y=q.r.randrange(top+5,37);x=cx+q.r.randrange(-5,6);q.L(x,y,x-2,y+3,lit(b,-.32) if x<cx else lit(b,-.38))
        for i in range(5):v=max(1,i);q.R(cx-v,top+i,v*2-(i%2),1,'#ffffff' if i<4 else '#dfe6f5')
    for x in(5,30,36):q.C(x,37,2,lit(b,-.05))
    add(k,q,21,37)
rock('d_rock0',1,[(28,14,24),(15,8,24)]);rock('d_rock1',2,[(12,16,18),(26,9,26)]);rock('d_rocks',3,[(12,26,14),(30,24,14)])
for v in range(2):
    q=Q(12,14,v)
    for x,h in((3,8),(6,10),(9,8)):q.R(x,13-h,1,h,'#a8963a');q.R(x-1,12-h-2+v,3,4,'#f5c94a');q.px(x,12-h-2+v,'#fff0a0')
    add(f'd_wheat{v}',q,6,12,line=False)
q=Q(34,42,3)
for i,(w,y) in enumerate(((24,34),(18,24),(13,15))):q.T(17,y-3,w-6,y,w,'#b9b6c6');q.R(17-w//2,y,w,2,'#8f8ba2');q.R(17-w//2+4,y+2,w-8,6,'#d2d0dc');q.R(17,y+2,w//2-4,6,'#a5a1b5')
q.R(15,6,3,9,'#b9b6c6');q.L(8,36,12,31,'#6f9a55');q.R(20,26,4,2,'#7fae5c');q.X(24,31,6,2);add('d_tomb',q,17,40)
# ---- 불과 빛 ----
FL=[.62,.95,1,.94,.8,.6,.42,.26,.14]
def flame(k,w,h):
    for f in range(4):
        q=Q(w*2+8,h+8);cx=w+4
        for c,s,o in(('#ff5a2e',1,0),('#ff8f2b',.78,1),('#ffc93d',.55,2),('#fff3b0',.3,2)):
            H=round(h*s)
            for j in range(H):
                t=j/H;v=w*s*FL[min(8,int(t*9))];dx=math.sin(f*1.571+t*4.2)*t*w*.42;q.R(round(cx-v+dx),h+3-j-o,max(1,round(v*2)),1,c)
        add(f'{k}{f}',q.im,cx,h+4)
flame('f_s',2,7);flame('f_m',4,13);flame('f_l',6,20);flame('f_x',9,30)
# ---- 시설 ----
STN,STD='#aeb2c6','#c9bda6'
def stone(q,cx,y0,w0,y1,w1,c,bh=4):
    b=hx(c)
    for y in range(y0,y1+1):
        row=(y-y0)//bh;v=round((w0+(w1-w0)*(y-y0)/max(1,y1-y0))/2);u=(y-y0)%bh
        for x in range(cx-v,cx+v):
            i=(x-cx+200+(row%2)*3);col=i//6;r=((col*73+row*151)%17)/17-.5;t=r*.2+(-.17 if x>cx+v*.35 else .05)
            if u==0:t+=.13
            if u==bh-1 or i%6==5:t-=.24
            q.px(x,y,lit(b,t))
def giwa(q,cx,y,w,h,c='#3f8794',rim='#e0523f'):
    b=hx(c)
    for j in range(h):
        t=j/(h-1);v=round(w/2*(.58+.42*t**1.5));up=0
        for x in range(cx-v,cx+v+1):
            a=abs(x-cx)/(w/2);yy=y+j-round(max(0,a-.72)*9*t);s=(x-cx)%4;q.px(x,yy,lit(b,(.2 if s==1 else -.2 if s==3 else 0)+(.1 if j<2 else 0)-(.12 if x>cx+v*.4 else 0)))
    for x in range(cx-w//2,cx+w//2+1):
        a=abs(x-cx)/(w/2);yy=y+h-round(max(0,a-.72)*9);q.px(x,yy,'#ffd257' if (x-cx)%4==1 else '#8a3a2c');q.px(x,yy+1,rim if x%3 else '#4aa88a')
    v=round(w/2*.6);q.R(cx-v,y-2,v*2+1,3,lit(b,-.3));q.R(cx-v,y-2,v*2+1,1,lit(b,.3));q.R(cx-v-1,y-4,2,4,lit(b,-.1));q.R(cx+v,y-4,2,4,lit(b,-.2))
def thatch(q,cx,y,w,h,c='#c99a4a'):
    b=hx(c)
    for j in range(h):
        v=round(w/2*math.sin(math.pi/2*min(1,.35+.65*j/(h-1))))
        for x in range(cx-v,cx+v+1):q.px(x,y+j,lit(b,((x*7+j*3)%5-2)*.07-(.1 if x>cx+v*.3 else -.05)-(.16 if j>h-3 else 0)))
    for x in range(cx-w//2+1,cx+w//2,3):q.R(x,y+h,1,1+(x%2),lit(b,-.25))
    q.L(cx-w//2+3,y+h//2,cx+w//2-3,y+h//2,lit(b,-.3))
def wallw(q,x,y,w,h,c='#f0e2c4',post='#8a4a34',n=3):
    b=hx(c);q.R(x,y,w,h,b);q.R(x+w*2//3,y,w-w*2//3,h,lit(b,-.14))
    for i in range(n+1):q.R(x+round(i*(w-2)/n),y,2,h,post)
    q.R(x,y+h-2,w,2,lit(hx(post),-.2))
def door(q,x,y,w,h,glow=False):q.R(x,y,w,h,'#4a2e30');q.R(x+1,y+1,w-2,h-1,'#ffcf6a' if glow else '#6d4538');[q.R(x+1,y+j,w-2,1,'#4a2e30') for j in range(2,h,3)];q.R(x+w//2,y+1,1,h-1,'#4a2e30')
def flag(q,x,y,c,h=16):q.R(x,y,1,h,'#6d4530');q.R(x+1,y+1,8,6,c);q.R(x+1,y+1,8,1,lit(hx(c),.3));q.px(x+8,y+4,(0,0,0,0));q.R(x+3,y+3,2,2,'#fff3c4');q.px(x,y-1,'#ffd257')
def log(q,x,y,r=3):q.C(x,y,r,'#a8683c');q.P(lambda:(q.C(x,y,r-1,'#f0c890'),q.px(x,y,'#a8683c')))
def bld(k,w,h,ax,ay,fn,fires=()):q=Q(w,h,len(S));fn(q);add(k,q,ax,ay);FIRE[k]=[(x-ax,y-ay,s) for x,y,s in fires]
def B(k,vs):
    for br,(w,h,ax,ay,fn,*fi) in vs.items():bld(k+('@'+br if br else ''),w,h,ax,ay,fn,fi[0] if fi else())
def hq0(q):stone(q,32,34,34,56,46,STN);[q.R(x,29,6,6,'#b9bdd0') for x in(15,24,34,43)];door(q,28,44,9,13);q.R(14,56,37,2,'#7d7f96');flag(q,8,24,'#e0523f',32)
def hq1(q):stone(q,34,44,50,60,58,STN);stone(q,34,30,34,45,40,STD);[q.R(x,40,5,5,'#b9bdd0') for x in(9,17,46,54)];door(q,29,48,11,13,True);giwa(q,34,20,34,9);flag(q,4,24,'#e0523f',22);flag(q,58,24,'#e0523f',22)
def hq2(q):
    stone(q,37,54,62,70,70,STD);wallw(q,14,42,47,13,post='#c0392b',n=6);giwa(q,37,32,60,10);wallw(q,22,22,31,10,post='#c0392b',n=4);giwa(q,37,12,42,9);door(q,31,57,13,14,True)
    for x in(6,64):flag(q,x,30,'#f0b52e',28)
def hqb(T):
    def f(q):
        stone(q,34,46,52,60,60,STN if not T else STD);wallw(q,12,30,45,17,'#a56b42','#5e3826',7);[q.R(x,35,3,5,'#33202a') for x in range(16,54,8)];door(q,28,48,13,13)
        if T:giwa(q,34,19,54,10,'#4a6aa8','#f0b52e');q.R(27,10,15,8,'#a56b42');giwa(q,34,3,24,7,'#4a6aa8','#f0b52e')
        for x in(3,64):q.L(x,58,x,30,'#8a5634',2);q.T(x+1,24,1,30,5,'#e8eef8')
        flag(q,10,14,'#4a7fd6',16);flag(q,50,14,'#4a7fd6',16)
    return f
B('hq',{'':(64,62,32,54,hq0,[(18,29,'f_m'),(32,31,'f_l'),(46,29,'f_m')]),'a':(68,66,34,57,hq1,[(12,40,'f_m'),(56,40,'f_m'),(34,20,'f_l')]),'aa':(74,76,37,66,hq2,[(37,10,'f_x'),(12,55,'f_m'),(62,55,'f_m')]),'b':(68,66,34,57,hqb(0),[(20,30,'f_m'),(34,30,'f_l'),(48,30,'f_m')]),'bb':(68,66,34,57,hqb(1),[(14,20,'f_m'),(54,20,'f_m'),(34,3,'f_l')])})
def bc0(q):stone(q,20,24,16,46,26,STN);q.R(11,22,18,3,'#8a8ca4');door(q,17,38,6,9);[log(q,x,44,2) for x in(33,37)]
def bc1(q):stone(q,24,38,32,50,40,STN);stone(q,24,20,18,38,26,STD);q.R(13,18,22,3,'#e0523f');q.R(13,18,22,1,'#ff8a6a');door(q,20,41,8,10,True);flag(q,3,22,'#e0523f',18)
def bc2(q):stone(q,26,44,40,58,48,STD);wallw(q,12,32,29,13,post='#c0392b',n=4);giwa(q,26,22,44,9);q.R(18,16,17,5,'#b9bdd0');door(q,21,47,10,12,True);flag(q,2,26,'#f0b52e',20);flag(q,43,26,'#f0b52e',20)
def bcb(T):
    def f(q):
        stone(q,24,36,30,50,40,'#a8655c');stone(q,24,18,18,36,28,'#c27c62');q.R(14,15,21,4,'#4a2a34')
        for m in(-1,1):q.L(24+m*8,26,24+m*17,14,'#b8342c',3);q.R(24+m*17-2,10,7,5,'#ffc83d')
        q.P(lambda:([q.R(x,28,3,4,'#ffd257') for x in(18,28)],q.R(19,34,11,2,'#ffd257')))
        if T:
            for m in(-1,1):q.T(24+m*13,38,2,48,9,'#ffc83d')
            q.R(15,9,19,7,'#c27c62');[q.T(x,4,1,9,5,'#ffc83d') for x in(17,24,31)]
    return f
B('beacon',{'':(42,50,20,42,bc0,[(20,22,'f_l')]),'a':(48,54,24,46,bc1,[(24,18,'f_l'),(16,19,'f_s'),(32,19,'f_s')]),'aa':(52,62,26,54,bc2,[(26,16,'f_x'),(6,48,'f_m'),(46,48,'f_m')]),'b':(50,54,24,46,bcb(0),[(24,15,'f_l'),(8,11,'f_m'),(42,11,'f_m')]),'bb':(50,54,24,46,bcb(1),[(24,8,'f_x'),(8,11,'f_m'),(42,11,'f_m')])})
def lum0(q):wallw(q,10,24,28,16,'#c98f58','#7d4e30',4);thatch(q,24,10,38,14);door(q,20,29,8,11);[log(q,x,y) for x,y in((40,39),(47,39),(43,33))]
def saw(q,x,y,r):
    q.C(x,y,r,'#dfe6f2');q.C(x,y,r-2,'#b9c2d6')
    for i in range(12):a=i*.5236;q.R(round(x+math.cos(a)*r),round(y+math.sin(a)*r),2,2,'#f5f9ff')
    q.P(lambda:q.R(x-1,y-1,3,3,'#8a5634'))
def lum1(q):wallw(q,6,24,36,18,'#d9a066','#7d4e30',4);giwa(q,24,13,44,10,'#a0623c','#7d4e30');door(q,11,30,9,12);saw(q,38,35,8);[log(q,x,41) for x in(6,13,20)]
def lum2(q):wallw(q,5,28,48,16,'#ecc48c','#c0392b',6);giwa(q,29,17,54,10);wallw(q,18,9,23,8,'#ecc48c','#c0392b',3);giwa(q,29,2,32,7);door(q,24,32,11,12,True);[log(q,x,y) for x,y in((8,43),(15,43),(11,37),(50,43))]
def lumb0(q):
    for r,t in((15,-.1),(12,0),(8,.1)):q.E(24,30,r+3,r-1,lit(hx('#a8705a'),t))
    q.X(0,42,48,6);q.R(20,32,10,11,'#2b1b2e');q.R(36,14,6,16,'#8a5a4a');q.R(35,13,8,3,'#6d4538');[log(q,x,41) for x in(4,45)]
def lumb1(q):wallw(q,5,26,44,18,'#7a7f98','#3f3346',4);giwa(q,27,15,52,10,'#54465e','#ff8a2b');q.R(41,4,7,14,'#54596f');q.R(40,3,9,3,'#3f4356');q.R(11,30,12,14,'#2b1b2e');q.R(28,35,14,4,'#c9d2e6');q.R(32,39,6,5,'#8c96b0');q.L(44,22,49,32,'#f0f4ff',2)
B('lumber',{'':(54,46,27,37,lum0),'a':(52,48,25,39,lum1),'aa':(58,50,29,41,lum2),'b':(52,48,24,37,lumb0,[(25,41,'f_m')]),'bb':(56,50,27,41,lumb1,[(17,42,'f_m'),(44,4,'f_s')])})
def crop(q,x,y,c,tall=7):q.R(x,y-tall,1,tall,'#8fae45');q.R(x-1,y-tall-2,3,4,c);q.px(x,y-tall-2,lit(hx(c),.45));q.px(x+1,y-tall,lit(hx(c),-.3))
def rows(q,x0,y0,w,n,c,step=5):
    q.R(x0,y0-7,w,n*7+2,'#9a6540')
    for i in range(n):
        q.R(x0,y0+i*7-1,w,1,'#74492c');q.R(x0,y0+i*7-5,w,1,'#b57c50')
        for x in range(x0+2+(i%2)*2,x0+w-1,step):crop(q,x,y0+i*7-1,c)
def fa0(q):rows(q,4,18,44,4,'#d6d04a',6)
def fa1(q):rows(q,3,18,48,4,'#ffcf3f',4);q.R(26,2,2,26,'#7d4e30');q.R(18,10,18,2,'#7d4e30');q.R(21,10,13,11,'#fff2d6');q.C(27,6,4,'#ffd9b0');q.T(27,0,3,4,15,'#e0b04a');q.P(lambda:(q.px(25,6,INK),q.px(29,6,INK)))
def fa2(q):wallw(q,18,14,24,12,n=3);thatch(q,30,2,34,12,'#e0a840');door(q,27,17,7,9,True);rows(q,3,32,54,3,'#ffd84a',4)
def fab0(q):
    q.R(4,10,44,29,'#7d5a3c')
    for i in range(4):
        q.R(4,16+i*7,44,1,'#5a3e28')
        for x in range(7,46,7):q.C(x+i%2*2,13+i*7,2,'#4fae62');q.P(lambda x=x+i%2*2,y=11+i*7,c=['#ff8ac4','#c79aff','#fff0a0'][(x+i)%3]:(q.R(x,y,2,2,c),q.px(x,y,'#ffffff')))
def fab1(q):
    q.R(3,14,48,27,'#7d5a3c');[q.R(3,22+i*9,48,1,'#5a3e28') for i in range(2)]
    for x in(9,21,33,45):q.R(x-4,10,9,4,'#3f9a52');q.C(x,9,4,'#5cc06a');q.C(x,24,4,'#ffdf9a');q.L(x-3,26,x-5,34,'#ffdf9a',2);q.L(x+3,26,x+4,34,'#ffdf9a',2);q.P(lambda x=x:(q.R(x-1,4,3,3,'#ff4d4d'),q.px(x-2,23,INK),q.px(x+2,23,INK),q.px(x,26,'#c4573f')))
    q.R(1,6,1,34,'#8a5634');q.R(52,6,1,34,'#8a5634');q.L(1,7,52,7,'#e9dcc0')
B('farm',{'':(52,42,26,31,fa0),'a':(54,46,27,33,fa1),'aa':(60,50,30,38,fa2),'b':(52,42,26,31,fab0),'bb':(54,44,27,33,fab1)})
RB=['#ff5a4d','#ffd23f','#4a90e8','#ffffff','#5fd0a0']
def canopy(q,x,y,r,c,seed=1):
    b=hx(c);rr=random.Random(seed)
    for i in range(9):a=i*.7;q.C(round(x+math.cos(a)*r*.6),round(y+math.sin(a)*r*.5),round(r*.55),lit(b,.12-i*.03))
    q.C(x-2,y-3,round(r*.6),lit(b,.12))
    for _ in range(r*6):
        u,v=x+rr.randrange(-r,r+1),y+rr.randrange(-r,r+1)
        if 0<=u<q.w and 0<=v<q.h and q.p[u,v][3]:q.R(u,v,2,1,lit(b,.25 if u+v<x+y else -.22))
def sh0(q):q.R(20,26,5,18,'#7d4e30');q.L(21,30,14,24,'#7d4e30',2);canopy(q,22,14,12,'#5cb060');q.L(8,28,36,28,'#fff6df');[q.R(9+i*6,29,2,9,RB[i]) for i in range(5)];[q.C(x,43,2,'#aeb2c6') for x in(12,32,36)]
def sh1(q):q.R(24,28,7,20,'#7d4e30');q.L(25,34,15,26,'#7d4e30',2);q.L(30,34,40,26,'#7d4e30',2);canopy(q,27,15,14,'#3fa870',3);q.L(4,30,50,30,'#fff6df');[q.R(6+i*7,31,3,11,RB[i%5]) for i in range(7)];[(q.C(x,46,4,'#9ea2b8'),q.C(x,41,3,'#b9bdd0'),q.C(x,37,2,'#d2d5e2')) for x in(7,47)]
def sh2(q):
    q.T(29,44,46,50,56,'#cfc4ac');q.R(8,42,42,3,'#fff2d6');q.R(25,26,8,18,'#7d4e30');canopy(q,29,14,15,'#35b8a0',5)
    for x in(4,53):q.R(x,10,2,36,'#8a5634');q.R(x-3,7,8,3,'#8a5634');q.R(x+2,5,3,2,'#a56b42')
    q.L(5,24,53,24,'#fff6df');[q.R(8+i*6,25,3,11,RB[i%5]) for i in range(8)];q.P(lambda:[q.R(x,y,2,2,'#ffffd9') for x,y in((18,8),(29,4),(38,12),(24,18),(41,7),(15,15))])
def totem(q,x,y,h,c,cap):
    b=hx(c);q.R(x-5,y-h,11,h,b);q.R(x+2,y-h,4,h,lit(b,-.22));q.R(x-7,y-h-3,15,4,cap);q.R(x-4,y-h-8,9,5,cap)
    q.P(lambda:(q.R(x-4,y-h+4,4,4,'#fff'),q.R(x+1,y-h+4,4,4,'#fff'),q.R(x-3,y-h+5,2,2,INK),q.R(x+2,y-h+5,2,2,INK),q.R(x-1,y-h+8,3,4,lit(b,-.35)),q.R(x-4,y-h+13,9,4,'#7a1c2a'),[q.R(x-4+i*2,y-h+13,1,2,'#fff') for i in range(5)],q.R(x-2,y-h+19,4,1,'#2b1b2e'),q.R(x-2,y-h+22,4,1,'#2b1b2e')))
def shb0(q):totem(q,14,46,32,'#c98a4f','#33222e');totem(q,36,46,29,'#d6493a','#33222e');[q.C(x,46,2,'#aeb2c6') for x in(4,25,46)]
def shb1(q):totem(q,13,50,38,'#e0523f','#ffc83d');totem(q,39,50,38,'#3f74cc','#ffc83d');q.L(2,24,50,24,'#fff6df');[q.R(4+i*6,25,2,8,RB[i%5]) for i in range(8)]
B('shrine',{'':(46,48,22,40,sh0),'a':(54,52,27,43,sh1),'aa':(60,54,29,44,sh2),'b':(50,50,25,42,shb0),'bb':(52,54,26,46,shb1)})
def wa0(q):
    for i in range(8):x=3+i*6;q.R(x,14-(i%2)*2,5,24+(i%2)*2,'#b87c4a');q.R(x,14-(i%2)*2,1,24,'#dba86e');q.R(x+4,14,1,24,'#8a5634');q.T(x+2,9-(i%2)*2,1,13-(i%2)*2,5,'#dba86e')
    for y in(20,31):q.R(2,y,49,3,'#7d4e30');q.R(2,y,49,1,'#a56b42')
def wa1(q):stone(q,28,16,52,38,54,STN,5);[(q.R(2+i*9,10,6,7,'#b9bdd0'),q.R(6+i*9,11,2,6,'#8a8ca4')) for i in range(6)]
def wa2(q):
    stone(q,28,14,54,40,56,'#64759a',5);q.R(1,14,55,2,'#ffc83d');q.R(1,37,55,2,'#ffc83d')
    for i in range(9):q.T(4+i*6,4,1,13,5,'#eef4fc')
    q.C(28,27,7,'#ffc83d');q.C(28,27,5,'#e0a02a');q.P(lambda:(q.R(25,24,2,3,INK),q.R(30,24,2,3,INK),q.R(25,29,7,2,'#7a1c2a'),q.R(26,29,1,1,'#fff'),q.R(30,29,1,1,'#fff')))
def wab(T):
    def f(q):
        c,d=('#9aa2ba','#6b7088') if T else('#c98a4f','#9a6236')
        for i in range(6):x=5+i*9;q.L(x,38,x+8,10,c,3);q.L(x+8,38,x,10,d,3);q.T(x+9,5,1,10,3,'#f0f4ff' if T else '#e8c08a');q.T(x+1,5,1,10,3,'#f0f4ff' if T else '#e8c08a')
        q.R(2,25,54,4,'#54596f' if T else '#7d4e30')
        if T:q.R(2,33,54,7,'#2b1b2e');q.P(lambda:[q.T(6+i*6,31,1,37,3,'#ff5a7a') for i in range(9)])
    return f
B('wall',{'':(54,44,27,33,wa0),'a':(56,44,28,33,wa1),'aa':(58,46,28,35,wa2),'b':(60,44,30,33,wab(0)),'bb':(60,46,30,34,wab(1))})
def wheel(q,x,y,r):
    q.C(x,y,r,'#8a5634');q.C(x,y,r-2,'#c98f58')
    for i in range(4):a=i*.785;q.L(round(x-math.cos(a)*(r-1)),round(y-math.sin(a)*(r-1)),round(x+math.cos(a)*(r-1)),round(y+math.sin(a)*(r-1)),'#7d4e30')
    q.P(lambda:q.R(x-1,y-1,3,3,'#ffc83d'))
def gunb(q,x0,y0,x1,y1,t=7):
    q.L(x0,y0,x1,y1,'#454c66',t);q.L(x0+1,y0,x1+1,y1,'#8c96b8',2);n=3
    for i in range(1,n+1):x,y=round(x0+(x1-x0)*i/n),round(y0+(y1-y0)*i/n);q.R(x-1,y-1,3,t+2,'#ffc83d')
def ca0(q):stone(q,24,28,32,42,40,STD);q.L(8,30,30,24,'#8a5634',4);gunb(q,16,24,36,12);wheel(q,18,31,6)
def ca1(q):stone(q,26,32,42,46,50,STD);gunb(q,12,24,34,8);gunb(q,20,30,44,16);wheel(q,14,34,6);wheel(q,34,36,6)
def ca2(q):
    wheel(q,14,38,7);wheel(q,38,38,7);q.L(6,32,28,14,'#c0392b',15);q.L(7,31,29,13,'#ff7a5c',3)
    for i in range(5):
        for j in range(3):x,y=30+i*3-j*4,13+i*3-j*3;q.L(x,y,x+7,y-6,'#fff0b8',1);q.R(x+7,y-7,2,2,'#ff5a4d')
def cab(T):
    def f(q):
        for x0,x1 in((12,18),(38,32)):q.L(x0,52,x1,22,'#8a5634',3)
        q.L(13,46,37,34,'#6d4530',2);q.L(37,46,13,34,'#6d4530',2)
        if not T:q.R(9,18,32,8,'#c98f58');q.R(9,18,32,1,'#f0c890');[q.R(x,20,1,6,'#8a5634') for x in range(12,41,5)];thatch(q,25,2,34,8);[q.L(x,16,x+14,9,'#454c66',2) for x in(14,24)]
        else:wallw(q,8,16,35,10,post='#c0392b',n=5);giwa(q,25,4,46,9,'#4a6aa8');q.L(18,17,47,10,'#2f3448',3);q.R(45,7,4,6,'#ffc83d')
        q.P(lambda:[(q.R(x,12,4,4,'#ffd9b0'),q.R(x-1,10,6,2,'#454c66')) for x in(15,29)])
    return f
B('cannon',{'':(48,46,24,37,ca0),'a':(54,50,26,41,ca1),'aa':(54,48,26,40,ca2),'b':(52,58,25,48,cab(0)),'bb':(54,58,25,48,cab(1))})
# ---- 병사 떼: 키 14, 세 동작(서기, 걷기, 치기) ----
SK='#ffd9b0'
def hat(q,x,y,t,c,d):
    if t=='gat':q.R(x-4,y,9,1,c);q.R(x-2,y-3,5,3,c);q.R(x-2,y-1,5,1,d)
    elif t=='helm':q.R(x-3,y-1,7,2,c);q.R(x-2,y-2,5,1,c);q.R(x,y-4,1,2,d);q.px(x-2,y-2,'#ffffff')
    elif t=='straw':q.R(x-4,y,9,1,d);q.R(x-3,y-1,7,1,c);q.R(x-1,y-2,3,1,c)
    elif t=='band':q.R(x-2,y-2,5,3,c);q.R(x-2,y,5,1,d)
    elif t=='crown':q.R(x-2,y-1,5,2,c);[q.px(x+i,y-2,c) for i in(-2,0,2)]
    elif t=='tiger':q.R(x-3,y-2,7,3,c);q.px(x-3,y-3,c);q.px(x+3,y-3,c);q.px(x-1,y-2,d);q.px(x+1,y-1,d)
def man(k,robe,dk,ht,hc,hd,wp,wc,belt=None,horse=None,shield=None):
    for f in range(3):
        q=Q(34,34);x,y=14,28;st=f==2
        if horse:
            c,d=horse;o=f%2;q.R(x-7,y-7,13,5,c);q.R(x+5,y-12,3,7,c);q.R(x+7,y-12,3,3,c);q.R(x-9,y-6,2,5,d);q.R(x+4,y-13,2,6,d);q.R(x-6+o,y-2,2,3,d);q.R(x-2-o,y-2,2,3,d);q.R(x+2+o,y-2,2,3,d);y-=6
        else:q.R(x-2,y-1-(f==1),2,2,'#5e3826');q.R(x+1,y-1,2,2-(f==1),'#5e3826')
        q.R(x-2,y-6,5,5,robe);q.R(x+1,y-6,2,5,dk);q.px(x-3,y-5,robe);q.px(x-3,y-4,robe)
        if belt:q.R(x-2,y-3,5,1,belt)
        q.R(x-2,y-10,5,4,SK);hat(q,x,y-10,ht,hc,hd);q.P(lambda x=x,y=y:(q.px(x,y-8,INK),q.px(x+2,y-8,INK)))
        if wp=='bow':
            if st:q.L(x+4,y-12,x+7,y-10,wc);q.L(x+7,y-10,x+7,y-5,wc);q.P(lambda:(q.L(x+3,y-7,x+9,y-13,'#ffffff'),))
            else:q.L(x+4,y-9,x+6,y-7,wc);q.L(x+6,y-7,x+6,y-4,wc);q.L(x+6,y-4,x+4,y-2,wc)
        elif wp=='spear':
            if st:q.L(x-3,y-4,x+13,y-6,'#9a6236');q.L(x+13,y-6,x+15,y-6,wc)
            else:q.L(x+4,y,x+5,y-14,'#9a6236');q.L(x+5,y-17,x+5,y-14,wc);q.px(x+4,y-13,'#ff5a4d')
        elif wp=='staff':
            if st:q.L(x+3,y-3,x+10,y-10,'#9a6236');q.C(x+10,y-11,1,wc)
            else:q.R(x+5,y-12,1,12,'#9a6236');q.R(x+4,y-14,3,3,wc)
        elif wp=='sword':q.L(x+4,y-4,(x+11) if st else x+6,(y-6) if st else y-12,wc)
        elif wp=='gun':q.L(x+1,y-5,x+9,y-7,'#454c66',2)
        if shield:q.R(x+3,y-7,5,7,shield);q.P(lambda:q.R(x+5,y-5,1,3,'#ffc83d'))
        add(f'{k}#{f}',q,14,28)
G9='#ffc83d'
MEN={'archer':('#f5efdc','#cfc4b4','gat','#33304a','#7a6fa8','bow','#b5703a'),'archer@a':('#3fb0a5','#2a7f86','gat','#33304a','#ff6b5c','bow','#e08a3c',G9),'archer@aa':('#8d5be0','#6236b0','gat','#3a2468',G9,'bow',G9,G9),'archer@ab':('#4a7fd6','#2f57a8','gat','#22305e',G9,'bow','#eef3ff',G9),'archer@b':('#6fbf5a','#3f8f4d','band','#3f8f4d','#ffe08a','bow','#c98a4f'),'archer@ba':('#e08a3c','#b05f24','band','#7a3f1f',G9,'gun','#c98a4f',G9),'archer@bb':('#5b4a8f','#3a2f66','band','#3a2f66','#8ee05c','bow','#8ee05c','#8ee05c'),
'spear':('#5b9be8','#3a6fc0','helm','#8a93a8','#ff6b5c','spear','#f0f4ff'),'spear@a':('#ef5b4c','#b8343a','helm','#ffb52e','#ff5a4d','spear','#fff7cf',G9),'spear@aa':('#8a93a8','#5d667f','helm','#5d667f',G9,'spear','#f0f4ff',G9,None,'#d9853f'),'spear@ab':('#ffffff','#bcd3ee','helm','#ffffff','#4a7fd6','spear','#8fe3ff','#5b9be8'),'spear@b':('#5b9be8','#3a6fc0','helm','#8a93a8','#ffd23f','spear','#f0f4ff',None,('#b5703a','#7d4525')),'spear@ba':('#2fa8b8','#1f7486','helm','#ffb52e','#4fd0ff','spear','#8fe3ff',G9,('#f0f4fc','#a5b4d0')),'spear@bb':('#ff9a3c','#d9702a','tiger','#ffae52','#5a3420','spear','#fff7cf','#5a3420'),
'monk':('#b59a7c','#8d7358','straw','#ecc25e','#b57d2c','staff','#ffd76a'),'monk@a':('#ff9a3c','#d9702a','straw','#ffd76a','#b57d2c','staff',G9,'#a33a2a'),'monk@aa':('#fff6df','#e6cf9f','straw','#ffe08a',G9,'staff','#fff3a6','#ff5a4d'),'monk@ab':('#c0392b','#8a2030','crown',G9,G9,'sword','#ffe9a0',G9),'monk@b':('#5a6684','#3a4460','straw','#8c96b8','#5d667f','staff','#ffe08a','#ff5a4d'),'monk@ba':('#3a4fa0','#26357a','straw','#ffe169','#b57d2c','staff','#ffe169','#ffe169'),'monk@bb':('#6fd0c8','#3f9fa0','straw','#bdf0e8','#5fb8b0','staff','#eefffb','#ffffff')}
for k,v in MEN.items():man('u_'+k,*v)
for k,v in {'hangyeol':('#fff2dc','#e0a070','gat','#33304a','#ff8a2b','sword','#eef6ff','#ff8a2b'),'yunseo':('#f04b45','#b02a3a','band','#ffffff','#33233f','sword','#eef6ff'),'haeun':('#a08468','#7a624c','straw','#ecc25e','#b57d2c','staff','#ffd76a','#e04a3a'),'seorin':('#3d7fb0','#28587f','helm','#ffb347','#d9822b','gun','#fff')}.items():man('u_'+k,*v)
man('u_farmer','#f0e4cc','#c9b698','straw','#e0b85a','#a87a30','none','#fff');man('u_wood','#c98a5a','#9a6240','band','#7a4a30','#f0e4cc','none','#fff')
# ---- 요괴 떼 ----
for f in range(3):
    q=Q(20,20);w='#f6faff';q.R(6,7,8,7,w);q.R(7,5,6,2,w);[q.R(6+i*3,14,2,2+((i+f)%2),w) for i in range(3)];q.R(12,8,2,6,'#c4d6ee');q.R(6,4,8,3,'#2f2944');q.R(5,5,2,7,'#2f2944');q.R(13,5,2,6,'#2f2944')
    q.P(lambda:(q.R(8,8,1,2,INK),q.R(11,8,1,2,INK),q.R(9,11,2,2,'#e0523f')));
    if f==2:q.R(3,9,3,2,w);q.R(14,9,3,2,w)
    add(f'e_spirit#{f}',q,10,17)
    q=Q(24,18);u=(-3,1,-1)[f];c='#6b66d0';q.T(5,5+u,2,10,9,'#504c9c');q.T(18,5+u,2,10,9,'#504c9c');q.C(12,9,4,c);q.R(8,3,2,3,c);q.R(14,3,2,3,c);q.P(lambda:(q.R(9,8,2,2,'#ffe169'),q.R(13,8,2,2,'#ffe169'),q.px(12,11,'#ff8a2b')));add(f'e_fly#{f}',q,12,16)
    q=Q(20,20);c='#a85fe0';q.R(6+(f==1),14,2,3,'#6b3490');q.R(11-(f==1),14,2,3,'#6b3490');q.C(10,10,4,c);q.R(6,3,2,4,c);q.R(12,3,2,4,c)
    q.P(lambda:(q.R(7,9,2,2,'#dcff6a'),q.R(11,9,2,2,'#dcff6a'),q.px(8,10,INK),q.px(12,10,INK),q.R(8,12,5,1,INK),q.px(9,12,'#fff'),q.px(11,12,'#fff')));
    if f==2:q.R(3,8,3,2,c);q.R(14,8,3,2,c)
    add(f'e_fast#{f}',q,10,17)
# ---- 잔 효과 ----
for i,r in enumerate((3,5,7,9)):
    q=Q(24,24);q.C(12,12,r,'#d8d3de');q.C(11,10,max(1,r-2),'#f2eef6');add(f'x_smoke{i}',q.im,12,12)
q=Q(12,5);q.R(0,2,9,1,'#e9d8b0');q.R(9,1,2,3,'#f5f9ff');q.px(11,2,'#fff');q.R(0,1,2,1,'#ff7a5c');q.R(0,3,2,1,'#ff7a5c');add('x_arrow',q.im,10,2)
q=Q(6,10);q.R(2,0,1,9,'#e9d8b0');q.R(1,0,3,2,'#ff7a5c');add('x_stuck',q.im,2,9)
q=Q(60,24)
for x,y,r in((14,15,7),(26,11,9),(40,13,8),(49,17,5)):q.C(x,y,r,'#ffffff')
q.X(0,19,60,5);add('x_cloud',q.im,30,12)
q=Q(5,4);q.R(1,0,3,2,'#ffb8d2');q.R(0,1,2,2,'#ff94bc');add('x_petal',q.im,2,2)
q=Q(46,30);q.T(23,20,40,27,28,'#5e3826');q.R(22,2,2,18,'#7d4e30');q.R(12,4,20,13,'#c0392b');[q.R(12,4+i*4,20,1,'#7a1c2a') for i in range(4)];q.R(4,18,5,3,'#7d4e30');add('x_ship',q,23,26)
# ---- 배치 ----
W=1024;x=y=1;rh=0;L=['-- 도트 그림 위치표: 이름 = {x, y, 너비, 높이, 기준점x, 기준점y}. tools/make_art.py가 만든다','return {'];pos=[]
for k,(im,ax,ay) in sorted(S.items(),key=lambda t:(-t[1][0].height,t[0])):
    if x+im.width+1>W:x=1;y+=rh+1;rh=0
    pos.append((k,im,x,y,ax,ay));x+=im.width+1;rh=max(rh,im.height)
at=Image.new('RGBA',(W,y+rh+1))
for k,im,x,y,ax,ay in sorted(pos,key=lambda t:t[0]):at.paste(im,(x,y));L.append(f'  ["{k}"]={{{x},{y},{im.width},{im.height},{ax},{ay}}},')
at.save(OUT+'assets/sprites.png',optimize=True);open(OUT+'game/atlas.lua','w').write('\n'.join(L+['}'])+'\n')
o=['-- 시설마다 불꽃이 붙는 자리 {x, y, 크기}','return {']
for k,v in FIRE.items():
    if v:o.append(f'  ["{k}"]={{'+','.join('{%d,%d,"%s"}'%t for t in v)+'},')
open(OUT+'game/fires.lua','w').write('\n'.join(o+['}'])+'\n');print(at.size,len(pos))
if __name__=='__main__':
    c=Image.new('RGBA',(1200,900),(120,170,100,255));X=Y=6;rh=0
    for k in [f'{b}{"@"+r if r else ""}' for b in('hq','beacon','lumber','farm','shrine','wall','cannon') for r in('','a','aa','b','bb')]+[f'g_{t}0' for t in G]+['g_sea1','d_tree0','d_tree1','d_pine0','d_bloom','d_rock0','d_rock1','d_tomb','cliff']+['u_'+m+f'#{f}' for m in MEN for f in(0,2)]+[f'e_{e}#{f}' for e in('spirit','fly','fast') for f in(0,2)]+['f_s0','f_m0','f_l1','f_x2','x_ship','hangyeol2@ab','boss']:
        im=S[k][0]
        if X+im.width>596:X=6;Y+=rh+4;rh=0
        if Y+im.height>446:break
        t=im.resize((im.width*2,im.height*2),0);c.paste(t,(X*2,Y*2),t);X+=im.width+5;rh=max(rh,im.height)
    c.convert('RGB').save('art_preview.png')
