local G=getgenv()if G.AF then G.AF.On=false task.wait(1)end
local C={On=true,Min=300,Right=true}G.AF=C
local P=game.Players.LocalPlayer local U=P.PlayerGui local V=game:GetService("VirtualInputManager")local I=game:GetService("GuiService")
local tied,hold,cur
local SG=Instance.new("ScreenGui")SG.Name="AFStatus"SG.ResetOnSpawn=false pcall(function()SG.Parent=gethui and gethui()or game:GetService("CoreGui")end)if not SG.Parent then SG.Parent=U end
local LB=Instance.new("TextLabel")LB.Size=UDim2.new(0,360,0,30)LB.Position=UDim2.new(.5,-180,0,60)LB.BackgroundColor3=Color3.new(0,0,0)LB.BackgroundTransparency=.3 LB.TextColor3=Color3.new(0,1,0)LB.TextScaled=true LB.Text="[AF] loaded"LB.Parent=SG
local n0=0 local function L(...)n0=n0+1 local t={}for i,v in ipairs({...})do t[i]=tostring(v)end LB.TextColor3=Color3.new(0,1,0)LB.Text="[AF] #"..n0.." "..table.concat(t," ")print("[AF]",...)end
local function vis(g)local p=g while p and p~=U do if p:IsA("GuiObject")and not p.Visible or p:IsA("LayerCollector")and not p.Enabled then return end p=p.Parent end return p==U end
local function F(w,short,ex,r)for _,d in ipairs((r or U):GetDescendants())do if(d:IsA("TextLabel")or d:IsA("TextButton"))and not d:IsDescendantOf(SG)then local t=d.Text if(ex and t==w or not ex and t:find(w,1,true))and(not short or utf8.len(t)<=12)and vis(d)then return d end end end end
local function B(g)if not g then return end if g:IsA("GuiButton")then return g end local p=g.Parent for _=1,3 do if not p or p==U then break end if p:IsA("GuiButton")then return p end for _,s in ipairs(p:GetChildren())do if s:IsA("GuiButton")and vis(s)then return s end end p=p.Parent end return g end
local function M(g,dn)local s=g:FindFirstAncestorWhichIsA("ScreenGui")local c=g.AbsolutePosition+g.AbsoluteSize/2+((s and s.IgnoreGuiInset)and Vector2.zero or I:GetGuiInset())V:SendMouseButtonEvent(c.X,c.Y,0,dn,game,0)end
local function K(g)if g then M(g,true)task.wait(.05)M(g,false)return true end end
local function T(w,ex)return K(B(F(w,true,ex)))end
local function N(t)return tonumber((t or""):gsub(",",""):match("%d+%.?%d*"))end
local function near(l)if not l then return end for _,r in ipairs({l.Parent,l.Parent.Parent})do local b,bd for _,d in ipairs(r:GetDescendants())do if d~=l and d:IsA("TextLabel")and vis(d)then local n,dy=N(d.Text),math.abs(d.AbsolutePosition.Y-l.AbsolutePosition.Y)if n and dy<20 and(not bd or dy<bd)then b,bd=n,dy end end end if b then return b end end return N(l.Text)end
local function held()local c=P.Character return c and c:FindFirstChildOfClass("Tool")end
local function tn(t)return t and(t.Name.." "..t.ToolTip.." "..tostring(t:GetAttribute("DisplayName")or""))or"none"end
local function eq(n)local t=held()if t and tn(t):find(n,1,true)then return end for _,b in ipairs(P.Backpack:GetChildren())do if b:IsA("Tool")and tn(b):find(n,1,true)then P.Character.Humanoid:EquipTool(b)task.wait(.5)return end end if t and(cur==n or n=="เบ็ด"and(F("เหวี่ยง",true)or F("ตีเบ็ด",true)or F("ดึง",true)or F("กดค้าง",true)))then return end if T(n)then cur=n task.wait(.6)end end
local function green(f)local im=f:IsA("ImageLabel")if not(im or f:IsA("Frame"))then return end local c=im and f.ImageColor3 or f.BackgroundColor3 return(im and f.ImageTransparency or f.BackgroundTransparency)<.9 and c.G>.45 and c.G>c.R+.15 and c.G>c.B+.1 end
local function H(b,w)if w~=hold then M(b,w)hold=w end end
local function mini()local h=F("เขียวทับ")if not h then return end local b=B(F("กดค้าง",true))if not b then return end local r=h.Parent.Parent or h.Parent local t0,pl=os.clock(),false L("minigame")
while C.On and vis(h)and os.clock()-t0<60 do local g,f for _,d in ipairs(r:GetDescendants())do if d:IsA("GuiObject")and vis(d)then if green(d)and d.AbsoluteSize.X>10 then if not g or d.AbsoluteSize.X<g.AbsoluteSize.X then g=d end elseif d:IsA("ImageLabel")and d.Image~=""and d.AbsoluteSize.X<80 then f=f or d end end end
local w if g and f then w=((f.AbsolutePosition.X+f.AbsoluteSize.X/2)>(g.AbsolutePosition.X+g.AbsoluteSize.X/2))==C.Right else pl=not pl w=pl end H(b,w)task.wait(.03)end H(b,false)return true end
local function prompt(w)local v=workspace:FindFirstChild("Vehicles")if not v then return end for _,d in ipairs(v:GetDescendants())do if d:IsA("ProximityPrompt")and d.Enabled and d.ActionText:find(w,1,true)then return d end end end
local function special()local ti,ke,re=F("ผูก",true),F("เก็บ",true),F("ปล่อย",true)if not(ti or ke or re)then return end
local sg=(ti or ke or re):FindFirstAncestorWhichIsA("ScreenGui")local pr=near(F("ขาย",false,false,sg)or F("ราคา",false,false,sg))L("special",pr,"tied",tied)
if not pr or pr<C.Min then K(B(re))elseif not ti then K(B(ke or re))elseif not tied then K(B(ti))tied=pr
elseif pr>tied then local p=prompt("ปล่อย")if p and fireproximityprompt then fireproximityprompt(p)tied=nil task.wait(.4)K(B(F("ผูก",true)or ti))tied=pr else K(B(re))end else K(B(re))end return true end
local function bucket()eq("ถังปลา")task.wait(.3)if not T("ดูถัง")then L("no bucket btn")return end local l for _=1,20 do l=F("ขายตอนนี้")if l then break end task.wait(.1)end if not l then return end task.wait(.2)
local pr=near(l)L("bucket",pr)if pr and pr<C.Min then T("ทิ้ง",true)task.wait(.3)T("ยืนยัน")T("ตกลง")task.wait(.3)end if not(T("✕",true)or T("X",true))then for _,d in ipairs(l:FindFirstAncestorWhichIsA("ScreenGui"):GetDescendants())do if d:IsA("GuiButton")and vis(d)and d.Name:lower():find("close")then K(d)break end end end task.wait(.3)end
task.spawn(function()local bp={}for _,b in ipairs(P.Backpack:GetChildren())do bp[#bp+1]=b.Name end print("[AF] backpack:",table.concat(bp,", "))L("start",C.Min)while G.AF==C do if C.On then local ok,e=pcall(function()eq("เบ็ด")if special()then task.wait(1)return end
if mini()then task.wait(1.5)if not special()then bucket()end return end if T("เหวี่ยง")or T("ตีเบ็ด")then L("cast")task.wait(2)else L("no cast btn | tool:",tn(held()))end end)if not ok then warn("[AF]",e)LB.TextColor3=Color3.new(1,.3,.3)LB.Text="[AF] ERR "..tostring(e)task.wait(2)end end task.wait(.3)end SG:Destroy()end)
