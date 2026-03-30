--// SERVICES
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

--// PROTECCIÓN
if getgenv().ParraLoaded then return end
getgenv().ParraLoaded = true

--// CONFIG
local KEY = "#parrahud"
local aimbotEnabled = false
local ESP_ENABLED = false
local ignoredPlayers = {}
local deletedParts = {}
local ESPs = {}
local espDistance = 150

--// KEY UI
local KeyUI = Instance.new("ScreenGui", game.CoreGui)

local Frame = Instance.new("Frame", KeyUI)
Frame.Size = UDim2.new(0,200,0,120)
Frame.Position = UDim2.new(0.5,-100,0.5,-60)
Frame.BackgroundColor3 = Color3.fromRGB(10,10,30)
Frame.BorderColor3 = Color3.fromRGB(255,120,0)

local Box = Instance.new("TextBox", Frame)
Box.Size = UDim2.new(1,-20,0,30)
Box.Position = UDim2.new(0,10,0,40)
Box.PlaceholderText = "KEY..."
Box.TextColor3 = Color3.new(1,1,1)
Box.BackgroundColor3 = Color3.fromRGB(20,20,40)

local Btn = Instance.new("TextButton", Frame)
Btn.Size = UDim2.new(1,-20,0,30)
Btn.Position = UDim2.new(0,10,0,80)
Btn.Text = "Entrar"

--// HUD
local HUD = Instance.new("ScreenGui", game.CoreGui)
HUD.Enabled = false

local Toggle = Instance.new("TextButton", HUD)
Toggle.Size = UDim2.new(0,100,0,35)
Toggle.Position = UDim2.new(0,10,0.5,0)
Toggle.Text = "porni-v1👑"
Toggle.BackgroundColor3 = Color3.fromRGB(10,10,30)
Toggle.BorderColor3 = Color3.fromRGB(255,120,0)
Toggle.Active = true
Toggle.Draggable = true

local Main = Instance.new("Frame", HUD)
Main.Size = UDim2.new(0,260,0,260)
Main.Position = UDim2.new(0,20,0.4,0)
Main.BackgroundColor3 = Color3.fromRGB(10,20,50)
Main.BorderColor3 = Color3.fromRGB(255,120,0)
Main.Visible = false
Main.Active = true
Main.Draggable = true

Toggle.MouseButton1Click:Connect(function()
	Main.Visible = not Main.Visible
end)

-- TABS
local Tabs = {"Combate","Visual","Parra"}
local Frames = {}

for i,name in ipairs(Tabs) do
	local b = Instance.new("TextButton", Main)
	b.Size = UDim2.new(0,80,0,25)
	b.Position = UDim2.new(0,(i-1)*85,0,0)
	b.Text = name
	b.BackgroundColor3 = Color3.fromRGB(20,30,60)
	b.BorderColor3 = Color3.fromRGB(255,120,0)
	b.TextColor3 = Color3.fromRGB(255,140,0)

	local f = Instance.new("Frame", Main)
	f.Size = UDim2.new(1,0,1,-30)
	f.Position = UDim2.new(0,0,0,30)
	f.BackgroundTransparency = 1
	f.Visible = (i==1)

	Frames[name]=f

	b.MouseButton1Click:Connect(function()
		for _,v in pairs(Frames) do v.Visible=false end
		f.Visible=true
	end)
end

local function createBtn(parent,text,y)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.new(0.9,0,0,30)
	b.Position = UDim2.new(0.05,0,0,y)
	b.Text = text
	b.BackgroundColor3 = Color3.fromRGB(20,30,60)
	b.BorderColor3 = Color3.fromRGB(255,120,0)
	b.TextColor3 = Color3.fromRGB(255,140,0)
	return b
end

--------------------------------------------------
-- COMBATE
--------------------------------------------------
local AimBtn = createBtn(Frames["Combate"],"Aimbot OFF",10)
local ListBtn = createBtn(Frames["Combate"],"Lista",50)

local FriendFrame = Instance.new("ScrollingFrame", Frames["Combate"])
FriendFrame.Size = UDim2.new(0.9,0,0,110)
FriendFrame.Position = UDim2.new(0.05,0,0,90)
FriendFrame.BackgroundColor3 = Color3.fromRGB(20,30,60)
FriendFrame.BorderColor3 = Color3.fromRGB(255,120,0)
FriendFrame.Visible = false
FriendFrame.ScrollBarThickness = 6

local layout = Instance.new("UIListLayout", FriendFrame)

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	FriendFrame.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+10)
end)

local function refresh()
	for _,v in pairs(FriendFrame:GetChildren()) do
		if v:IsA("TextButton") then v:Destroy() end
	end

	for _,plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1,0,0,25)
			b.Text = plr.Name
			b.BackgroundTransparency = 1
			b.TextColor3 = ignoredPlayers[plr] and Color3.fromRGB(0,255,0) or Color3.new(1,1,1)
			b.Parent = FriendFrame

			b.MouseButton1Click:Connect(function()
				ignoredPlayers[plr] = not ignoredPlayers[plr]
				b.TextColor3 = ignoredPlayers[plr] and Color3.fromRGB(0,255,0) or Color3.new(1,1,1)
			end)
		end
	end
end

refresh()
Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(refresh)

ListBtn.MouseButton1Click:Connect(function()
	FriendFrame.Visible = not FriendFrame.Visible
end)

--------------------------------------------------
-- VISUAL
--------------------------------------------------
local ESPBtn = createBtn(Frames["Visual"],"ESP OFF",10)

