# 마지막 봉화 배경음악: 악기 소리부터 가락까지 모두 셈으로 만든다
import numpy as np,subprocess,sys
from scipy.signal import fftconvolve,butter,sosfilt
SR=32000;rng=np.random.default_rng(7)
def bp(x,lo,hi):return sosfilt(butter(2,[lo,min(hi,SR*.47)],'band',fs=SR,output='sos'),x)
def lp(x,f):return sosfilt(butter(2,f,'low',fs=SR,output='sos'),x)
def T(d):return np.arange(int(d*SR))/SR
def mid(n):return 440*2**((n-69)/12)
# 가야금·거문고: 뜯은 뒤 줄을 흔드는 농현
def pluck(n,d,v=1,low=False,nong=.25):
    d=max(d,.35)+(1.3 if low else .9);t=T(d);f=mid(n)
    vib=nong*np.clip((t-.16)/.25,0,1)*np.exp(-t*1.1)*np.sin(2*np.pi*5.4*t)
    ph=2*np.pi*np.cumsum(f*2**((vib+.18*np.exp(-t*55))/12))/SR;x=np.zeros_like(t)
    for k in range(1,15 if low else 12):
        if f*k>SR*.45:break
        a=abs(np.sin(np.pi*k*.13))/k**(.95 if low else .8);x+=a*np.exp(-t*((1.5 if low else 2.1)+k*(.75 if low else 1.0)))*np.sin(ph*k*(1+.00012*k*k))
    x+=bp(rng.normal(size=len(t)),900,5000)*np.exp(-t*170)*.35
    return x*np.minimum(1,t/.002)*np.minimum(1,(d-t)/.08)*v*.55
# 대금: 숨소리, 밀어 올리는 소리, 깊은 떨림
def flute(n,d,v=1,prev=None):
    dd=d+.18;t=T(dd);f=mid(n);bend=-1.1*np.exp(-t*16) if prev is None else (prev-n)*np.exp(-t*24)
    vib=.42*np.clip((t-.28)/.5,0,1)*np.sin(2*np.pi*(4.6+.5*np.clip(t/2,0,1))*t)
    ph=2*np.pi*np.cumsum(f*2**((bend+vib)/12))/SR;e=np.minimum(1,t/.07)*np.minimum(1,(dd-t)/.18);e=e*(.82+.18*np.sin(2*np.pi*4.8*t)*np.clip((t-.3)/.6,0,1))
    x=np.sin(ph)+.42*np.sin(2*ph)+.2*np.sin(3*ph)+.08*np.sin(4*ph)+.05*np.sin(5*ph)
    b=bp(rng.normal(size=len(t)),f*.9,f*3.2)*(.5+1.3*np.exp(-t*14));return (x*.5+b*.22)*e*v*.42
# 해금: 두 줄을 활로 긋는 콧소리
def bow(n,d,v=1,prev=None):
    dd=d+.1;t=T(dd);f=mid(n);bend=-.7*np.exp(-t*15) if prev is None else (prev-n)*np.exp(-t*20)
    vib=.36*np.clip((t-.12)/.3,0,1)*np.sin(2*np.pi*6.1*t);ph=2*np.pi*np.cumsum(f*2**((bend+vib)/12))/SR;x=np.zeros_like(t)
    for k in range(1,18):
        if f*k>SR*.45:break
        w=1/k*(1+2.2*np.exp(-((f*k-1150)/420)**2)+1.3*np.exp(-((f*k-2700)/700)**2));x+=w*np.sin(ph*k+k*.7)
    x+=bp(rng.normal(size=len(t)),1500,6000)*.08;e=np.minimum(1,t/.045)*np.minimum(1,(dd-t)/.1);return x*e*v*.2
def pad(ns,d,v=1):
    t=T(d);x=np.zeros_like(t)
    for n in ns:
        for det in(-.06,.05):
            p=2*np.pi*mid(n+det)*t+rng.random()*6;x+=np.sin(p)+.3*np.sin(2*p)+.1*np.sin(3*p)
    e=np.minimum(1,t/(d*.28))*np.minimum(1,(d-t)/(d*.28));return x*e*v*.05
