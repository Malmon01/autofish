-- Finds client scripts that mention a word, decompiles them, shows lines around each hit.
local WORDS=getgenv().FIND_WORDS or {"ReleaseHeldFish"}
local CTX=getgenv().FIND_CTX or 6
local ONLY=getgenv().FIND_ONLY
local P=game:GetService("Players").LocalPlayer
local HUI pcall(function()HUI=gethui()end) if not HUI then HUI=game:GetService("CoreGui")end
local o=HUI:FindFirstChild("AFFind") if o then o:Destroy() end
local SG=Instance.new("ScreenGui")SG.Name="AFFind"SG.DisplayOrder=999 SG.ResetOnSpawn=false SG.IgnoreGuiInset=true SG.Parent=HUI
local F=Instance.new("ScrollingFrame")F.Size=UDim2.new(.72,0,.78,0)F.Position=UDim2.new(.14,0,.1,0)F.BackgroundColor3=Color3.new(0,0,0)F.BackgroundTransparency=.1 F.ScrollBarThickness=14 F.CanvasSize=UDim2.new(0,0,0,0)F.AutomaticCanvasSize=Enum.AutomaticSize.Y F.Parent=SG
local L=Instance.new("TextLabel")L.Size=UDim2.new(1,-16,0,0)L.AutomaticSize=Enum.AutomaticSize.Y L.BackgroundTransparency=1 L.TextColor3=Color3.new(1,1,1)L.TextXAlignment=Enum.TextXAlignment.Left L.TextYAlignment=Enum.TextYAlignment.Top L.TextSize=13 L.TextWrapped=true L.Font=Enum.Font.Code L.Text="[FIND] scanning…"L.Parent=F
local function btn(t,x,c,f)local b=Instance.new("TextButton")b.Size=UDim2.new(0,120,0,30)b.Position=UDim2.new(.14,x,.1,-34)b.Text=t b.BackgroundColor3=c b.TextColor3=Color3.new(1,1,1)b.TextScaled=true b.Parent=SG b.MouseButton1Click:Connect(f)end
btn("CLOSE FIND",0,Color3.fromRGB(170,30,30),function()SG:Destroy()end)
btn("UP",125,Color3.fromRGB(60,60,160),function()F.CanvasPosition=F.CanvasPosition-Vector2.new(0,F.AbsoluteSize.Y*.8)end)
btn("DOWN",250,Color3.fromRGB(60,60,160),function()F.CanvasPosition=F.CanvasPosition+Vector2.new(0,F.AbsoluteSize.Y*.8)end)
local out={}
local function add(s)out[#out+1]=s L.Text=table.concat(out,"\n")end
local roots={P:FindFirstChild("PlayerScripts"),P:FindFirstChild("PlayerGui"),game:GetService("ReplicatedStorage"),game:GetService("ReplicatedFirst"),P.Character}
local seen,list={},{}
for _,r in ipairs(roots)do if r then for _,d in ipairs(r:GetDescendants())do if(d:IsA("LocalScript")or d:IsA("ModuleScript"))and not seen[d]then seen[d]=true list[#list+1]=d end end end end
pcall(function()for _,d in ipairs(getscripts())do if not seen[d]and(d:IsA("LocalScript")or d:IsA("ModuleScript"))then seen[d]=true list[#list+1]=d end end end)
add(("[FIND] %d scripts, words: %s"):format(#list,table.concat(WORDS,",")))
local hits=0
for i,s in ipairs(list)do
 local bc local okb=pcall(function()bc=getscriptbytecode(s)end)
 local maybe=false
 if ONLY and s.Name~=ONLY then okb=true bc="" end
 if okb and bc then for _,w in ipairs(WORDS)do if bc:find(w,1,true)then maybe=true end end else maybe=true end
 if maybe then
  local src local ok=pcall(function()src=decompile(s)end)
  local GREP=getgenv().FIND_GREP
  if ok and type(src)=="string"and ONLY and GREP then
   if s.Name==ONLY then local lines={} for ln in (src.."\n"):gmatch("(.-)\n")do lines[#lines+1]=ln end local shown={}
    add("\n==== "..s:GetFullName().." grep "..table.concat(GREP,",").." ====")
    for n,ln in ipairs(lines)do for _,w in ipairs(GREP)do if ln:find(w,1,true)then hits=hits+1 add("  ---")
     for k=math.max(1,n-CTX),math.min(#lines,n+CTX)do if not shown[k]then shown[k]=true add(("%5d %s %s"):format(k,k==n and">"or" ",lines[k]:sub(1,150)))end end break end end end end
  elseif ok and type(src)=="string"and ONLY then
   if s.Name==ONLY then hits=hits+1 add("\n==== "..s:GetFullName().." (full) ====")local n=0 for ln in (src.."\n"):gmatch("(.-)\n")do n=n+1 if n>=(getgenv().FIND_FROM or 1)and n<(getgenv().FIND_FROM or 1)+(getgenv().FIND_N or 40)then add(("%5d %s"):format(n,ln:sub(1,170)))end end add("total lines "..n)end
  elseif ok and type(src)=="string"then
   local lines={} for ln in (src.."\n"):gmatch("(.-)\n")do lines[#lines+1]=ln end
   local shown={}
   for n,ln in ipairs(lines)do for _,w in ipairs(WORDS)do if ln:find(w,1,true)then
    hits=hits+1
    add(("\n==== %s  line %d ===="):format(s:GetFullName(),n))
    for k=math.max(1,n-CTX),math.min(#lines,n+CTX)do if not shown[k]then shown[k]=true add(("%5d %s %s"):format(k,k==n and">"or" ",lines[k]:sub(1,160)))end end
    break end end end
  end
 end
 if i%25==0 then task.wait() end
end
add(("\n[FIND] done, %d hits"):format(hits))
pcall(function()setclipboard(table.concat(out,"\n"))end)
