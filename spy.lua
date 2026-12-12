-- Remote logger: shows FireServer/InvokeServer (C>S) and OnClientEvent (S>C) on screen.
local G=getgenv() if G.AF then G.AF.On=false end
if G.SPY then G.SPY.On=false end local S={On=true} G.SPY=S
local HUI=gethui and gethui() or game:GetService("CoreGui")
local o=HUI:FindFirstChild("AFSpy") if o then o:Destroy() end
local t0=os.clock()
local rows,order={},{}
local function ser(v,d)d=d or 0 local ty=typeof(v)
 if ty=="string" then return '"'..(#v>24 and v:sub(1,24).."…" or v)..'"'
 elseif ty=="number" then return tostring(math.floor(v*100+.5)/100)
 elseif ty=="Instance" then return v.Name
 elseif ty=="Vector3" then return string.format("V(%d,%d,%d)",v.X,v.Y,v.Z)
 elseif ty=="CFrame" then local p=v.Position return string.format("CF(%d,%d,%d)",p.X,p.Y,p.Z)
 elseif ty=="table" then if d>1 then return "{…}" end local t,n={},0 for k,x in pairs(v)do n=n+1 if n>4 then t[#t+1]="…" break end t[#t+1]=(type(k)=="number" and "" or tostring(k).."=")..ser(x,d+1)end return "{"..table.concat(t,",").."}"
 else return tostring(v) end end
local function log(dir,r,args)
 if not S.On then return end
 local a={} for i=1,math.min(#args,5) do a[i]=ser(args[i]) end
 local key=dir.." "..r:GetFullName():gsub("^ReplicatedStorage%.","RS."):sub(-48).." ("..table.concat(a,", ")..")"
 local e=rows[key] if not e then e={k=key,n=0,first=os.clock()-t0} rows[key]=e order[#order+1]=e end
 e.n=e.n+1 e.last=os.clock()-t0
 print("[SPY]",key)
end
-- client -> server
local old old=hookmetamethod(game,"__namecall",newcclosure(function(self,...)
 local m=getnamecallmethod()
 if S.On and(m=="FireServer" or m=="InvokeServer")and not checkcaller()then local args={...} pcall(log,m=="FireServer" and "C>S" or "C?S",self,args)end
 return old(self,...)
end))
-- server -> client
local function hookR(r)if r:IsA("RemoteEvent")then r.OnClientEvent:Connect(function(...)pcall(log,"S>C",r,{...})end)end end
for _,r in ipairs(game:GetService("ReplicatedStorage"):GetDescendants())do hookR(r)end
game:GetService("ReplicatedStorage").DescendantAdded:Connect(hookR)
-- UI
local SG=Instance.new("ScreenGui")SG.Name="AFSpy"SG.DisplayOrder=998 SG.ResetOnSpawn=false pcall(function()SG.Parent=HUI end)
local L=Instance.new("TextLabel")L.Size=UDim2.new(.62,0,.62,0)L.Position=UDim2.new(.01,0,.12,0)L.BackgroundColor3=Color3.new(0,0,0)L.BackgroundTransparency=.25 L.TextColor3=Color3.new(1,1,1)L.TextXAlignment=Enum.TextXAlignment.Left L.TextYAlignment=Enum.TextYAlignment.Top L.TextScaled=true L.Font=Enum.Font.Code L.Text="[SPY] waiting for remotes…"L.Parent=SG
local function btn(t,x,c,f)local b=Instance.new("TextButton")b.Size=UDim2.new(0,110,0,30)b.Position=UDim2.new(.01,x,.12,-34)b.Text=t b.BackgroundColor3=c b.TextColor3=Color3.new(1,1,1)b.TextScaled=true b.Parent=SG b.MouseButton1Click:Connect(f)end
btn("CLEAR",0,Color3.fromRGB(60,60,160),function()rows,order={},{}end)
btn("HIDE",115,Color3.fromRGB(90,90,90),function()L.Visible=not L.Visible end)
btn("CLOSE SPY",230,Color3.fromRGB(170,30,30),function()S.On=false SG:Destroy()end)
task.spawn(function()while S.On and SG.Parent do
 local list={} for _,e in ipairs(order)do list[#list+1]=e end
 table.sort(list,function(a,b)return a.last>b.last end)
 local out={"[SPY] newest first  (xN = count, @t = seconds)"}
 for i=1,math.min(#list,28)do local e=list[i] out[#out+1]=string.format("@%5.1f x%-3d %s",e.last,e.n,e.k)end
 L.Text=table.concat(out,"\n") task.wait(.5) end end)