def buk(v=1,f=62,d=.9):t=T(d);return (np.sin(2*np.pi*np.cumsum(f*(1+1.5*np.exp(-t*34)))/SR)*np.exp(-t*5.2)+lp(rng.normal(size=len(t)),900)*np.exp(-t*60)*1.2)*v*.95
def rim(v=1):t=T(.12);return (bp(rng.normal(size=len(t)),1400,5200)*np.exp(-t*70)*1.5+np.sin(2*np.pi*820*t)*np.exp(-t*80)*.5)*v*.6
def kung(v=1):t=T(.45);return (np.sin(2*np.pi*np.cumsum(98*(1+.7*np.exp(-t*40)))/SR)*np.exp(-t*10)+lp(rng.normal(size=len(t)),1200)*np.exp(-t*85)*.5)*v*.8
def deok(v=1):t=T(.16);return (np.sin(2*np.pi*np.cumsum(430*(1+.25*np.exp(-t*60)))/SR)*np.exp(-t*40)*.6+bp(rng.normal(size=len(t)),1500,6500)*np.exp(-t*55))*v*.55
def gong(f,d,v,parts):
    t=T(d);x=np.zeros_like(t)
    for r,a,q in parts:x+=a*np.exp(-t*q)*np.sin(2*np.pi*f*r*(1+.006*np.exp(-t*2.5))*t+rng.random()*6)
    return x*np.minimum(1,t/.006)*np.minimum(1,(d-t)/.2)*v
