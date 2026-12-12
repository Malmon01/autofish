-- Remote logger: shows FireServer/InvokeServer (C>S) and OnClientEvent (S>C) on screen.
local S={On=true}
pcall(function()local G=getgenv()if G.SPY then G.SPY.On=false end G.SPY=S end)
local P=game:GetService("Players").LocalPlayer
local HUI
pcall(function()HUI=gethui()end)
if not HUI then pcall(function()HUI=game:GetService("CoreGui")end)end
local SG=Instance.new("ScreenGui")SG.Name="AFSpy"SG.DisplayOrder=998 SG.ResetOnSpawn=false SG.IgnoreGuiInset=true
local ok=pcall(function()local o=HUI:FindFirstChild("AFSpy")if o then o:Destroy()end SG.Parent=HUI end)
if not ok or not SG.Parent then SG.Parent=P:WaitForChild("PlayerGui")end
local L=Instance.new("TextLabel")L.Size=UDim2.new(.6,0,.55,0)L.Position=UDim2.new(.2,0,.1,0)L.BackgroundColor3=Color3.new(0,0,0)L.BackgroundTransparency=.2 L.TextColor3=Color3.new(1,1,1)L.TextXAlignment=Enum.TextXAlignment.Left L.TextYAlignment=Enum.TextYAlignment.Top L.TextSize=13 L.TextWrapped=true L.Font=Enum.Font.Code L.Text="[SPY] starting…"L.Parent=SG
local status={}
local function st(s)status[#status+1]=s L.Text=table.concat(status,"\n")end
st("ui ok parent="..SG.Parent:GetFullName())
local t0=os.clock()
local rows,order={},{}
local function ser(v,d)d=d or 0 local ty=typeof(v)
 if ty=="string"then return'"'..(#v>24 and v:sub(1,24).."…"or v)..'"'
 elseif ty=="number"then return tostring(math.floor(v*100+.5)/100)
 elseif ty=="Instance"then return v.Name
 elseif ty=="Vector3"then return string.format("V(%d,%d,%d)",v.X,v.Y,v.Z)
 elseif ty=="CFrame"then local p=v.Position return string.format("CF(%d,%d,%d)",p.X,p.Y,p.Z)
 elseif ty=="table"then if d>1 then return"{…}"end local t,n={},0 for k,x in pairs(v)do n=n+1 if n>4 then t[#t+1]="…"break end t[#t+1]=(type(k)=="number"and""or tostring(k).."=")..ser(x,d+1)end return"{"..table.concat(t,",").."}"
 else return tostring(v)end end
local function log(dir,r,args)
 if not S.On then return end
 local a={}for i=1,math.min(#args,5)do a[i]=ser(args[i])end
 local nm=r:GetFullName():gsub("^ReplicatedStorage%.","RS.")
 if #nm>44 then nm="…"..nm:sub(-44)end
 local key=dir.." "..nm.." ("..table.concat(a,", ")..")"
 local e=rows[key]if not e then e={k=key,n=0}rows[key]=e order[#order+1]=e end
 e.n=e.n+1 e.last=os.clock()-t0
end
-- client -> server
local h1=pcall(function()
 local old old=hookmetamethod(game,"__namecall",function(self,...)
  local m=getnamecallmethod()
  if S.On and(m=="FireServer"or m=="InvokeServer")then local args={...}task.spawn(pcall,log,m=="FireServer"and"C>S"or"C?S",self,args)end
  return old(self,...)
 end)
end)
st("namecall hook "..(h1 and"ok"or"FAILED"))
local h2=pcall(function()
 for _,cls in ipairs({"RemoteEvent","UnreliableRemoteEvent"})do
  local inst=Instance.new(cls)
  local f=inst.FireServer
  local of of=hookfunction(f,function(self,...)local args={...}task.spawn(pcall,log,"C>S",self,args)return of(self,...)end)
 end
 local rf=Instance.new("RemoteFunction")
 local oi oi=hookfunction(rf.InvokeServer,function(self,...)local args={...}task.spawn(pcall,log,"C?S",self,args)return oi(self,...)end)
end)
st("func hook "..(h2 and"ok"or"FAILED"))
-- server -> client
local cnt=0
local function hookR(r)if r:IsA("RemoteEvent")or r:IsA("UnreliableRemoteEvent")then cnt=cnt+1 r.OnClientEvent:Connect(function(...)pcall(log,"S>C",r,{...})end)end end
for _,r in ipairs(game:GetService("ReplicatedStorage"):GetDescendants())do pcall(hookR,r)end
game:GetService("ReplicatedStorage").DescendantAdded:Connect(function(r)pcall(hookR,r)end)
st("S>C listeners "..cnt)
local function btn(t,x,c,f)local b=Instance.new("TextButton")b.Size=UDim2.new(0,110,0,30)b.Position=UDim2.new(.2,x,.1,-34)b.Text=t b.BackgroundColor3=c b.TextColor3=Color3.new(1,1,1)b.TextScaled=true b.Parent=SG b.MouseButton1Click:Connect(f)end
btn("CLEAR",0,Color3.fromRGB(60,60,160),function()rows,order={},{}end)
btn("HIDE",115,Color3.fromRGB(90,90,90),function()L.Visible=not L.Visible end)
btn("CLOSE SPY",230,Color3.fromRGB(170,30,30),function()S.On=false SG:Destroy()end)
task.spawn(function()while S.On and SG.Parent do
 local list={}for _,e in ipairs(order)do list[#list+1]=e end
 table.sort(list,function(a,b)return a.last>b.last end)
 local out={table.concat(status," | ")}
 for i=1,math.min(#list,26)do local e=list[i]out[#out+1]=string.format("@%5.1f x%-3d %s",e.last,e.n,e.k)end
 L.Text=table.concat(out,"\n")task.wait(.5)end end)