local DistBox = Instance.new("TextBox", Frames["Visual"])
DistBox.Size = UDim2.new(0.9,0,0,30)
DistBox.Position = UDim2.new(0.05,0,0,50)
DistBox.Text = tostring(espDistance)
DistBox.PlaceholderText = "Distancia"
DistBox.BackgroundColor3 = Color3.fromRGB(20,30,60)
DistBox.BorderColor3 = Color3.fromRGB(255,120,0)
DistBox.TextColor3 = Color3.new(1,1,1)

DistBox.FocusLost:Connect(function()
	local n = tonumber(DistBox.Text)
	if n then espDistance=n end
end)

--------------------------------------------------
-- PARRA
--------------------------------------------------
local DelBtn = createBtn(Frames["Parra"],"Parra-Del",10)
local RestoreBtn = createBtn(Frames["Parra"],"Restaurar",50)

DelBtn.MouseButton1Click:Connect(function()
	local tool = Instance.new("Tool")
	tool.RequiresHandle = false
	tool.Name = "parra-del"

	tool.Activated:Connect(function()
		local t = LocalPlayer:GetMouse().Target
		if t and not t:IsDescendantOf(LocalPlayer.Character) then
			if not deletedParts[t] then
				deletedParts[t]={t.Transparency,t.CanCollide}
			end
			t.Transparency=1
			t.CanCollide=false
		end
	end)

	tool.Parent = LocalPlayer.Backpack
end)

RestoreBtn.MouseButton1Click:Connect(function()
	for p,v in pairs(deletedParts) do
		if p and p.Parent then
			p.Transparency=v[1]
			p.CanCollide=v[2]
		end
	end
	deletedParts={}
end)

--------------------------------------------------
-- ESP INVENTARIO REAL 🔥
--------------------------------------------------
local function getColor(hp)
	if hp <= 0 then return Color3.fromRGB(0,0,0)
	elseif hp < 30 then return Color3.fromRGB(255,0,0)
	elseif hp < 60 then return Color3.fromRGB(255,255,0)
	else return Color3.fromRGB(0,255,0)
	end
end

local function getInventory(plr)
	local items = {}

	local backpack = plr:FindFirstChild("Backpack")
	if backpack then
		for _,tool in pairs(backpack:GetChildren()) do
			if tool:IsA("Tool") then
				table.insert(items, tool.Name)
			end
		end
	end

	if plr.Character then
		for _,tool in pairs(plr.Character:GetChildren()) do
			if tool:IsA("Tool") then
				table.insert(items, tool.Name)
			end
		end
	end

	return items
end

RunService.RenderStepped:Connect(function()
	if not ESP_ENABLED then
		for _,v in pairs(ESPs) do
			if v and v.Parent then v.Parent:Destroy() end
		end
		ESPs = {}
		return
	end

	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end

	for _,v in pairs(Players:GetPlayers()) do
		if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then

			local root = v.Character:FindFirstChild("HumanoidRootPart")
			if not root then continue end

			local dist = (root.Position - myRoot.Position).Magnitude

			if dist <= espDistance then

				if not ESPs[v] then
					local bill = Instance.new("BillboardGui", v.Character)
					bill.Size = UDim2.new(0,140,0,120)
					bill.Adornee = v.Character.Head
					bill.AlwaysOnTop = true

					local txt = Instance.new("TextLabel", bill)
					txt.Size = UDim2.new(1,0,1,0)
					txt.BackgroundTransparency = 1
					txt.TextSize = 12
					txt.TextWrapped = true
					txt.TextYAlignment = Enum.TextYAlignment.Top
					txt.Font = Enum.Font.SourceSansBold
					txt.TextColor3 = Color3.new(1,1,1)

					ESPs[v] = txt
				end

				local hum = v.Character:FindFirstChild("Humanoid")
				if hum then
					local inv = getInventory(v)

					local invText = ""
					for i,item in ipairs(inv) do
						invText = invText .. "\n- "..item
					end

					ESPs[v].Text =
						v.Name ..
						"\nHP: "..math.floor(hum.Health) ..
						invText
				end

			else
				if ESPs[v] then
					if ESPs[v].Parent then ESPs[v].Parent:Destroy() end
					ESPs[v] = nil
				end
			end
		end
	end
end)

--------------------------------------------------
-- AIMBOT
--------------------------------------------------
RunService.RenderStepped:Connect(function()
	if not aimbotEnabled then return end

	local cam = workspace.CurrentCamera
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end

	local closest,dist=nil,math.huge

	for _,v in pairs(Players:GetPlayers()) do
		if v~=LocalPlayer and not ignoredPlayers[v]
		and v.Character and v.Character:FindFirstChild("Head") then

			local d=(v.Character.Head.Position-myRoot.Position).Magnitude
			if d<dist then
				dist=d
				closest=v
			end
		end
	end

	if closest then
		cam.CFrame = CFrame.new(cam.CFrame.Position, closest.Character.Head.Position)
	end
end)

--------------------------------------------------
-- BOTONES
--------------------------------------------------
AimBtn.MouseButton1Click:Connect(function()
	aimbotEnabled=not aimbotEnabled
	AimBtn.Text=aimbotEnabled and "Aimbot ON" or "Aimbot OFF"
end)

ESPBtn.MouseButton1Click:Connect(function()
	ESP_ENABLED=not ESP_ENABLED
	ESPBtn.Text=ESP_ENABLED and "ESP ON" or "ESP OFF"
end)

--------------------------------------------------
-- KEY
--------------------------------------------------
Btn.MouseButton1Click:Connect(function()
	if Box.Text == KEY then
		KeyUI:Destroy()
		HUD.Enabled = true
	else
		Box.Text = "Incorrecta"
	end
end)
