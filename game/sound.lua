-- 효과음: 파일 없이 파형을 만들어 쓴다
local G=require'game.state'
local DEF={drum={120,45,.5,.5,'sine'},shot={900,300,.06,.03,'triangle'},hit={180,70,.12,.1,'square'},die={520,1040,.16,.05,'sine'},build={220,160,.1,.14,'triangle'},zap={1400,120,.14,.05,'saw'},tick={700,500,.04,.07,'square'},coin={1180,1760,.16,.08,'square'},win={523,1046,.5,.16,'triangle'},bell={660,655,1.3,.16,'sine'},ult={90,400,.7,.3,'saw'}}
local GAP={shot=.09,hit=.12,die=.055}
local WAVE={sine=function(p) return math.sin(p*2*math.pi) end,square=function(p) return p%1<.5 and .7 or -.7 end,saw=function(p) return (p%1)*2-1 end,triangle=function(p) p=p%1 return p<.5 and p*4-1 or 3-p*4 end}
local X={src={},last={}}
function X.load()
  if not love.audio then return end
  for k,d in pairs(DEF) do
    local n=math.floor(22050*d[3]) local sd,ph=love.sound.newSoundData(n,22050,16,1),0
    for i=0,n-1 do local t=i/n ph=ph+d[1]*(d[2]/d[1])^t/22050 sd:setSample(i,WAVE[d[5]](ph)*math.min(.42,d[4]*1.7)*(.0016/d[4])^t*math.min(1,i/60)*math.min(1,(n-i)/60)) end
    X.src[k]=love.audio.newSource(sd)
  end
end
function X.play(k,m)
  local s=X.src[k] if not s or G.meta.mute then return end
  if G.time-(X.last[k] or -9)<(GAP[k] or 0) then return end X.last[k]=G.time
  s=s:clone() s:setPitch(k=='die' and 1.045^math.min(24,m or 0) or m or 1) s:play()
end
function X.fanfare(n) for i=1,n do G.after((i-1)*.095,function() X.play('win',({1,1.26,1.5,2,2.52,3})[i] or 3) end) end end
return X
