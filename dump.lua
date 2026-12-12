-- Shows the GUI tree of the biggest on-screen panel (e.g. the bucket screen) as an overlay.
local P=game.Players.LocalPlayer local U=P.PlayerGui
local old=(gethui and gethui() or game:GetService("CoreGui")):FindFirstChild("AFDump") if old then old:Destroy() end
local v=workspace.CurrentCamera.ViewportSize
local function vis(g)local p=g while p and p~=U do if p:IsA("GuiObject")and not p.Visible or p:IsA("LayerCollector")and not p.Enabled then return false end p=p.Parent end return true end
local best,bn
for _,sg in ipairs(U:GetChildren())do if sg:IsA("ScreenGui")and sg.Enabled then local n=0 for _,d in ipairs(sg:GetDescendants())do if(d:IsA("TextLabel")or d:IsA("TextButton"))and d.Text~=""and vis(d)then local c=d.AbsolutePosition+d.AbsoluteSize/2 if c.X>v.X*.2 and c.X<v.X*.8 and c.Y>v.Y*.15 and c.Y<v.Y*.8 then n=n+1 end end end if n>0 and(not bn or n>bn)then best,bn=sg,n end end end
local lines={}
local function hex(s)local t={}for _,c in utf8.codes(s)do t[#t+1]=string.format("%X",c)end return table.concat(t,".")end
if best then
 lines[#lines+1]="SG "..best.Name.." texts="..bn
 local function walk(o,dep)for _,c in ipairs(o:GetChildren())do if c:IsA("GuiObject")and vis(c)then local s=string.rep(" ",dep)..c.ClassName:gsub("Text",""):gsub("Image","Img").." "..c.Name if c:IsA("TextLabel")or c:IsA("TextButton")or c:IsA("TextBox")then if c.Text~=""then s=s.." ["..c.Text.."]" end if c.Text:find("[\224]")and #lines<400 and c.Text:find("\224\184\130")then s=s.." {"..hex(c.Text).."}" end end lines[#lines+1]=s walk(c,dep+1)end end end
 walk(best,0)
else lines[1]="no panel found" end
for _,l in ipairs(lines)do print("[DUMP]",l)end
local SG=Instance.new("ScreenGui")SG.Name="AFDump"SG.DisplayOrder=999 SG.IgnoreGuiInset=true pcall(function()SG.Parent=gethui and gethui()or game:GetService("CoreGui")end)if not SG.Parent then SG.Parent=U end
local per=math.ceil(#lines/4)
for col=0,3 do local t={}for i=col*per+1,math.min(#lines,(col+1)*per)do t[#t+1]=lines[i]end
 local L=Instance.new("TextLabel")L.Size=UDim2.new(.25,-4,1,-40)L.Position=UDim2.new(.25*col,2,0,36)L.BackgroundColor3=Color3.new(0,0,0)L.BackgroundTransparency=.15 L.TextColor3=Color3.new(1,1,1)L.TextXAlignment=Enum.TextXAlignment.Left L.TextYAlignment=Enum.TextYAlignment.Top L.TextScaled=true L.Font=Enum.Font.Code L.Text=table.concat(t,"\n")L.Parent=SG end
local X=Instance.new("TextButton")X.Size=UDim2.new(0,120,0,32)X.Position=UDim2.new(.5,-60,0,2)X.Text="CLOSE DUMP"X.BackgroundColor3=Color3.fromRGB(170,30,30)X.TextColor3=Color3.new(1,1,1)X.TextScaled=true X.Parent=SG X.MouseButton1Click:Connect(function()SG:Destroy()end)
