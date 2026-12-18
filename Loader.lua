-- ============================================================
-- SefHub LOADER + CRIMINAL SIMULATOR ESP
-- loadstring-ready, geldige thumbnail (512x512), ESP werkt
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- ============================================================
-- CONFIG
-- ============================================================
local CONFIG = {
	AppName = "SefHub",
	SubTitle = "LOADER",
	MemberText = "Member",
	Executor = "Solara",
	LoadingTime = 2.0,
	SplashTime = 3.2,

	-- Zet hier het exacte PlaceId van Criminal Simulator als je dat weet
	CrimSimPlaceId = 8240573098,

	Games = {
		{
			title = "Criminal Simulator",
			-- Eigen afbeelding? Zet hier "rbxassetid://JOUW_ID"
			image = "",
			scriptText = [[
-- ============================================
-- CRIMINAL SIMULATOR ESP (Guard / Police / NPC)
-- F3 = aan/uit
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local EXPECTED_PLACE_ID = 8240573098

local okInfo, productInfo = pcall(function()
	return MarketplaceService:GetProductInfo(game.PlaceId, Enum.InfoType.Asset)
end)
local gameName = (okInfo and productInfo and productInfo.Name) or game.Name

local isCrimSim = (game.PlaceId == EXPECTED_PLACE_ID)
	or gameName:lower():find("criminal simulator", 1, true)

if not isCrimSim then
	warn("[CrimSimESP] You are not in the same game — run this in Criminal Simulator.")
	local errGui = Instance.new("ScreenGui")
	errGui.Name = "CrimSimError"
	errGui.ResetOnSpawn = false
	errGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

	local errFrame = Instance.new("Frame")
	errFrame.BackgroundColor3 = Color3.fromRGB(40, 10, 14)
	errFrame.BorderSizePixel = 0
	errFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	errFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	errFrame.Size = UDim2.new(0, 420, 0, 150)
	errFrame.Parent = errGui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = errFrame
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(220, 45, 60)
	stroke.Thickness = 2
	stroke.Parent = errFrame

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 18
	title.TextColor3 = Color3.fromRGB(255, 80, 90)
	title.Text = "ERROR"
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.new(0, 20, 0, 16)
	title.Size = UDim2.new(1, -40, 0, 24)
	title.Parent = errFrame

	local msg = Instance.new("TextLabel")
	msg.BackgroundTransparency = 1
	msg.Font = Enum.Font.GothamBold
	msg.TextSize = 15
	msg.TextColor3 = Color3.fromRGB(255, 255, 255)
	msg.Text = "You are not in the same game"
	msg.TextXAlignment = Enum.TextXAlignment.Left
	msg.Position = UDim2.new(0, 20, 0, 46)
	msg.Size = UDim2.new(1, -40, 0, 22)
	msg.Parent = errFrame

	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 12
	sub.TextColor3 = Color3.fromRGB(200, 170, 175)
	sub.Text = "Run this script only in Criminal Simulator."
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.Position = UDim2.new(0, 20, 0, 72)
	sub.Size = UDim2.new(1, -40, 0, 18)
	sub.Parent = errFrame

	local okBtn = Instance.new("TextButton")
	okBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 60)
	okBtn.BorderSizePixel = 0
	okBtn.Font = Enum.Font.GothamBold
	okBtn.TextSize = 14
	okBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	okBtn.Text = "OK"
	okBtn.Position = UDim2.new(1, -110, 1, -46)
	okBtn.Size = UDim2.new(0, 90, 0, 30)
	okBtn.Parent = errFrame
	local okCorner = Instance.new("UICorner")
	okCorner.CornerRadius = UDim.new(0, 6)
	okCorner.Parent = okBtn
	okBtn.MouseButton1Click:Connect(function()
		errGui:Destroy()
	end)
	return
end

local GuardNames  = { "Guard", "Beveiliger", "Security", "Wachter" }
local PoliceNames = { "Police", "Politie", "Cop", "Agent", "Officer" }
local NPCNames    = { "NPC", "Character", "Worker", "Burger", "Ped", "Citizen" }

local Colors = {
	Guard  = Color3.fromRGB(255, 165, 0),
	Police = Color3.fromRGB(0, 170, 255),
	NPC    = Color3.fromRGB(0, 255, 100),
}

local RequireHumanoid = true
local ShowName = true
local ShowDistance = true
local ShowBox = true
local ShowHealth = true
local ShowLines = false
local MaxDistance = 0
local ScanInterval = 1.0

local espEnabled = true
local tracked = {}
local scanAcc = 0

local gui = Instance.new("ScreenGui")
gui.Name = "CrimSimESP_Overlay"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function Categorize(name)
	local lower = name:lower()
	for _, n in ipairs(GuardNames) do
		if lower:find(n:lower(), 1, true) then return "Guard" end
	end
	for _, n in ipairs(PoliceNames) do
		if lower:find(n:lower(), 1, true) then return "Police" end
	end
	for _, n in ipairs(NPCNames) do
		if lower:find(n:lower(), 1, true) then return "NPC" end
	end
	return nil
end

local function CreateESP(model, category)
	local color = Colors[category] or Colors.NPC

	local container = Instance.new("Frame")
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.Parent = gui

	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Parent = container

	local function stroke(name, pos, size)
		local f = Instance.new("Frame")
		f.Name = name
		f.BackgroundColor3 = color
		f.BorderSizePixel = 0
		f.BackgroundTransparency = 0.15
		f.Position = pos
		f.Size = size
		f.Parent = box
		return f
	end
	stroke("Top", UDim2.new(0,0,0,0), UDim2.new(1,0,0,1))
	stroke("Bottom", UDim2.new(0,0,1,-1), UDim2.new(1,0,0,1))
	stroke("Left", UDim2.new(0,0,0,0), UDim2.new(0,1,1,0))
	stroke("Right", UDim2.new(1,-1,0,0), UDim2.new(0,1,1,0))

	local healthBg = Instance.new("Frame")
	healthBg.BackgroundColor3 = Color3.fromRGB(20,20,20)
	healthBg.BorderSizePixel = 0
	healthBg.AnchorPoint = Vector2.new(1, 0.5)
	healthBg.Position = UDim2.new(0, -3, 0.5, 0)
	healthBg.Size = UDim2.new(0, 3, 1, 0)
	healthBg.Parent = box

	local healthFill = Instance.new("Frame")
	healthFill.BackgroundColor3 = color
	healthFill.BorderSizePixel = 0
	healthFill.AnchorPoint = Vector2.new(0, 1)
	healthFill.Position = UDim2.new(0, 0, 1, 0)
	healthFill.Size = UDim2.new(1, 0, 1, 0)
	healthFill.Parent = healthBg

	local nameLbl = Instance.new("TextLabel")
	nameLbl.BackgroundTransparency = 1
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.TextSize = 13
	nameLbl.TextColor3 = color
	nameLbl.TextStrokeTransparency = 0.4
	nameLbl.TextStrokeColor3 = Color3.fromRGB(0,0,0)
	nameLbl.AnchorPoint = Vector2.new(0.5, 1)
	nameLbl.Position = UDim2.new(0.5, 0, 0, -2)
	nameLbl.Size = UDim2.new(0, 160, 0, 16)
	nameLbl.Visible = ShowName
	nameLbl.Parent = container

	local distLbl = Instance.new("TextLabel")
	distLbl.BackgroundTransparency = 1
	distLbl.Font = Enum.Font.Gotham
	distLbl.TextSize = 11
	distLbl.TextColor3 = Color3.fromRGB(255,255,255)
	distLbl.TextStrokeTransparency = 0.4
	distLbl.TextStrokeColor3 = Color3.fromRGB(0,0,0)
	distLbl.AnchorPoint = Vector2.new(0.5, 0)
	distLbl.Position = UDim2.new(0.5, 0, 1, 2)
	distLbl.Size = UDim2.new(0, 120, 0, 14)
	distLbl.Visible = ShowDistance
	distLbl.Parent = container

	local line = Instance.new("Frame")
	line.BackgroundColor3 = color
	line.BackgroundTransparency = 0.4
	line.BorderSizePixel = 0
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Visible = ShowLines
	line.Parent = gui

	return {
		model = model,
		category = category,
		color = color,
		container = container,
		box = box,
		healthBg = healthBg,
		healthFill = healthFill,
		nameLbl = nameLbl,
		distLbl = distLbl,
		line = line,
	}
end

local function UpdateESP(e)
	local model = e.model
	if not model or not model.Parent then return false end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root then return true end

	if humanoid and humanoid.Health <= 0 then
		e.container.Visible = false
		e.line.Visible = false
		return true
	end

	if not espEnabled then
		e.container.Visible = false
		e.line.Visible = false
		return true
	end

	local rootPos = root.Position
	local camPos = Camera.CFrame.Position
	if MaxDistance > 0 and (rootPos - camPos).Magnitude > MaxDistance then
		e.container.Visible = false
		e.line.Visible = false
		return true
	end

	local headPos = rootPos + Vector3.new(0, 1.5, 0)
	local feetPos = rootPos - Vector3.new(0, 3, 0)
	local head2D, headOn = Camera:WorldToViewportPoint(headPos)
	local feet2D, feetOn = Camera:WorldToViewportPoint(feetPos)

	if not headOn and not feetOn then
		e.container.Visible = false
		e.line.Visible = false
		return true
	end

	local height = math.abs(head2D.Y - feet2D.Y)
	local width = height * 0.55
	if height < 2 then
		e.container.Visible = false
		e.line.Visible = false
		return true
	end

	local cx = (head2D.X + feet2D.X) / 2
	local cy = (head2D.Y + feet2D.Y) / 2

	e.container.Visible = true
	e.container.Position = UDim2.new(0, cx, 0, cy)
	e.container.Size = UDim2.new(0, width, 0, height)
	e.box.Visible = ShowBox

	if ShowName then
		e.nameLbl.Visible = true
		e.nameLbl.Text = string.format("[%s] %s", e.category, model.Name)
	end
	if ShowDistance then
		e.distLbl.Visible = true
		e.distLbl.Text = string.format("%d studs", math.floor((rootPos - camPos).Magnitude))
	end
	if ShowHealth and humanoid then
		e.healthBg.Visible = true
		e.healthFill.Size = UDim2.new(1, 0, math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1), 0)
	else
		e.healthBg.Visible = false
	end

	if ShowLines then
		local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
		local target = Vector2.new(cx, head2D.Y)
		local delta = target - center
		local dist = delta.Magnitude
		local ang = math.deg(math.atan2(delta.Y, delta.X))
		e.line.Visible = true
		e.line.Position = UDim2.new(0, center.X + delta.X / 2, 0, center.Y + delta.Y / 2)
		e.line.Size = UDim2.new(0, dist, 0, 1)
		e.line.Rotation = ang
	else
		e.line.Visible = false
	end

	return true
end

local function Scan()
	for model, e in pairs(tracked) do
		if not model.Parent then
			e.container:Destroy()
			e.line:Destroy()
			tracked[model] = nil
		end
	end

	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("Model") and not tracked[d] then
			local cat = Categorize(d.Name)
			if cat then
				local hum = d:FindFirstChildOfClass("Humanoid")
				if (not RequireHumanoid) or hum then
					if d ~= LocalPlayer.Character then
						tracked[d] = CreateESP(d, cat)
					end
				end
			end
		end
	end
end

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F3 then
		espEnabled = not espEnabled
		for _, e in pairs(tracked) do
			e.container.Visible = espEnabled
			e.line.Visible = espEnabled and ShowLines
		end
	end
end)

RunService.RenderStepped:Connect(function(dt)
	scanAcc = scanAcc + dt
	if scanAcc >= ScanInterval then
		scanAcc = 0
		Scan()
	end
	if not espEnabled then return end
	for model, e in pairs(tracked) do
		if not UpdateESP(e) then
			e.container:Destroy()
			e.line:Destroy()
			tracked[model] = nil
		end
	end
end)

print("[CrimSimESP] geladen. F3 = aan/uit.")
]],
		},
	},
}

