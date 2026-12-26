-- 저장 파일용 JSON. 배열 안의 null은 false로 읽는다(빈 칸 표시).
local J={}
local ESC={['"']='\\"',['\\']='\\\\',['\n']='\\n',['\r']='\\r',['\t']='\\t'}
local function enc(v,o)
  local t=type(v)
  if t=='table' then
    if v[1]~=nil then o[#o+1]='[' for i=1,#v do if i>1 then o[#o+1]=',' end enc(v[i],o) end o[#o+1]=']'
    else o[#o+1]='{' local first=true for k,x in pairs(v) do if not first then o[#o+1]=',' end first=false enc(tostring(k),o) o[#o+1]=':' enc(x,o) end o[#o+1]='}' end
  elseif t=='string' then o[#o+1]='"'..v:gsub('[%c"\\]',function(c) return ESC[c] or ('\\u%04x'):format(c:byte()) end)..'"'
  elseif t=='number' then o[#o+1]=(v~=v or v==math.huge or v==-math.huge) and '0' or v%1==0 and ('%d'):format(v) or ('%.10g'):format(v)
  else o[#o+1]=tostring(v) end
end
function J.encode(v) local o={} enc(v,o) return table.concat(o) end
local utf8=require'utf8'
function J.decode(s)
  local i,val=1
  local function ws() i=s:find('%S',i) or #s+1 end
  local function str()
    local o={} i=i+1
    while true do
      local a=s:find('["\\]',i) if not a then error('끝나지 않은 글자') end
      o[#o+1]=s:sub(i,a-1)
      if s:sub(a,a)=='"' then i=a+1 return table.concat(o) end
      local c=s:sub(a+1,a+1)
      if c=='u' then
        local n=tonumber(s:sub(a+2,a+5),16) i=a+6
        if n>=0xD800 and n<0xDC00 and s:sub(i,i+1)=='\\u' then n=0x10000+(n-0xD800)*1024+tonumber(s:sub(i+2,i+5),16)-0xDC00 i=i+6 end
        o[#o+1]=utf8.char(n)
      else o[#o+1]=({n='\n',r='\r',t='\t',b='\b',f='\f'})[c] or c i=a+2 end
    end
  end
  function val()
    ws() local c=s:sub(i,i)
    if c=='{' then
      local o={} i=i+1 ws() if s:sub(i,i)=='}' then i=i+1 return o end
      while true do
        ws() local k=str() ws() assert(s:sub(i,i)==':') i=i+1 o[k]=val() ws()
        local d=s:sub(i,i) i=i+1 if d=='}' then return o end assert(d==',')
      end
    elseif c=='[' then
      local o={} i=i+1 ws() if s:sub(i,i)==']' then i=i+1 return o end
      while true do
        local v=val() if v==nil then v=false end o[#o+1]=v ws()
        local d=s:sub(i,i) i=i+1 if d==']' then return o end assert(d==',')
      end
    elseif c=='"' then return str()
    elseif s:sub(i,i+3)=='true' then i=i+4 return true
    elseif s:sub(i,i+4)=='false' then i=i+5 return false
    elseif s:sub(i,i+3)=='null' then i=i+4 return nil end
    local a,b=s:find('^-?[%d.eE+-]+',i) assert(a,'읽을 수 없는 값') i=b+1 return assert(tonumber(s:sub(a,b)))
  end
  return val()
end
return J
