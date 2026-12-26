-- 32비트 계산. LuaJIT에는 bit가 들어 있고, 없는 곳(브라우저)에서는 직접 셈한다
local ok,b=pcall(require,'bit') if ok and not FORCE_LUA_BITS then return b end
local M,floor={},math.floor
local function u32(x) return floor(x)%4294967296 end
function M.tobit(x) x=u32(x) return x>=2147483648 and x-4294967296 or x end
local function each(a,b,f) a,b=u32(a),u32(b) local r,p=0,1
  while a>0 or b>0 do local x,y=a%16,b%16 r=r+f[x*16+y]*p a,b,p=(a-x)/16,(b-y)/16,p*16 end return M.tobit(r) end
local function tab(g) local t={} for x=0,15 do for y=0,15 do local r,p,a,b=0,1,x,y for _=1,4 do r=r+g(a%2,b%2)*p a,b,p=floor(a/2),floor(b/2),p*2 end t[x*16+y]=r end end return t end
local AND,OR,XOR=tab(function(a,b) return a*b end),tab(function(a,b) return a+b>0 and 1 or 0 end),tab(function(a,b) return (a+b)%2 end)
function M.band(a,b) return each(a,b,AND) end function M.bor(a,b) return each(a,b,OR) end function M.bxor(a,b) return each(a,b,XOR) end
function M.rshift(a,n) return M.tobit(floor(u32(a)/2^n)) end
return M