-- ============================================================
-- STATE
-- ============================================================
local guiOpen = true
local activeTab = "Home"
local screenGui
local mainFrame
local contentFrame
local tabBarFrame
local tabButtons = {}
local sessionStart = os.clock()
local loadToken = 0

-- ============================================================
-- KLEUREN
-- ============================================================
local C = {
	Bg        = Color3.fromRGB(18, 18, 22),
	Panel     = Color3.fromRGB(24, 24, 30),
	Panel2    = Color3.fromRGB(30, 30, 38),
	Border    = Color3.fromRGB(45, 45, 58),
	Accent    = Color3.fromRGB(220, 45, 60),
	Accent2   = Color3.fromRGB(180, 30, 45),
	Text      = Color3.fromRGB(235, 235, 245),
	Muted     = Color3.fromRGB(140, 140, 160),
	Green     = Color3.fromRGB(60, 200, 120),
	Card      = Color3.fromRGB(26, 26, 34),
	CardHover = Color3.fromRGB(36, 36, 48),
	GreenRim  = Color3.fromRGB(60, 200, 120),
	SplashBg  = Color3.fromRGB(14, 12, 18),
	SplashPink= Color3.fromRGB(255, 90, 120),
	SplashGold= Color3.fromRGB(210, 170, 60),
	SplashWhite= Color3.fromRGB(255, 255, 255),
}