def jing(v=1):return gong(116,5.5,v*.34,[(1,1,.75),(1.52,.6,1),(2.03,.7,1.3),(2.74,.4,1.8),(3.4,.35,2.4),(4.6,.2,3.5),(6.1,.12,5)])
def kkw(v=1):return gong(610,.7,v*.14,[(1,1,7),(1.48,.8,8),(2.1,.7,10),(2.9,.6,13),(4.2,.4,18)])
def chime(n,v=1):return gong(mid(n),3.2,v*.16,[(1,1,1.5),(2.76,.5,2.6),(5.4,.25,5),(8.9,.1,9)])
class Song:
    def __init__(s,bpm,beats):s.b=60/bpm;s.n=int(beats*s.b*SR);s.L=np.zeros(s.n);s.R=np.zeros(s.n);s.W=np.zeros(s.n)
    def put(s,at,x,pan=0,wet=.25):
        i=(int(at*s.b*SR)+int(rng.normal()*.003*SR))%s.n;l,r=np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4)
        while len(x): # 끝을 넘는 울림은 앞머리로 이어 붙여 끊김 없이 돌게 한다
            m=min(len(x),s.n-i);s.L[i:i+m]+=x[:m]*l;s.R[i:i+m]+=x[:m]*r;s.W[i:i+m]+=x[:m]*wet;x=x[m:];i=0
    def line(s,at,notes,scale,root,inst,v=1,pan=0,wet=.3,slur=False):
        prev=None
        for deg,d in notes:
            if deg is None:prev=None
            else:
                n=root+12*(deg//5)+scale[deg%5];a=v*(1.08 if abs(at%1)<.01 else .94)
                s.put(at,inst(n,d*s.b*(.98 if slur else 1),a,prev) if slur else inst(n,d*s.b,a),pan,wet);prev=n
            at+=d
        return at
    def out(s,name,rev=2.2,gain=.86,skip=0): # skip: 이 박부터 들려준다
        t=T(rev);irs=[rng.normal(size=len(t))*np.exp(-t*6.9/rev)*np.minimum(1,t/.012) for _ in(0,1)];ch=[]
        for d,ir in((s.L,irs[0]),(s.R,irs[1])):
            ir=lp(ir,5200);ir/=np.sqrt((ir**2).sum());w=np.fft.irfft(np.fft.rfft(s.W)*np.fft.rfft(ir,s.n),s.n);ch.append(d+w)
        x=np.roll(np.stack(ch,1),-int(skip*s.b*SR),0);x-=x.mean(0);x=np.tanh(x/np.percentile(abs(x),99.7)*.8);x*=gain/abs(x).max()
        x*=min(1,.135/np.sqrt((x**2).mean()));raw=(x*32767).astype('<i2').tobytes()
        subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','1.5',f'assets/{name}.ogg'],input=raw,check=True)
        print(name,'%.1f초'%(s.n/SR),'크기 %.3f 최고 %.2f'%(np.sqrt((x**2).mean()),abs(x).max()))
GYE=[0,3,5,7,10];PY=[0,2,5,7,9];MAJ=[0,2,4,7,9]
_=None
def title(): # 꺼지지 않는 불씨: 느린 대금 독주
    s=Song(63,72);r=62
    A=[(5,3),(7,1),(6,.5),(5,1.5),(4,3),(3,1),(4,.5),(5,1.5)];B=[(7,2),(8,1),(9,2.5),(8,.5),(7,1),(6,.5),(5,1.5),(4,1),(5,2)]
    C=[(5,1),(4,1),(3,1),(2,2.5),(3,.5),(4,1),(3,.5),(2,.5),(1,1),(0,3)]
    s.line(12,A,GYE,r,flute,.95,-.12,.55,True);s.line(24,B,GYE,r,flute,1,-.12,.55,True);s.line(36,A,GYE,r,flute,.9,-.12,.55,True);s.line(48,C,GYE,r,flute,1,-.12,.55,True)
    ch=[(0,3,5,7),(0,2,5,8),(1,3,6,8),(0,3,5,9)]
    for b in range(24):
        c=ch[(b//2)%4];
        for i,(d,o) in enumerate(zip([c[0],c[1],c[2],c[3],c[2],c[1]],[0,.5,1,1.5,2,2.5])):s.line(b*3+o,[(d,.5)],GYE,r-12,pluck,.5 if i else .72,.3,.4)
        if b%4==0:s.put(b*3,buk(.4),0,.5)
    for b in range(0,24,4):s.put(b*3,pad([r-24,r-17,r-12],13*s.b,1.5),0,.4)
    for b in(0,12,20):s.put(b*3,jing(.7),0,.6)
    for q in(62.5,65,68.2,70):s.put(q,chime(r+24+[0,3,7,10][int(q)%4],.6),.5,.7)
    s.out('bgm_title',2.8,skip=9)
def goot(s,b,v=1,light=False): # 굿거리 장단: 덩 기덕 쿵 더러러러 쿵 기덕 쿵 더러러러
    s.put(b,kung(v),-.2,.15);s.put(b,deok(v*.9),.25,.15);s.put(b+.89,deok(.35*v),.25,.15);s.put(b+1,deok(v*.8),.25,.15);s.put(b+1.33 if light else b+1.667,kung(v*.75),-.2,.15)
    for i in range(3):s.put(b+2+i/3,deok(v*(.5-.1*i)),.25,.15)
    s.put(b+2,kung(v*.85),-.2,.15);s.put(b+3,deok(v*.8),.25,.15);s.put(b+3.333,kung(v*.5),-.2,.15);s.put(b+3.667,deok(v*.45),.25,.15)
t3=1/3
def day1(): # 봄 들판: 굿거리 가야금
    s=Song(88,80);r=67
    A=[(5,1),(6,2*t3),(5,t3),(4,1),(3,2*t3),(4,t3),(5,1),(4,2*t3),(3,t3),(2,2)];A2=[(5,1),(6,2*t3),(7,t3),(8,1),(7,2*t3),(6,t3),(5,2*t3),(6,t3),(4,2*t3),(3,t3),(5,2)]
    B=[(7,1),(8,2*t3),(9,t3),(8,1),(7,1),(6,2*t3),(7,t3),(5,1),(6,2)];C=[(7,2*t3),(6,t3),(5,1),(4,2*t3),(5,t3),(3,1),(2,2*t3),(3,t3),(4,2*t3),(2,t3),(0,2)]
    for i,m in enumerate([A,A2,B,C,A,A2,B,C,B,C]):
        s.line(i*8,m,PY,r,pluck,.95,-.15,.28)
        if i>3:s.line(i*8,[(d-5 if d>5 else d,l) for d,l in m],PY,r,pluck,.35,.35,.35)
        if i in(6,7,8,9):s.line(i*8,m,PY,r,flute,.5,.3,.5,True)
    for b in range(20):
        goot(s,b*4,.62 if b>1 else .4);d=[0,3,2,3][b%4];s.line(b*4,[(d,1.667),(d+2,1),(d,1.333)],PY,r-24,lambda n,l,v:pluck(n,l,v,True),.75,0,.15)
    for b in range(0,20,4):s.put(b*4,pad([r-12,r-5,r],16.5*s.b,.9),0,.3)
    s.out('bgm_day1',1.6)
def day2(): # 장터 가는 길: 자진모리 대금
    s=Song(112,96);r=60
    A=[(5,1),(7,2*t3),(6,t3),(7,1),(8,1),(9,2*t3),(8,t3),(7,2*t3),(6,t3),(7,2)];B=[(10,1),(9,2*t3),(8,t3),(9,1),(7,1),(8,2*t3),(7,t3),(6,2*t3),(5,t3),(6,2)]
    C=[(7,2*t3),(7,t3),(6,1),(5,2*t3),(5,t3),(4,1),(5,2*t3),(6,t3),(4,2*t3),(3,t3),(5,2)];D=[(5,3),(_,1),(4,2*t3),(5,t3),(7,1),(5,2)]
    for i,m in enumerate([D,A,A,B,C,A,B,C,D,B,C,C]):
        s.line(i*8,m,PY,r,flute if i%4!=0 else pluck,.85,-.15,.4,i%4!=0)
        for q in range(8):s.line(i*8+q,[([0,3,2,4][q%4],2*t3),([5,7,6,5][q%4],t3)],PY,r-12,pluck,.42,.35,.25)
    for b in range(24):
        for q in range(4):
            s.put(b*4+q,kung(.6 if q in(0,2) else .35),-.2,.12);s.put(b*4+q+2*t3,deok(.42),.25,.12)
            if q!=1:s.put(b*4+q,deok(.4),.25,.12)
        s.line(b*4,[([0,0,3,2][b%4],2),([0,3,2,3][b%4],2)],PY,r-24,lambda n,l,v:pluck(n,l,v,True),.7,0,.12)
        if b%2==1:s.put(b*4+3,kkw(.5),.4,.3)
    s.out('bgm_day2',1.4)
def night(): # 야습: 휘모리 북과 해금
    s=Song(132,128);r=57
    O=[(0,.5),(0,.5),(3,.5),(0,.5),(4,.5),(3,.5),(2,.5),(3,.5)];O2=[(0,.5),(0,.5),(2,.5),(0,.5),(3,.5),(2,.5),(1,.5),(2,.5)]
    A=[(5,3),(4,.5),(3,.5),(4,2),(3,1),(2,1),(3,3),(2,.5),(1,.5),(2,4)];B=[(7,2),(8,1),(7,1),(5,2),(6,1),(5,1),(4,1.5),(5,.5),(4,1),(3,1),(5,4)];C=[(8,1.5),(7,.5),(8,2),(7,1),(5,1),(4,2),(5,1),(4,.5),(3,.5),(2,1),(1,1),(0,4)]
    for b in range(32):
        s.line(b*4,O if b%4<2 else O2,GYE,r-12,lambda n,l,v:pluck(n,l,v,True,.05),.8,-.1,.15)
        for q,v in((0,1),(1.5,.55),(2,.8),(3,.6),(3.5,.45)):s.put(b*4+q,buk(v*.8,58),0,.25)
        for q in(1,2.5,3.25):s.put(b*4+q,rim(.45),.35,.25)
        for q in range(8):s.put(b*4+q*.5,deok(.3 if q%2 else .18),.25,.12)
        if b%4==3:
            for q in range(6):s.put(b*4+2.5+q*.25,buk(.35+.1*q,80,.4),(-.4,.4)[q%2],.25)
        if b%8==0:s.put(b*4,jing(.8),0,.5);s.put(b*4,pad([r-24,r-17,r-12,r-9],33*s.b,1.3),0,.4)
    for at,m,i in((32,A,bow),(48,B,bow),(64,A,flute),(80,B,flute),(96,C,bow),(112,C,bow)):s.line(at,m,GYE,r+(12 if i is flute else 0),i,.95,-.2 if i is bow else .2,.4,True)
    s.out('bgm_night',1.7,skip=24)
def boss(): # 어둑시니: 엇모리 열 박(3+2+3+2)
    s=Song(300,320);r=52;SC=[0,1,5,7,10]
    A=[(5,5),(6,3),(5,2),(4,3),(3,2),(4,5)];B=[(7,3),(8,2),(7,3),(6,2),(5,5),(6,3),(5,2)];C=[(9,5),(8,3),(7,2),(8,3),(7,2),(6,3),(5,2)]
    for b in range(32):
        at=b*10;f=1 if b>3 else .75
        for q,v in((0,1),(3,.8),(5,.95),(8,.8)):s.put(at+q,buk(v*f*.95,52),0,.3);s.line(at+q,[([0,0,1,0] if b%4<3 else [3,2,1,0])[(0,3,5,8).index(q)] for _ in(0,)] and [(([0,0,1,0] if b%4<3 else [3,2,1,0])[(0,3,5,8).index(q)],2)],SC,r-12,lambda n,l,v:pluck(n,l,v,True,.05),1,0,.15)
        for q in(1,2,4,6,7,9):s.put(at+q,deok(.34),.3,.15);
        for q in(2,7):s.put(at+q,rim(.5),-.35,.25)
        if b>7:
            for q in(0,3,5,8):s.put(at+q,kkw(.55),.45,.3)
        if b%4==3:
            for q in range(10):s.put(at+q,buk(.3+.06*q,84,.35),(-.5,.5)[q%2],.25)
        if b%4==0:s.put(at,jing(1),0,.6);s.put(at,pad([r-12,r-11 if b%8 else r-5,r],41*s.b,1.6),0,.5)
    for at,m,i,o in((80,A,bow,12),(100,A,bow,12),(120,B,bow,12),(140,C,bow,12),(160,A,flute,24),(180,B,flute,24),(200,C,flute,24),(220,A,bow,12),(240,B,bow,12),(260,C,bow,12),(280,B,bow,12),(300,C,bow,12)):
        s.line(at,m,SC,r+o,i,1,-.2,.45,True)
        if at>=240:s.line(at,m,SC,r+12+o-12,flute,.5,.35,.5,True)
    s.out('bgm_boss',2,skip=60)
def tree(): # 기억의 나무: 풍경과 가야금
    s=Song(58,64);r=65
    M=[(7,1.5),(6,.5),(5,2),(4,1),(5,1),(7,2)];N=[(9,1.5),(8,.5),(7,1),(6,1),(5,1),(6,1),(4,2)];O=[(5,1),(4,1),(3,2),(4,1),(2,1),(0,2)]
    for i,m in enumerate([_,M,N,O,M,N,O,_]):
        if m:s.line(i*8,m,MAJ,r,flute if i in(4,5) else pluck,.62 if i in(4,5) else .85,-.1,.6,i in(4,5))
        for b in(0,4):
            c=[(0,2,5,7),(4,6,7,9),(3,5,7,8),(0,3,5,7)][(i*2+b//4)%4]
            for q in range(8):s.line(i*8+b+q*.5,[(c[[0,1,2,3,2,3,1,2][q]],.5)],MAJ,r-12,pluck,.34,.35,.55)
            s.put(i*8+b,pad([r-24+MAJ[c[0]%5],r-12+MAJ[c[1]%5],r-12+MAJ[c[2]%5]],4.8*s.b,1.6),0,.5)
        for q in(1.7,3.2,5.9,6.4):s.put(i*8+q+rng.random()*.4,chime(r+24+MAJ[rng.integers(5)],.7),rng.random()*1.2-.6,.8)
    s.out('bgm_tree',3)
for n in(sys.argv[1:] or['title','day1','day2','night','boss','tree']):globals()[n]()