-- ============================================================
-- HELPERS
-- ============================================================
local function MakeLabel(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.Gotham
	l.TextColor3 = C.Text
	l.TextSize = 13
	l.TextXAlignment = Enum.TextXAlignment.Left
	for k, v in pairs(props) do l[k] = v end
	l.Parent = parent
	return l
end

local function MakeButton(parent, props)
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = C.Panel2
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = C.Text
	b.TextSize = 13
	for k, v in pairs(props) do b[k] = v end
	b.Parent = parent
	return b
end

local function Round(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = obj
end

local function Stroke(obj, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or C.Border
	s.Thickness = thickness or 1
	s.Transparency = 0.2
	s.Parent = obj
	return s
end

local function GetCurrentUserInfo()
	local userId = LocalPlayer.UserId
	return {
		name = LocalPlayer.Name,
		displayName = LocalPlayer.DisplayName,
		id = "@" .. tostring(userId),
		avatar = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId),
	}
end

local function FormatDuration(totalSeconds)
	totalSeconds = math.max(0, math.floor(totalSeconds))
	local h = math.floor(totalSeconds / 3600)
	local m = math.floor((totalSeconds % 3600) / 60)
	local s = totalSeconds % 60
	if h > 0 then return string.format("%dh %dm", h, m)
	elseif m > 0 then return string.format("%dm %ds", m, s)
	else return string.format("%ds", s) end
end

local function GetSessionTimeString()
	return FormatDuration(os.clock() - sessionStart)
end

local BuildHomePage
local BuildScriptsPage
local BuildCodeViewer
local BuildUtilityPage
local BuildSettingsPage
local AddTab
local SetActiveTab
local ClearContent

-- ============================================================
-- SPLASH
-- ============================================================
local function BuildSplash(onDone)
	local splash = Instance.new("Frame")
	splash.Name = "SefHubSplash"
	splash.BackgroundColor3 = C.SplashBg
	splash.BorderSizePixel = 0
	splash.Size = UDim2.new(1, 0, 1, 0)
	splash.ZIndex = 50
	splash.Parent = screenGui

	local glow = Instance.new("Frame")
	glow.BackgroundColor3 = C.SplashGold
	glow.BackgroundTransparency = 0.88
	glow.BorderSizePixel = 0
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.new(0.5, 0, 0.5, 0)
	glow.Size = UDim2.new(1.6, 0, 0, 120)
	glow.Rotation = -18
	glow.ZIndex = 51
	glow.Parent = splash

	local glow2 = Instance.new("Frame")
	glow2.BackgroundColor3 = C.Accent
	glow2.BackgroundTransparency = 0.92
	glow2.BorderSizePixel = 0
	glow2.AnchorPoint = Vector2.new(0.5, 0.5)
	glow2.Position = UDim2.new(0.45, 0, 0.45, 0)
	glow2.Size = UDim2.new(1.2, 0, 0, 90)
	glow2.Rotation = -18
	glow2.ZIndex = 51
	glow2.Parent = splash

	local title = MakeLabel(splash, {
		Text = CONFIG.AppName,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.40, 0),
		Size = UDim2.new(0, 700, 0, 120),
		TextSize = 76,
		Font = Enum.Font.GothamBlack,
		TextColor3 = C.SplashPink,
		TextStrokeColor3 = Color3.fromRGB(40, 10, 20),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 52,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})

	local sub = MakeLabel(splash, {
		Text = CONFIG.SubTitle,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.50, 0),
		Size = UDim2.new(0, 500, 0, 30),
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.SplashWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 52,
		TextTransparency = 1,
	})

	local barBg = Instance.new("Frame")
	barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	barBg.BorderSizePixel = 0
	barBg.AnchorPoint = Vector2.new(0.5, 0.5)
	barBg.Position = UDim2.new(0.5, 0, 0.63, 0)
	barBg.Size = UDim2.new(0, 360, 0, 8)
	barBg.ZIndex = 52
	barBg.Parent = splash
	Round(barBg, 4)

	local barFill = Instance.new("Frame")
	barFill.BackgroundColor3 = C.Accent
	barFill.BorderSizePixel = 0
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.ZIndex = 53
	barFill.Parent = barBg
	Round(barFill, 4)

	local tip = Instance.new("Frame")
	tip.BackgroundColor3 = C.SplashWhite
	tip.BorderSizePixel = 0
	tip.AnchorPoint = Vector2.new(0.5, 0.5)
	tip.Position = UDim2.new(1, 0, 0.5, 0)
	tip.Size = UDim2.new(0, 10, 0, 14)
	tip.ZIndex = 54
	tip.Parent = barFill
	Round(tip, 5)

	TweenService:Create(title, TweenInfo.new(0.6, Enum.EasingStyle.Quad), {
		TextTransparency = 0,
		TextStrokeTransparency = 0,
	}):Play()
	task.delay(0.25, function()
		TweenService:Create(sub, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
			TextTransparency = 0,
		}):Play()
	end)

	task.spawn(function()
		local start = os.clock()
		while os.clock() - start < CONFIG.SplashTime do
			if not splash.Parent then return end
			local alpha = (os.clock() - start) / CONFIG.SplashTime
			barFill.Size = UDim2.new(alpha, 0, 1, 0)
			local pulse = 0.5 + 0.5 * math.sin((os.clock() - start) * 6)
			title.TextColor3 = Color3.fromRGB(
				math.floor(255 * (0.85 + 0.15 * pulse)),
				math.floor(90 * (0.85 + 0.15 * pulse)),
				math.floor(120 * (0.85 + 0.15 * pulse))
			)
			task.wait(0.02)
		end
		barFill.Size = UDim2.new(1, 0, 1, 0)
		task.wait(0.25)

		local fadeOut = TweenService:Create(splash, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
		fadeOut:Play()
		TweenService:Create(title, TweenInfo.new(0.45), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		TweenService:Create(sub, TweenInfo.new(0.45), { TextTransparency = 1 }):Play()
		TweenService:Create(barBg, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(barFill, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(tip, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(glow, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(glow2, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		fadeOut.Completed:Wait()
		splash:Destroy()
		if onDone then onDone() end
	end)
end

-- ============================================================
-- GUI BOUWEN
-- ============================================================
local function BuildGUI()
	local existing = PlayerGui:FindFirstChild("SefHubGUI")
	if existing then existing:Destroy() end

	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SefHubGUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = PlayerGui

	BuildSplash(function()
		if mainFrame then mainFrame.Visible = true end
	end)

	mainFrame = Instance.new("Frame")
	mainFrame.Name = "Main"
	mainFrame.BackgroundColor3 = C.Bg
	mainFrame.BorderSizePixel = 0
	mainFrame.Position = UDim2.new(0.5, -480, 0.5, -300)
	mainFrame.Size = UDim2.new(0, 960, 0, 600)
	mainFrame.Active = true
	mainFrame.Draggable = true
	mainFrame.Parent = screenGui
	mainFrame.Visible = false
	Round(mainFrame, 12)
	Stroke(mainFrame, C.Border, 1)

	local topBar = Instance.new("Frame")
	topBar.BackgroundColor3 = C.Panel
	topBar.BorderSizePixel = 0
	topBar.Size = UDim2.new(1, 0, 0, 56)
	topBar.Parent = mainFrame
	Round(topBar, 12)

	MakeLabel(topBar, {
		Text = "⚡ SefHub",
		Position = UDim2.new(0, 20, 0, 14),
		Size = UDim2.new(0, 220, 0, 28),
		TextSize = 18,
		Font = Enum.Font.GothamBlack,
		TextColor3 = C.Accent,
	})

	local fpsLabel = MakeLabel(topBar, {
		Text = "60 FPS",
		Position = UDim2.new(1, -190, 0, 18),
		Size = UDim2.new(0, 90, 0, 20),
		TextSize = 12,
		TextColor3 = C.Green,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	local closeBtn = MakeButton(topBar, {
		Text = "✕",
		Position = UDim2.new(1, -48, 0, 12),
		Size = UDim2.new(0, 32, 0, 32),
		BackgroundColor3 = C.Accent,
		TextSize = 16,
	})
	Round(closeBtn, 6)
	closeBtn.MouseButton1Click:Connect(function()
		guiOpen = false
		mainFrame.Visible = false
	end)

	local frameCount = 0
	local lastTime = os.clock()
	local fpsConn = RunService.RenderStepped:Connect(function()
		frameCount = frameCount + 1
		local now = os.clock()
		local elapsed = now - lastTime
		if elapsed >= 0.5 then
			local fps = math.floor(frameCount / elapsed + 0.5)
			fpsLabel.Text = tostring(fps) .. " FPS"
			frameCount = 0
			lastTime = now
		end
	end)
	screenGui.Destroying:Connect(function()
		if fpsConn then fpsConn:Disconnect() end
	end)

	tabBarFrame = Instance.new("Frame")
	tabBarFrame.BackgroundColor3 = C.Bg
	tabBarFrame.BorderSizePixel = 0
	tabBarFrame.Position = UDim2.new(0, 0, 0, 56)
	tabBarFrame.Size = UDim2.new(1, 0, 0, 44)
	tabBarFrame.Parent = mainFrame

	local tabs = { "Home", "Scripts", "Utility", "Settings" }
	local x = 20
	for _, tabName in ipairs(tabs) do
		local btn = MakeButton(tabBarFrame, {
			Text = tabName,
			Position = UDim2.new(0, x, 0, 8),
			Size = UDim2.new(0, 90, 0, 28),
			BackgroundTransparency = 1,
			TextColor3 = C.Muted,
			TextSize = 13,
		})
		tabButtons[tabName] = btn
		x = x + 95
	end

	contentFrame = Instance.new("Frame")
	contentFrame.BackgroundTransparency = 1
	contentFrame.Position = UDim2.new(0, 0, 0, 100)
	contentFrame.Size = UDim2.new(1, 0, 1, -100)
	contentFrame.Parent = mainFrame

	return screenGui
end

-- ============================================================
-- HELPERS
-- ============================================================
ClearContent = function()
	for _, child in ipairs(contentFrame:GetChildren()) do
		child:Destroy()
	end
end

SetActiveTab = function(tabName)
	activeTab = tabName
	for name, btn in pairs(tabButtons) do
		if name == tabName then
			btn.TextColor3 = C.Text
			btn.BackgroundTransparency = 0
			btn.BackgroundColor3 = C.Panel2
		else
			btn.TextColor3 = C.Muted
			btn.BackgroundTransparency = 1
		end
	end
end

AddTab = function(tabName, onClick)
	if tabButtons[tabName] then return tabButtons[tabName] end
	local count = 0
	for _ in pairs(tabButtons) do count = count + 1 end
	local posX = 20 + count * 95
	local btn = MakeButton(tabBarFrame, {
		Text = tabName,
		Position = UDim2.new(0, posX, 0, 8),
		Size = UDim2.new(0, 90, 0, 28),
		BackgroundTransparency = 1,
		TextColor3 = C.Muted,
		TextSize = 13,
	})
	tabButtons[tabName] = btn
	if onClick then btn.MouseButton1Click:Connect(onClick) end
	return btn
end

-- ============================================================
-- HOME
-- ============================================================
BuildHomePage = function()
	ClearContent()
	SetActiveTab("Home")

	local userInfo = GetCurrentUserInfo()

	local welcome = Instance.new("Frame")
	welcome.BackgroundColor3 = C.Panel
	welcome.BorderSizePixel = 0
	welcome.Position = UDim2.new(0, 20, 0, 15)
	welcome.Size = UDim2.new(1, -40, 0, 100)
	welcome.Parent = contentFrame
	Round(welcome, 10)
	Stroke(welcome, C.Border, 1)

	local avatar = Instance.new("ImageLabel")
	avatar.BackgroundColor3 = C.Panel2
	avatar.BorderSizePixel = 0
	avatar.Position = UDim2.new(0, 20, 0, 20)
	avatar.Size = UDim2.new(0, 60, 0, 60)
	avatar.Image = userInfo.avatar
	avatar.Parent = welcome
	Round(avatar, 30)

	MakeLabel(welcome, { Text = "WELCOME BACK", Position = UDim2.new(0, 95, 0, 18), Size = UDim2.new(0, 200, 0, 16), TextSize = 11, TextColor3 = C.Muted })
	MakeLabel(welcome, { Text = userInfo.displayName, Position = UDim2.new(0, 95, 0, 34), Size = UDim2.new(0, 400, 0, 30), TextSize = 24, Font = Enum.Font.GothamBlack, TextColor3 = C.Text })
	MakeLabel(welcome, { Text = "@" .. userInfo.name, Position = UDim2.new(0, 95, 0, 64), Size = UDim2.new(0, 300, 0, 18), TextSize = 12, TextColor3 = C.Muted })

	local infoCards = {
		{ title = "MEMBER", value = CONFIG.MemberText, color = C.Accent },
		{ title = "TIME PLAYED", value = GetSessionTimeString(), color = C.Text, live = true },
		{ title = "EXECUTOR", value = CONFIG.Executor, color = C.Text },
	}
	local cardW = 290
	local cardH = 70
	local timeLabel
	for i, card in ipairs(infoCards) do
		local f = Instance.new("Frame")
		f.BackgroundColor3 = C.Panel
		f.BorderSizePixel = 0
		f.Position = UDim2.new(0, 20 + (i - 1) * (cardW + 10), 0, 130)
		f.Size = UDim2.new(0, cardW, 0, cardH)
		f.Parent = contentFrame
		Round(f, 10)
		Stroke(f, C.Border, 1)

		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = card.color
		bar.BorderSizePixel = 0
		bar.Position = UDim2.new(0, 0, 0, 10)
		bar.Size = UDim2.new(0, 3, 0, cardH - 20)
		bar.Parent = f

		MakeLabel(f, { Text = card.title, Position = UDim2.new(0, 15, 0, 12), Size = UDim2.new(1, -20, 0, 16), TextSize = 11, TextColor3 = C.Muted })
		local val = MakeLabel(f, { Text = card.value, Position = UDim2.new(0, 15, 0, 34), Size = UDim2.new(1, -20, 0, 26), TextSize = 18, Font = Enum.Font.GothamBold, TextColor3 = C.Text })
		if card.live then timeLabel = val end
	end

	if timeLabel then
		task.spawn(function()
			while timeLabel and timeLabel.Parent do
				timeLabel.Text = GetSessionTimeString()
				task.wait(1)
			end
		end)
	end

	local lib = Instance.new("Frame")
	lib.BackgroundColor3 = C.Panel
	lib.BorderSizePixel = 0
	lib.Position = UDim2.new(0, 20, 0, 220)
	lib.Size = UDim2.new(1, -40, 0, 100)
	lib.Parent = contentFrame
	Round(lib, 10)
	Stroke(lib, C.Border, 1)

	local gameCount = #CONFIG.Games
	MakeLabel(lib, { Text = "SCRIPT LIBRARY", Position = UDim2.new(0, 18, 0, 12), Size = UDim2.new(0, 200, 0, 16), TextSize = 11, TextColor3 = C.Muted })
	MakeLabel(lib, { Text = gameCount .. " games beschikbaar", Position = UDim2.new(0, 18, 0, 36), Size = UDim2.new(0, 300, 0, 22), TextSize = 16, TextColor3 = C.Text })
	MakeLabel(lib, { Text = "Klik op Browse om je games te bekijken", Position = UDim2.new(0, 18, 0, 62), Size = UDim2.new(0, 400, 0, 18), TextSize = 12, TextColor3 = C.Muted })

	local browseBtn = MakeButton(lib, {
		Text = "Browse Scripts →",
		Position = UDim2.new(1, -180, 0, 34),
		Size = UDim2.new(0, 160, 0, 32),
		BackgroundColor3 = C.Accent2,
	})
	Round(browseBtn, 6)
	browseBtn.MouseButton1Click:Connect(function() BuildScriptsPage(true) end)
end

-- ============================================================
-- SCRIPTS / BROWSE + HOVER + AUTO THUMBNAIL (512x512)
-- ============================================================
BuildScriptsPage = function(withLoading)
	ClearContent()
	SetActiveTab("Scripts")

	local token = loadToken + 1
	loadToken = token

	local function BuildGrid()
		if loadToken ~= token then return end
		ClearContent()

		local topRow = Instance.new("Frame")
		topRow.BackgroundTransparency = 1
		topRow.Position = UDim2.new(0, 20, 0, 8)
		topRow.Size = UDim2.new(1, -40, 0, 32)
		topRow.Parent = contentFrame

		local backBtn = MakeButton(topRow, {
			Text = "← Terug",
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(0, 90, 0, 30),
			BackgroundColor3 = C.Panel2,
		})
		Round(backBtn, 6)
		backBtn.MouseButton1Click:Connect(function() BuildHomePage() end)

		MakeLabel(topRow, {
			Text = #CONFIG.Games .. " games",
			Position = UDim2.new(1, -160, 0, 4),
			Size = UDim2.new(0, 160, 0, 22),
			TextSize = 12,
			TextColor3 = C.Muted,
			TextXAlignment = Enum.TextXAlignment.Right,
		})

		AddTab("Games", function() BuildScriptsPage(true) end)

		local scroll = Instance.new("ScrollingFrame")
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.Position = UDim2.new(0, 20, 0, 48)
		scroll.Size = UDim2.new(1, -40, 1, -60)
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.ScrollBarThickness = 6
		scroll.Parent = contentFrame

		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.new(0, 140, 0, 110)
		grid.CellPadding = UDim2.new(0, 12, 0, 12)
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = scroll

		for i, gameData in ipairs(CONFIG.Games) do
			local card = Instance.new("Frame")
			card.Name = "Card_" .. i
			card.BackgroundColor3 = C.Card
			card.BorderSizePixel = 0
			card.LayoutOrder = i
			card.Parent = scroll
			Round(card, 10)
			local cardStroke = Stroke(card, C.GreenRim, 1.5)

			local img = Instance.new("ImageLabel")
			img.BackgroundColor3 = C.Panel2
			img.BorderSizePixel = 0
			img.Size = UDim2.new(1, -10, 1, -10)
			img.Position = UDim2.new(0, 5, 0, 5)
			img.ScaleType = Enum.ScaleType.Crop
			img.Parent = card
			Round(img, 8)

			if gameData.image and gameData.image ~= "" then
				img.Image = gameData.image
			else
				-- Fallback "CS" tekst + geldige 512x512 GameIcon thumbnail
				local fallbackLabel = MakeLabel(card, {
					Text = "CS",
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(1, 0, 1, -28),
					TextSize = 46,
					Font = Enum.Font.GothamBlack,
					TextColor3 = Color3.fromRGB(220, 45, 60),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 2,
				})
				img.Image = string.format(
					"rbxthumb://type=GameIcon&id=%d&w=512&h=512",
					CONFIG.CrimSimPlaceId
				)
				-- Verberg fallback als de afbeelding lukt
				img.ImageLoaded:Connect(function()
					fallbackLabel.Visible = false
				end)
			end

			local title = MakeLabel(card, {
				Text = gameData.title,
				Position = UDim2.new(0, 0, 1, -28),
				Size = UDim2.new(1, 0, 0, 24),
				TextSize = 12,
				Font = Enum.Font.GothamBold,
				TextColor3 = C.Text,
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			Round(title, 6)
			title.BackgroundTransparency = 0.25
			title.BackgroundColor3 = C.Bg

			local btn = MakeButton(card, {
				Text = "",
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			})

			btn.MouseEnter:Connect(function()
				cardStroke.Color = C.Accent
				cardStroke.Thickness = 2
				TweenService:Create(card, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.new(0, 150, 0, 118),
				}):Play()
				TweenService:Create(img, TweenInfo.new(0.15), {
					Size = UDim2.new(1, 6, 1, 6),
					Position = UDim2.new(0, 2, 0, 2),
				}):Play()
			end)
			btn.MouseLeave:Connect(function()
				cardStroke.Color = C.GreenRim
				cardStroke.Thickness = 1.5
				TweenService:Create(card, TweenInfo.new(0.15), {
					Size = UDim2.new(0, 140, 0, 110),
				}):Play()
				TweenService:Create(img, TweenInfo.new(0.15), {
					Size = UDim2.new(1, -10, 1, -10),
					Position = UDim2.new(0, 5, 0, 5),
				}):Play()
			end)

			btn.MouseButton1Click:Connect(function()
				BuildCodeViewer(gameData)
			end)
		end
	end

	if withLoading then
		local overlay = Instance.new("Frame")
		overlay.BackgroundColor3 = C.Bg
		overlay.BorderSizePixel = 0
		overlay.Size = UDim2.new(1, 0, 1, 0)
		overlay.ZIndex = 10
		overlay.Parent = contentFrame

		local spinner = Instance.new("Frame")
		spinner.BackgroundColor3 = C.Accent
		spinner.BorderSizePixel = 0
		spinner.AnchorPoint = Vector2.new(0.5, 0.5)
		spinner.Position = UDim2.new(0.5, 0, 0.42, 0)
		spinner.Size = UDim2.new(0, 42, 0, 42)
		spinner.ZIndex = 11
		spinner.Parent = overlay
		Round(spinner, 21)

		MakeLabel(overlay, {
			Text = "Loading games...",
			Position = UDim2.new(0.5, -150, 0.52, 0),
			Size = UDim2.new(0, 300, 0, 26),
			TextSize = 18,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.Text,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 12,
		})

		local barBg = Instance.new("Frame")
		barBg.BackgroundColor3 = C.Panel2
		barBg.BorderSizePixel = 0
		barBg.AnchorPoint = Vector2.new(0.5, 0.5)
		barBg.Position = UDim2.new(0.5, 0, 0.60, 0)
		barBg.Size = UDim2.new(0, 320, 0, 8)
		barBg.ZIndex = 11
		barBg.Parent = overlay
		Round(barBg, 4)

		local barFill = Instance.new("Frame")
		barFill.BackgroundColor3 = C.Accent
		barFill.BorderSizePixel = 0
		barFill.Size = UDim2.new(0, 0, 1, 0)
		barFill.ZIndex = 12
		barFill.Parent = barBg
		Round(barFill, 4)

		task.spawn(function()
			local duration = CONFIG.LoadingTime
			local start = os.clock()
			while os.clock() - start < duration do
				if loadToken ~= token then return end
				local alpha = (os.clock() - start) / duration
				barFill.Size = UDim2.new(alpha, 0, 1, 0)
				spinner.Rotation = (spinner.Rotation + 6) % 360
				task.wait(0.03)
			end
			barFill.Size = UDim2.new(1, 0, 1, 0)
			task.wait(0.15)
			if loadToken == token then
				overlay:Destroy()
				BuildGrid()
			end
		end)
	else
		BuildGrid()
	end
end

-- ============================================================
-- CODE VIEWER + RUN (loadstring) + ERROR POPUP
-- ============================================================
BuildCodeViewer = function(gameData)
	ClearContent()
	SetActiveTab("Scripts")

	local header = Instance.new("Frame")
	header.BackgroundColor3 = C.Panel
	header.BorderSizePixel = 0
	header.Position = UDim2.new(0, 20, 0, 10)
	header.Size = UDim2.new(1, -40, 0, 48)
	header.Parent = contentFrame
	Round(header, 10)
	Stroke(header, C.Border, 1)

	local backBtn = MakeButton(header, {
		Text = "← Terug",
		Position = UDim2.new(0, 12, 0, 10),
		Size = UDim2.new(0, 86, 0, 28),
		BackgroundColor3 = C.Panel2,
	})
	Round(backBtn, 6)
	backBtn.MouseButton1Click:Connect(function()
		BuildScriptsPage(false)
	end)

	MakeLabel(header, {
		Text = gameData.title .. " — ESP Script",
		Position = UDim2.new(0, 110, 0, 14),
		Size = UDim2.new(0, 400, 0, 24),
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.Text,
	})

	local runBtn = MakeButton(header, {
		Text = "▶ Run ESP",
		Position = UDim2.new(1, -120, 0, 10),
		Size = UDim2.new(0, 108, 0, 28),
		BackgroundColor3 = C.Accent,
	})
	Round(runBtn, 6)

	local box = Instance.new("ScrollingFrame")
	box.BackgroundColor3 = C.Panel
	box.BorderSizePixel = 0
	box.Position = UDim2.new(0, 20, 0, 68)
	box.Size = UDim2.new(1, -40, 1, -78)
	box.AutomaticCanvasSize = Enum.AutomaticSize.Y
	box.ScrollBarThickness = 6
	box.Parent = contentFrame
	Round(box, 10)
	Stroke(box, C.Border, 1)

	local code = Instance.new("TextLabel")
	code.BackgroundTransparency = 1
	code.Font = Enum.Font.Code
	code.TextSize = 13
	code.TextColor3 = C.Text
	code.TextXAlignment = Enum.TextXAlignment.Left
	code.TextYAlignment = Enum.TextYAlignment.Top
	code.Size = UDim2.new(1, -20, 1, -20)
	code.Position = UDim2.new(0, 10, 0, 10)
	code.Text = gameData.scriptText or "-- Geen script"
	code.Parent = box

	runBtn.MouseButton1Click:Connect(function()
		local okInfo, productInfo = pcall(function()
			return MarketplaceService:GetProductInfo(game.PlaceId, Enum.InfoType.Asset)
		end)
		local gameName = (okInfo and productInfo and productInfo.Name) or game.Name
		local isCrimSim = (game.PlaceId == CONFIG.CrimSimPlaceId)
			or gameName:lower():find("criminal simulator", 1, true)

		if not isCrimSim then
			local errGui = Instance.new("ScreenGui")
			errGui.Name = "SefHubError"
			errGui.ResetOnSpawn = false
			errGui.IgnoreGuiInset = true
			errGui.Parent = PlayerGui

			local errFrame = Instance.new("Frame")
			errFrame.BackgroundColor3 = Color3.fromRGB(40, 10, 14)
			errFrame.BorderSizePixel = 0
			errFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			errFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
			errFrame.Size = UDim2.new(0, 420, 0, 150)
			errFrame.Parent = errGui
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 12)
			corner.Parent = errFrame
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(220, 45, 60)
			stroke.Thickness = 2
			stroke.Parent = errFrame

			local title = Instance.new("TextLabel")
			title.BackgroundTransparency = 1
			title.Font = Enum.Font.GothamBlack
			title.TextSize = 18
			title.TextColor3 = Color3.fromRGB(255, 80, 90)
			title.Text = "ERROR"
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Position = UDim2.new(0, 20, 0, 16)
			title.Size = UDim2.new(1, -40, 0, 24)
			title.Parent = errFrame

			local msg = Instance.new("TextLabel")
			msg.BackgroundTransparency = 1
			msg.Font = Enum.Font.GothamBold
			msg.TextSize = 15
			msg.TextColor3 = Color3.fromRGB(255, 255, 255)
			msg.Text = "You are not in the same game"
			msg.TextXAlignment = Enum.TextXAlignment.Left
			msg.Position = UDim2.new(0, 20, 0, 46)
			msg.Size = UDim2.new(1, -40, 0, 22)
			msg.Parent = errFrame

			local sub = Instance.new("TextLabel")
			sub.BackgroundTransparency = 1
			sub.Font = Enum.Font.Gotham
			sub.TextSize = 12
			sub.TextColor3 = Color3.fromRGB(200, 170, 175)
			sub.Text = "Run this script only in Criminal Simulator."
			sub.TextXAlignment = Enum.TextXAlignment.Left
			sub.Position = UDim2.new(0, 20, 0, 72)
			sub.Size = UDim2.new(1, -40, 0, 18)
			sub.Parent = errFrame

			local okBtn = Instance.new("TextButton")
			okBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 60)
			okBtn.BorderSizePixel = 0
			okBtn.Font = Enum.Font.GothamBold
			okBtn.TextSize = 14
			okBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			okBtn.Text = "OK"
			okBtn.Position = UDim2.new(1, -110, 1, -46)
			okBtn.Size = UDim2.new(0, 90, 0, 30)
			okBtn.Parent = errFrame
			local okCorner = Instance.new("UICorner")
			okCorner.CornerRadius = UDim.new(0, 6)
			okCorner.Parent = okBtn
			okBtn.MouseButton1Click:Connect(function()
				errGui:Destroy()
			end)
			return
		end

		if loadstring then
			local fn, compileErr = loadstring(gameData.scriptText)
			if not fn then
				warn("[SefHub] Compile fout: " .. tostring(compileErr))
				return
			end
			local ok, err = pcall(fn)
			if not ok then
				warn("[SefHub] ESP fout: " .. tostring(err))
			end
		else
			warn("[SefHub] loadstring niet beschikbaar in Studio — gebruik een executor.")
		end
	end)
end

-- ============================================================
-- UTILITY / SETTINGS
-- ============================================================
BuildUtilityPage = function()
	ClearContent()
	SetActiveTab("Utility")
	local panel = Instance.new("Frame")
	panel.BackgroundColor3 = C.Panel
	panel.BorderSizePixel = 0
	panel.Position = UDim2.new(0, 20, 0, 15)
	panel.Size = UDim2.new(1, -40, 0, 120)
	panel.Parent = contentFrame
	Round(panel, 10)
	Stroke(panel, C.Border, 1)
	MakeLabel(panel, { Text = "UTILITY", Position = UDim2.new(0, 18, 0, 12), Size = UDim2.new(0, 200, 0, 16), TextSize = 11, TextColor3 = C.Muted })
	MakeLabel(panel, { Text = "Hier komen tools: teleport, speed, fly, enz.", Position = UDim2.new(0, 18, 0, 40), Size = UDim2.new(1, -30, 0, 22), TextSize = 14, TextColor3 = C.Text })
end

BuildSettingsPage = function()
	ClearContent()
	SetActiveTab("Settings")
	local panel = Instance.new("Frame")
	panel.BackgroundColor3 = C.Panel
	panel.BorderSizePixel = 0
	panel.Position = UDim2.new(0, 20, 0, 15)
	panel.Size = UDim2.new(1, -40, 0, 120)
	panel.Parent = contentFrame
	Round(panel, 10)
	Stroke(panel, C.Border, 1)
	MakeLabel(panel, { Text = "SETTINGS", Position = UDim2.new(0, 18, 0, 12), Size = UDim2.new(0, 200, 0, 16), TextSize = 11, TextColor3 = C.Muted })
	MakeLabel(panel, { Text = "F2 = GUI open/dicht. F3 = Criminal Simulator ESP aan/uit.", Position = UDim2.new(0, 18, 0, 40), Size = UDim2.new(1, -30, 0, 22), TextSize = 14, TextColor3 = C.Text })
end

-- ============================================================
-- TABS + F2 + START
-- ============================================================
local function BindTabs()
	tabButtons["Home"].MouseButton1Click:Connect(function() BuildHomePage() end)
	tabButtons["Scripts"].MouseButton1Click:Connect(function() BuildScriptsPage(false) end)
	tabButtons["Utility"].MouseButton1Click:Connect(function() BuildUtilityPage() end)
	tabButtons["Settings"].MouseButton1Click:Connect(function() BuildSettingsPage() end)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.F2 then
		if mainFrame then
			guiOpen = not guiOpen
			mainFrame.Visible = guiOpen
		end
	end
end)

BuildGUI()
BindTabs()
BuildHomePage()

print("[SefHub] GUI geladen. F2 = open/dicht. Gebruiker: " .. LocalPlayer.Name)
