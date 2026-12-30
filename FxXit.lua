--[[
FxXit - Client Dev Tool (ESP, Crosshair, Inventory & Aimbot)
Controles:

Insert: Minimizar / Restaurar interface Fluent

End: Descarregar tudo e limpar Drawings

MouseButton1 (quando AimbotOnlyOnFire ativo): Mira assistida
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local DefaultSettings = {
-- ESP Geral
ESPEnabled = true,
TeamCheck = true,
FriendsCheck = false,
MaxDistance = 1500,

-- Box ESP
BoxEnabled = true,
BoxStyle = "Corner", -- "Corner" ou "Full"
BoxColor = Color3.fromRGB(255, 255, 255),
BoxThickness = 1.5,
BoxFill = true,
BoxFillColor = Color3.fromRGB(255, 255, 255),
BoxFillTransparency = 0.85,

-- Health Bar
HealthBarEnabled = true,
HealthBarWidth = 3,

-- Info ESP
NameEnabled = true,
DistanceEnabled = true,
TextSize = 13,
TextColor = Color3.fromRGB(240, 240, 240),

-- Tracers
TracersEnabled = false,
TracerOrigin = "Bottom", -- "Bottom", "Center", "Top"
TracerColor = Color3.fromRGB(255, 255, 255),
TracerThickness = 1,

-- Skeleton
SkeletonEnabled = false,
SkeletonColor = Color3.fromRGB(120, 220, 255),
SkeletonThickness = 1.2,

-- Crosshair
CrosshairEnabled = true,
CrosshairStyle = "Cross + Dot", -- "Cross", "Dot", "Circle", "Cross + Dot", "Circle + Dot"
CrosshairSize = 8,
CrosshairGap = 4,
CrosshairThickness = 1.5,
CrosshairDotSize = 2.5,
CrosshairDotFilled = true,
CrosshairCircleRadius = 10,
CrosshairColor = Color3.fromRGB(0, 255, 140),

-- Inventory Viewer
InventoryViewerEnabled = false,
InventoryIncludeBackpack = true,
InventoryShowEquippedOnly = false,
InventoryOnESP = true,
InventoryESPMaxItems = 8,
InventoryESPOffsetX = 10,

-- Aimbot
AimbotEnabled = true,
AimbotOnlyOnFire = true,
AimbotTargetPart = "Head", -- "Head", "HumanoidRootPart", "UpperTorso"
AimbotSmoothing = 0.22, -- 0.05 (suave) a 1.0 (instantaneo)
AimbotFOV = 140,
AimbotShowFOV = true,
AimbotFOVColor = Color3.fromRGB(255, 190, 80),
AimbotFOVThickness = 1.5,
AimbotTeamCheck = true,
AimbotTargetSameTeam = false, -- Se true, permite puxar em jogadores do mesmo time
AimbotFriendsCheck = true, -- Ignora amigos do Roblox quando ativo
AimbotVisibilityCheck = true,
AimbotMaxDistance = 900,
AimbotStickyTarget = true,

-- Sync
SyncInterval = 30


}

local function CloneColor3(c)
return Color3.new(c.R, c.G, c.B)
end

local function CloneDefaultSettings()
local copy = {}
for k, v in pairs(DefaultSettings) do
if typeof(v) == "Color3" then
copy[k] = CloneColor3(v)
else
copy[k] = v
end
end
return copy
end

local Settings = CloneDefaultSettings()

-- Sistema de Preferencias (JSON + File API opcional)
local ConfigFolder = "FxXit"
local ConfigFile = "FxXit/preferences.json"
local MemoryConfigJson = nil

local function HasFileAPI()
return typeof(writefile) == "function"
and typeof(readfile) == "function"
and typeof(isfile) == "function"
end

local function SerializeColor3(c)
return {
__type = "Color3",
r = math.floor((c.R * 255) + 0.5),
g = math.floor((c.G * 255) + 0.5),
b = math.floor((c.B * 255) + 0.5)
}
end

local function DeserializeColor3(tbl, fallback)
if type(tbl) == "table" and tbl.__type == "Color3" then
return Color3.fromRGB(
math.clamp(tonumber(tbl.r) or 255, 0, 255),
math.clamp(tonumber(tbl.g) or 255, 0, 255),
math.clamp(tonumber(tbl.b) or 255, 0, 255)
)
end
return fallback
end

local function ExportPreferencesJson()
local payload = {}
for k, v in pairs(DefaultSettings) do
local current = Settings[k]
if typeof(v) == "Color3" then
payload[k] = SerializeColor3(typeof(current) == "Color3" and current or v)
else
payload[k] = current ~= nil and current or v
end
end
return HttpService:JSONEncode(payload)
end

local function ApplyPreferencesTable(tbl)
if type(tbl) ~= "table" then return false end
for k, defaultVal in pairs(DefaultSettings) do
local incoming = tbl[k]
if incoming ~= nil then
if typeof(defaultVal) == "Color3" then
Settings[k] = DeserializeColor3(incoming, CloneColor3(defaultVal))
elseif type(defaultVal) == "boolean" and type(incoming) == "boolean" then
Settings[k] = incoming
elseif type(defaultVal) == "number" and type(incoming) == "number" then
Settings[k] = incoming
elseif type(defaultVal) == "string" and type(incoming) == "string" then
Settings[k] = incoming
end
end
end
return true
end

local function SavePreferences()
local okEncode, encoded = pcall(ExportPreferencesJson)
if not okEncode or not encoded then
warn("[FxXit] Falha ao serializar preferências.")
return false
end

MemoryConfigJson = encoded

if HasFileAPI() then
	if typeof(makefolder) == "function" then
		pcall(makefolder, ConfigFolder)
	end
	local okWrite, err = pcall(writefile, ConfigFile, encoded)
	if not okWrite then
		warn("[FxXit] Falha ao salvar em arquivo:", err)
		return false
	end
end
return true


end

local function LoadPreferences()
local rawJson = nil

if HasFileAPI() then
	local okExists, exists = pcall(isfile, ConfigFile)
	if okExists and exists then
		local okRead, content = pcall(readfile, ConfigFile)
		if okRead and type(content) == "string" and content ~= "" then
			rawJson = content
		end
	end
end

if not rawJson then
	rawJson = MemoryConfigJson
end

if not rawJson then
	return false
end

local okDecode, decoded = pcall(function()
	return HttpService:JSONDecode(rawJson)
end)
if not okDecode or type(decoded) ~= "table" then
	warn("[FxXit] Preferências corrompidas; ignorando.")
	return false
end

return ApplyPreferencesTable(decoded)


end

local function ResetPreferences()
Settings = CloneDefaultSettings()
SavePreferences()
end

-- Carrega preferências salvas antes de iniciar os desenhos/UI
LoadPreferences()

local ESPCache = {}
local FriendCache = {}
local Connections = {}
local Unloaded = false
local SyncThread = nil
local LockedTarget = nil
local IsFiring = false
local FluentWindow = nil

local FOV_COLOR_PRESETS = {
["Amarelo"] = Color3.fromRGB(255, 190, 80),
["Vermelho"] = Color3.fromRGB(255, 70, 70),
["Verde"] = Color3.fromRGB(0, 255, 140),
["Ciano"] = Color3.fromRGB(70, 210, 255),
["Roxo"] = Color3.fromRGB(185, 110, 255),
["Branco"] = Color3.fromRGB(255, 255, 255)
}

local function NewDrawing(className, props)
local ok, obj = pcall(function()
local d = Drawing.new(className)
for k, v in pairs(props or {}) do
d[k] = v
end
return d
end)
return ok and obj or nil
end

local function IsFriend(player)
if not player or player == LocalPlayer then return false end
local cached = FriendCache[player.UserId]
if cached ~= nil then
return cached
end

local ok, result = pcall(function()
	return LocalPlayer:IsFriendsWith(player.UserId)
end)
local isFriend = ok and result == true
FriendCache[player.UserId] = isFriend
return isFriend


end

local function IsSameTeam(player)
if not player or not LocalPlayer then return false end
if LocalPlayer.Team and player.Team then
return LocalPlayer.Team == player.Team
end
if LocalPlayer.TeamColor and player.TeamColor then
return LocalPlayer.TeamColor == player.TeamColor
end
return false
end

-- Crosshair Drawings
local Crosshair = {
OutlineTop = NewDrawing("Line", { Visible = false, Thickness = 3.5, Color = Color3.new(0, 0, 0), ZIndex = 1 }),
OutlineBottom = NewDrawing("Line", { Visible = false, Thickness = 3.5, Color = Color3.new(0, 0, 0), ZIndex = 1 }),
OutlineLeft = NewDrawing("Line", { Visible = false, Thickness = 3.5, Color = Color3.new(0, 0, 0), ZIndex = 1 }),
OutlineRight = NewDrawing("Line", { Visible = false, Thickness = 3.5, Color = Color3.new(0, 0, 0), ZIndex = 1 }),
Top = NewDrawing("Line", { Visible = false, Thickness = 1.5, ZIndex = 2 }),
Bottom = NewDrawing("Line", { Visible = false, Thickness = 1.5, ZIndex = 2 }),
Left = NewDrawing("Line", { Visible = false, Thickness = 1.5, ZIndex = 2 }),
Right = NewDrawing("Line", { Visible = false, Thickness = 1.5, ZIndex = 2 }),
CircleOutline = NewDrawing("Circle", { Visible = false, Filled = false, NumSides = 48, Thickness = 3.5, Color = Color3.new(0, 0, 0), ZIndex = 1 }),
Circle = NewDrawing("Circle", { Visible = false, Filled = false, NumSides = 48, Thickness = 1.5, ZIndex = 2 }),
DotOutline = NewDrawing("Circle", { Visible = false, Filled = true, NumSides = 24, Color = Color3.new(0, 0, 0), ZIndex = 1 }),
Dot = NewDrawing("Circle", { Visible = false, Filled = true, NumSides = 24, ZIndex = 3 })
}

local function HideCrosshair()
for _, obj in pairs(Crosshair) do
if obj then obj.Visible = false end
end
end

local function UpdateCrosshair()
if Unloaded or not Settings.CrosshairEnabled then
HideCrosshair()
return
end
Camera = workspace.CurrentCamera
if not Camera then
HideCrosshair()
return
end

local vp = Camera.ViewportSize
local cx, cy = vp.X * 0.5, vp.Y * 0.5
local style = Settings.CrosshairStyle
local size = Settings.CrosshairSize
local gap = Settings.CrosshairGap
local thick = Settings.CrosshairThickness
local col = Settings.CrosshairColor

local showLines = (style == "Cross" or style == "Cross + Dot")
local showCircle = (style == "Circle" or style == "Circle + Dot")
local showDot = (style == "Dot" or style == "Cross + Dot" or style == "Circle + Dot")

local function SetLine(line, outline, p1, p2)
	if not line then return end
	line.From = p1
	line.To = p2
	line.Color = col
	line.Thickness = thick
	line.Visible = true
	if outline then
		outline.From = p1
		outline.To = p2
		outline.Thickness = thick + 2
		outline.Visible = true
	end
end

if showLines then
	SetLine(Crosshair.Top, Crosshair.OutlineTop, Vector2.new(cx, cy - gap - size), Vector2.new(cx, cy - gap))
	SetLine(Crosshair.Bottom, Crosshair.OutlineBottom, Vector2.new(cx, cy + gap), Vector2.new(cx, cy + gap + size))
	SetLine(Crosshair.Left, Crosshair.OutlineLeft, Vector2.new(cx - gap - size, cy), Vector2.new(cx - gap, cy))
	SetLine(Crosshair.Right, Crosshair.OutlineRight, Vector2.new(cx + gap, cy), Vector2.new(cx + gap + size, cy))
else
	for _, k in ipairs({ "Top", "Bottom", "Left", "Right", "OutlineTop", "OutlineBottom", "OutlineLeft", "OutlineRight" }) do
		if Crosshair[k] then Crosshair[k].Visible = false end
	end
end

if showCircle and Crosshair.Circle then
	Crosshair.Circle.Position = Vector2.new(cx, cy)
	Crosshair.Circle.Radius = Settings.CrosshairCircleRadius
	Crosshair.Circle.Color = col
	Crosshair.Circle.Thickness = thick
	Crosshair.Circle.Visible = true
	if Crosshair.CircleOutline then
		Crosshair.CircleOutline.Position = Vector2.new(cx, cy)
		Crosshair.CircleOutline.Radius = Settings.CrosshairCircleRadius
		Crosshair.CircleOutline.Thickness = thick + 2
		Crosshair.CircleOutline.Visible = true
	end
else
	if Crosshair.Circle then Crosshair.Circle.Visible = false end
	if Crosshair.CircleOutline then Crosshair.CircleOutline.Visible = false end
end

if showDot and Crosshair.Dot then
	local r = Settings.CrosshairDotSize
	Crosshair.Dot.Position = Vector2.new(cx, cy)
	Crosshair.Dot.Radius = r
	Crosshair.Dot.Filled = Settings.CrosshairDotFilled
	Crosshair.Dot.Color = col
	Crosshair.Dot.Thickness = thick
	Crosshair.Dot.Visible = true
	if Crosshair.DotOutline then
		Crosshair.DotOutline.Position = Vector2.new(cx, cy)
		Crosshair.DotOutline.Radius = r + 1.2
		Crosshair.DotOutline.Visible = true
	end
else
	if Crosshair.Dot then Crosshair.Dot.Visible = false end
	if Crosshair.DotOutline then Crosshair.DotOutline.Visible = false end
end


end

-- Circulo de FOV do Aimbot
local FOVCircle = NewDrawing("Circle", {
Visible = false,
Filled = false,
NumSides = 64,
Thickness = Settings.AimbotFOVThickness,
Color = Settings.AimbotFOVColor
})

local function UpdateFOVCircle()
if not FOVCircle then return end
if Unloaded or not Settings.AimbotEnabled or not Settings.AimbotShowFOV then
FOVCircle.Visible = false
return
end
Camera = workspace.CurrentCamera
if not Camera then
FOVCircle.Visible = false
return
end
local vp = Camera.ViewportSize
FOVCircle.Position = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
FOVCircle.Radius = Settings.AimbotFOV
FOVCircle.Thickness = Settings.AimbotFOVThickness
FOVCircle.Color = Settings.AimbotFOVColor
FOVCircle.Visible = true
end

-- Funcoes de Inventario
local function CollectPlayerInventory(player)
local items = {}
if not player then return items end

local char = player.Character
if char then
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then
			table.insert(items, { Name = child.Name, Equipped = true })
		end
	end
end

if not Settings.InventoryShowEquippedOnly and Settings.InventoryIncludeBackpack then
	local ok, backpack = pcall(function()
		return player:FindFirstChildOfClass("Backpack")
	end)
	if ok and backpack then
		pcall(function()
			for _, child in ipairs(backpack:GetChildren()) do
				if child:IsA("Tool") then
					table.insert(items, { Name = child.Name, Equipped = false })
				end
			end
		end)
	end
end

return items


end

-- Skeleton Bones
local R6_BONES = {
{ "Head", "Torso" },
{ "Torso", "Left Arm" },
{ "Torso", "Right Arm" },
{ "Torso", "Left Leg" },
{ "Torso", "Right Leg" }
}

local R15_BONES = {
{ "Head", "UpperTorso" },
{ "UpperTorso", "LowerTorso" },
{ "UpperTorso", "LeftUpperArm" },
{ "LeftUpperArm", "LeftLowerArm" },
{ "LeftLowerArm", "LeftHand" },
{ "UpperTorso", "RightUpperArm" },
{ "RightUpperArm", "RightLowerArm" },
{ "RightLowerArm", "RightHand" },
{ "LowerTorso", "LeftUpperLeg" },
{ "LeftUpperLeg", "LeftLowerLeg" },
{ "LeftLowerLeg", "LeftFoot" },
{ "LowerTorso", "RightUpperLeg" },
{ "RightUpperLeg", "RightLowerLeg" },
{ "RightLowerLeg", "RightFoot" }
}

local function CreateESPData()
local boxLines = {}
for i = 1, 8 do
boxLines[i] = NewDrawing("Line", { Visible = false, ZIndex = 2 })
end

local skeletonLines = {}
for i = 1, 16 do
	skeletonLines[i] = NewDrawing("Line", { Visible = false, ZIndex = 1 })
end

return {
	BoxFill = NewDrawing("Square", { Visible = false, Filled = true, ZIndex = 0 }),
	BoxFull = NewDrawing("Square", { Visible = false, Filled = false, ZIndex = 2 }),
	BoxLines = boxLines,
	HealthBG = NewDrawing("Line", { Visible = false, Color = Color3.new(0, 0, 0), ZIndex = 1 }),
	HealthBar = NewDrawing("Line", { Visible = false, ZIndex = 2 }),
	NameText = NewDrawing("Text", { Visible = false, Center = true, Outline = true, ZIndex = 3 }),
	InfoText = NewDrawing("Text", { Visible = false, Center = true, Outline = true, ZIndex = 3 }),
	InventoryText = NewDrawing("Text", { Visible = false, Center = false, Outline = true, ZIndex = 3 }),
	Tracer = NewDrawing("Line", { Visible = false, ZIndex = 1 }),
	SkeletonLines = skeletonLines
}


end

local function HideBoxOnly(data)
if not data then return end
if data.BoxFill then data.BoxFill.Visible = false end
if data.BoxFull then data.BoxFull.Visible = false end
for _, l in ipairs(data.BoxLines) do l.Visible = false end
end

local function HideESPData(data)
if not data then return end
HideBoxOnly(data)
if data.HealthBG then data.HealthBG.Visible = false end
if data.HealthBar then data.HealthBar.Visible = false end
if data.NameText then data.NameText.Visible = false end
if data.InfoText then data.InfoText.Visible = false end
if data.InventoryText then data.InventoryText.Visible = false end
if data.Tracer then data.Tracer.Visible = false end
for _, l in ipairs(data.SkeletonLines) do l.Visible = false end
end

local function DestroyESPData(data)
if not data then return end
HideESPData(data)
local function Rem(d) if d then pcall(function() d:Remove() end) end end
Rem(data.BoxFill)
Rem(data.BoxFull)
Rem(data.HealthBG)
Rem(data.HealthBar)
Rem(data.NameText)
Rem(data.InfoText)
Rem(data.InventoryText)
Rem(data.Tracer)
for _, l in ipairs(data.BoxLines) do Rem(l) end
for _, l in ipairs(data.SkeletonLines) do Rem(l) end
end

local function CreatePlayerESP(player)
if not player or player == LocalPlayer or ESPCache[player] then return end
ESPCache[player] = CreateESPData()
task.spawn(function()
IsFriend(player)
end)
end

local function RemovePlayerESP(player)
if LockedTarget == player then LockedTarget = nil end
local data = ESPCache[player]
if data then
DestroyESPData(data)
ESPCache[player] = nil
end
end

local function SyncPlayers()
if Unloaded then return end
local active = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
active[plr] = true
if not ESPCache[plr] then
CreatePlayerESP(plr)
end
end
end
for plr in pairs(ESPCache) do
if not active[plr] then
RemovePlayerESP(plr)
end
end
end

local function ComputeCharacterBox(character, root)
local cf, size
local ok = pcall(function()
cf, size = character:GetBoundingBox()
end)

if not ok or not cf or not size or size.Magnitude < 0.1 then
	if not root then return nil end
	cf = root.CFrame
	size = Vector3.new(4, 5.5, 2)
end

local half = size * 0.5
local corners = {
	Vector3.new(-half.X, -half.Y, -half.Z),
	Vector3.new(half.X, -half.Y, -half.Z),
	Vector3.new(-half.X, half.Y, -half.Z),
	Vector3.new(half.X, half.Y, -half.Z),
	Vector3.new(-half.X, -half.Y, half.Z),
	Vector3.new(half.X, -half.Y, half.Z),
	Vector3.new(-half.X, half.Y, half.Z),
	Vector3.new(half.X, half.Y, half.Z)
}

local minX, minY = math.huge, math.huge
local maxX, maxY = -math.huge, -math.huge
local anyVisible = false

for _, c in ipairs(corners) do
	local wp = cf:PointToWorldSpace(c)
	local sp, onScreen = Camera:WorldToViewportPoint(wp)
	if sp.Z > 0 then
		if onScreen then anyVisible = true end
		if sp.X < minX then minX = sp.X end
		if sp.X > maxX then maxX = sp.X end
		if sp.Y < minY then minY = sp.Y end
		if sp.Y > maxY then maxY = sp.Y end
	end
end

if not anyVisible or minX == math.huge then return nil end
return minX, minY, maxX, maxY


end

local function UpdateESP(player)
local data = ESPCache[player]
if not data then return end

if Unloaded or not Settings.ESPEnabled then
	HideESPData(data)
	return
end

if Settings.TeamCheck and IsSameTeam(player) then
	HideESPData(data)
	return
end

if Settings.FriendsCheck and IsFriend(player) then
	HideESPData(data)
	return
end

local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
if not char or not hum or not root or hum.Health <= 0 then
	HideESPData(data)
	return
end

Camera = workspace.CurrentCamera
if not Camera then
	HideESPData(data)
	return
end

local dist = (root.Position - Camera.CFrame.Position).Magnitude
if dist > Settings.MaxDistance then
	HideESPData(data)
	return
end

local minX, minY, maxX, maxY = ComputeCharacterBox(char, root)
if not minX then
	HideESPData(data)
	return
end

local width = math.max(10, maxX - minX)
local height = math.max(16, maxY - minY)

if Settings.BoxEnabled then
	if Settings.BoxFill and data.BoxFill then
		data.BoxFill.Position = Vector2.new(minX, minY)
		data.BoxFill.Size = Vector2.new(width, height)
		data.BoxFill.Color = Settings.BoxFillColor
		data.BoxFill.Transparency = Settings.BoxFillTransparency
		data.BoxFill.Visible = true
	elseif data.BoxFill then
		data.BoxFill.Visible = false
	end

	if Settings.BoxStyle == "Full" and data.BoxFull then
		data.BoxFull.Position = Vector2.new(minX, minY)
		data.BoxFull.Size = Vector2.new(width, height)
		data.BoxFull.Color = Settings.BoxColor
		data.BoxFull.Thickness = Settings.BoxThickness
		data.BoxFull.Visible = true
		for _, l in ipairs(data.BoxLines) do l.Visible = false end
	else
		if data.BoxFull then data.BoxFull.Visible = false end
		local len = math.min(width * 0.25, height * 0.25, 14)
		local lines = data.BoxLines
		local col = Settings.BoxColor
		local th = Settings.BoxThickness

		local segs = {
			{ Vector2.new(minX, minY), Vector2.new(minX + len, minY) },
			{ Vector2.new(minX, minY), Vector2.new(minX, minY + len) },
			{ Vector2.new(maxX, minY), Vector2.new(maxX - len, minY) },
			{ Vector2.new(maxX, minY), Vector2.new(maxX, minY + len) },
			{ Vector2.new(minX, maxY), Vector2.new(minX + len, maxY) },
			{ Vector2.new(minX, maxY), Vector2.new(minX, maxY - len) },
			{ Vector2.new(maxX, maxY), Vector2.new(maxX - len, maxY) },
			{ Vector2.new(maxX, maxY), Vector2.new(maxX, maxY - len) }
		}
		for i = 1, 8 do
			lines[i].From = segs[i][1]
			lines[i].To = segs[i][2]
			lines[i].Color = col
			lines[i].Thickness = th
			lines[i].Visible = true
		end
	end
else
	HideBoxOnly(data)
end

if Settings.HealthBarEnabled and data.HealthBar and data.HealthBG then
	local ratio = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
	local bx = minX - (Settings.HealthBarWidth + 4)
	data.HealthBG.From = Vector2.new(bx, minY - 1)
	data.HealthBG.To = Vector2.new(bx, maxY + 1)
	data.HealthBG.Thickness = Settings.HealthBarWidth + 2
	data.HealthBG.Visible = true

	data.HealthBar.From = Vector2.new(bx, maxY)
	data.HealthBar.To = Vector2.new(bx, maxY - (height * ratio))
	data.HealthBar.Color = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 60)
	data.HealthBar.Thickness = Settings.HealthBarWidth
	data.HealthBar.Visible = true
else
	if data.HealthBG then data.HealthBG.Visible = false end
	if data.HealthBar then data.HealthBar.Visible = false end
end

local centerX = (minX + maxX) * 0.5
if Settings.NameEnabled and data.NameText then
	local tag = IsFriend(player) and " [Amigo]" or ""
	data.NameText.Text = player.DisplayName .. tag
	data.NameText.Size = Settings.TextSize
	data.NameText.Color = Settings.TextColor
	data.NameText.Position = Vector2.new(centerX, minY - Settings.TextSize - 4)
	data.NameText.Visible = true
elseif data.NameText then
	data.NameText.Visible = false
end

if Settings.DistanceEnabled and data.InfoText then
	data.InfoText.Text = string.format("[%dm] %d HP", math.floor(dist), math.floor(hum.Health))
	data.InfoText.Size = math.max(11, Settings.TextSize - 1)
	data.InfoText.Color = Color3.fromRGB(200, 200, 200)
	data.InfoText.Position = Vector2.new(centerX, maxY + 3)
	data.InfoText.Visible = true
elseif data.InfoText then
	data.InfoText.Visible = false
end

if Settings.InventoryOnESP and data.InventoryText then
	local items = CollectPlayerInventory(player)
	if #items > 0 then
		local lines = {}
		local maxItems = math.max(1, Settings.InventoryESPMaxItems)
		for i = 1, math.min(#items, maxItems) do
			local it = items[i]
			table.insert(lines, (it.Equipped and "[E] " or "- ") .. it.Name)
		end
		if #items > maxItems then
			table.insert(lines, string.format("+%d mais...", #items - maxItems))
		end
		data.InventoryText.Text = table.concat(lines, "\n")
		data.InventoryText.Size = math.max(11, Settings.TextSize - 1)
		data.InventoryText.Color = Color3.fromRGB(255, 225, 130)
		data.InventoryText.Position = Vector2.new(maxX + Settings.InventoryESPOffsetX, minY)
		data.InventoryText.Visible = true
	else
		data.InventoryText.Visible = false
	end
elseif data.InventoryText then
	data.InventoryText.Visible = false
end

if Settings.TracersEnabled and data.Tracer then
	local vp = Camera.ViewportSize
	local origin = Vector2.new(vp.X * 0.5, vp.Y)
	if Settings.TracerOrigin == "Center" then
		origin = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	elseif Settings.TracerOrigin == "Top" then
		origin = Vector2.new(vp.X * 0.5, 0)
	end
	data.Tracer.From = origin
	data.Tracer.To = Vector2.new(centerX, maxY)
	data.Tracer.Color = Settings.TracerColor
	data.Tracer.Thickness = Settings.TracerThickness
	data.Tracer.Visible = true
elseif data.Tracer then
	data.Tracer.Visible = false
end

if Settings.SkeletonEnabled then
	local bones = hum.RigType == Enum.HumanoidRigType.R6 and R6_BONES or R15_BONES
	local idx = 0
	for _, pair in ipairs(bones) do
		idx += 1
		local line = data.SkeletonLines[idx]
		if not line then break end
		local pA = char:FindFirstChild(pair[1])
		local pB = char:FindFirstChild(pair[2])
		if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
			local sA, visA = Camera:WorldToViewportPoint(pA.Position)
			local sB, visB = Camera:WorldToViewportPoint(pB.Position)
			if (visA or visB) and sA.Z > 0 and sB.Z > 0 then
				line.From = Vector2.new(sA.X, sA.Y)
				line.To = Vector2.new(sB.X, sB.Y)
				line.Color = Settings.SkeletonColor
				line.Thickness = Settings.SkeletonThickness
				line.Visible = true
			else
				line.Visible = false
			end
		else
			line.Visible = false
		end
	end
	for i = idx + 1, #data.SkeletonLines do
		data.SkeletonLines[i].Visible = false
	end
else
	for _, l in ipairs(data.SkeletonLines) do l.Visible = false end
end


end

-- Aimbot
local function IsPartVisible(part, character)
if not Settings.AimbotVisibilityCheck then return true end
Camera = workspace.CurrentCamera
if not Camera then return false end

local origin = Camera.CFrame.Position
local direction = part.Position - origin

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local filter = {}
if LocalPlayer.Character then table.insert(filter, LocalPlayer.Character) end
if character then table.insert(filter, character) end
params.FilterDescendantsInstances = filter

local result = workspace:Raycast(origin, direction, params)
return result == nil


end

local function GetAimPart(character)
if not character then return nil end
local preferred = character:FindFirstChild(Settings.AimbotTargetPart)
if preferred and preferred:IsA("BasePart") then
return preferred
end
return character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
end

local function IsValidAimTarget(player)
if not player or player == LocalPlayer then return false end

if not Settings.AimbotTargetSameTeam and Settings.AimbotTeamCheck and IsSameTeam(player) then
	return false
end

if Settings.AimbotFriendsCheck and IsFriend(player) then
	return false
end

local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
if not char or not hum or not root or hum.Health <= 0 then
	return false
end

Camera = workspace.CurrentCamera
if not Camera then return false end
local dist = (root.Position - Camera.CFrame.Position).Magnitude
if dist > Settings.AimbotMaxDistance then
	return false
end

local part = GetAimPart(char)
if not part then return false end
return IsPartVisible(part, char), part


end

local function GetBestAimbotTarget()
Camera = workspace.CurrentCamera
if not Camera then return nil, nil end
local vp = Camera.ViewportSize
local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)

if Settings.AimbotStickyTarget and LockedTarget then
	local valid, part = IsValidAimTarget(LockedTarget)
	if valid and part then
		local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
		if onScreen and sp.Z > 0 then
			local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
			if d <= Settings.AimbotFOV * 1.25 then
				return LockedTarget, part
			end
		end
	end
	LockedTarget = nil
end

local bestPlayer, bestPart = nil, nil
local bestDist = Settings.AimbotFOV

for _, plr in ipairs(Players:GetPlayers()) do
	local valid, part = IsValidAimTarget(plr)
	if valid and part then
		local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
		if onScreen and sp.Z > 0 then
			local screenDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
			if screenDist <= bestDist then
				bestDist = screenDist
				bestPlayer = plr
				bestPart = part
			end
		end
	end
end

if Settings.AimbotStickyTarget then
	LockedTarget = bestPlayer
end
return bestPlayer, bestPart


end

local function UpdateAimbot()
if Unloaded or not Settings.AimbotEnabled then
LockedTarget = nil
return
end

local mouseDown = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or IsFiring
if Settings.AimbotOnlyOnFire and not mouseDown then
	LockedTarget = nil
	return
end

local _, part = GetBestAimbotTarget()
if not part then return end

Camera = workspace.CurrentCamera
if not Camera then return end

local camPos = Camera.CFrame.Position
local targetCF = CFrame.lookAt(camPos, part.Position)
local alpha = math.clamp(tonumber(Settings.AimbotSmoothing) or 0.22, 0.02, 1)
Camera.CFrame = Camera.CFrame:Lerp(targetCF, alpha)


end

-- Limpeza geral (Unload Cheat)
local function CleanupAll()
if Unloaded then return end
Unloaded = true
LockedTarget = nil

if SyncThread then
	pcall(function() task.cancel(SyncThread) end)
	SyncThread = nil
end

for _, conn in ipairs(Connections) do
	pcall(function() conn:Disconnect() end)
end
Connections = {}

for plr in pairs(ESPCache) do
	RemovePlayerESP(plr)
end

if FOVCircle then
	FOVCircle.Visible = false
	pcall(function() FOVCircle:Remove() end)
end

HideCrosshair()
for _, obj in pairs(Crosshair) do
	if obj then pcall(function() obj:Remove() end) end
end

if FluentWindow then
	pcall(function() FluentWindow:Destroy() end)
	FluentWindow = nil
end


end

-- Rastreamento de disparo (MouseButton1) e descarregar (End)
table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gp)
if gp or Unloaded then return end
if input.UserInputType == Enum.UserInputType.MouseButton1 then
IsFiring = true
elseif input.KeyCode == Enum.KeyCode.End then
CleanupAll()
end
end))

table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
IsFiring = false
end
end))

-- Inicializacao dos jogadores e eventos
SyncPlayers()
table.insert(Connections, Players.PlayerAdded:Connect(function(plr)
CreatePlayerESP(plr)
table.insert(Connections, plr.CharacterAdded:Connect(function()
if ESPCache[plr] then
HideESPData(ESPCache[plr])
end
end))
end))
table.insert(Connections, Players.PlayerRemoving:Connect(function(plr)
FriendCache[plr.UserId] = nil
RemovePlayerESP(plr)
end))

SyncThread = task.spawn(function()
while not Unloaded do
task.wait(Settings.SyncInterval)
SyncPlayers()
end
end)

table.insert(Connections, RunService.RenderStepped:Connect(function()
if Unloaded then return end
UpdateFOVCircle()
UpdateCrosshair()
UpdateAimbot()
for plr in pairs(ESPCache) do
UpdateESP(plr)
end
end))

-- Interface Fluent (opcional)
local okFluent, Fluent = pcall(function()
return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)

if okFluent and Fluent then
local Window = Fluent:CreateWindow({
Title = "FxXit",
SubTitle = "ESP, Aimbot & Inventory",
TabWidth = 140,
Size = UDim2.fromOffset(560, 430),
Theme = "Dark",
MinimizeKey = Enum.KeyCode.Insert
})
FluentWindow = Window

local Tabs = {
	ESP = Window:AddTab({ Title = "ESP", Icon = "eye" }),
	Aimbot = Window:AddTab({ Title = "Aimbot", Icon = "target" }),
	Crosshair = Window:AddTab({ Title = "Crosshair", Icon = "crosshair" }),
	Inventory = Window:AddTab({ Title = "Inventory", Icon = "backpack" }),
	Config = Window:AddTab({ Title = "Config", Icon = "settings" })
}

do
	local AimSec = Tabs.Aimbot:AddSection("Configurações do Aimbot")
	AimSec:AddToggle("AimbotEnabled", { Title = "Ativar Aimbot", Default = Settings.AimbotEnabled }):OnChanged(function(v) Settings.AimbotEnabled = v end)
	AimSec:AddToggle("AimbotOnlyOnFire", { Title = "Ativar Apenas ao Atirar (M1)", Default = Settings.AimbotOnlyOnFire }):OnChanged(function(v) Settings.AimbotOnlyOnFire = v end)
	AimSec:AddDropdown("AimbotTargetPart", {
		Title = "Parte do Corpo",
		Values = { "Head", "HumanoidRootPart", "UpperTorso" },
		Default = Settings.AimbotTargetPart
	}):OnChanged(function(v) Settings.AimbotTargetPart = v end)
	AimSec:AddSlider("AimbotSmoothing", { Title = "Suavização (x100)", Default = math.floor(Settings.AimbotSmoothing * 100), Min = 5, Max = 100, Rounding = 0 }):OnChanged(function(v) Settings.AimbotSmoothing = v / 100 end)
	AimSec:AddSlider("AimbotFOV", { Title = "Raio FOV (px)", Default = Settings.AimbotFOV, Min = 30, Max = 450, Rounding = 0 }):OnChanged(function(v) Settings.AimbotFOV = v end)
	AimSec:AddToggle("AimbotShowFOV", { Title = "Mostrar Círculo FOV", Default = Settings.AimbotShowFOV }):OnChanged(function(v) Settings.AimbotShowFOV = v end)
	AimSec:AddDropdown("AimbotFOVColorPreset", {
		Title = "Cor do FOV",
		Values = { "Amarelo", "Vermelho", "Verde", "Ciano", "Roxo", "Branco" },
		Default = "Amarelo"
	}):OnChanged(function(v)
		if FOV_COLOR_PRESETS[v] then
			Settings.AimbotFOVColor = FOV_COLOR_PRESETS[v]
		end
	end)
	AimSec:AddSlider("AimbotFOVThickness", { Title = "Espessura do FOV", Default = Settings.AimbotFOVThickness, Min = 1, Max = 5, Rounding = 1 }):OnChanged(function(v) Settings.AimbotFOVThickness = v end)
	AimSec:AddToggle("AimbotTeamCheck", { Title = "Team Check (Ignorar Time)", Default = Settings.AimbotTeamCheck }):OnChanged(function(v) Settings.AimbotTeamCheck = v end)
	AimSec:AddToggle("AimbotTargetSameTeam", { Title = "Puxar no Mesmo Time", Default = Settings.AimbotTargetSameTeam }):OnChanged(function(v) Settings.AimbotTargetSameTeam = v end)
	AimSec:AddToggle("AimbotFriendsCheck", { Title = "Amizade Check (Ignorar Amigos)", Default = Settings.AimbotFriendsCheck }):OnChanged(function(v) Settings.AimbotFriendsCheck = v end)
	AimSec:AddToggle("AimbotVisibilityCheck", { Title = "Checar Visibilidade (Raycast)", Default = Settings.AimbotVisibilityCheck }):OnChanged(function(v) Settings.AimbotVisibilityCheck = v end)
	AimSec:AddToggle("AimbotStickyTarget", { Title = "Travar no Alvo (Sticky)", Default = Settings.AimbotStickyTarget }):OnChanged(function(v) Settings.AimbotStickyTarget = v end)
	AimSec:AddSlider("AimbotMaxDistance", { Title = "Distância Máxima", Default = Settings.AimbotMaxDistance, Min = 100, Max = 2500, Rounding = 0 }):OnChanged(function(v) Settings.AimbotMaxDistance = v end)
end

do
	local EspSec = Tabs.ESP:AddSection("Geral")
	EspSec:AddToggle("ESPEnabled", { Title = "Ativar ESP", Default = Settings.ESPEnabled }):OnChanged(function(v) Settings.ESPEnabled = v end)
	EspSec:AddToggle("TeamCheck", { Title = "Ignorar Time", Default = Settings.TeamCheck }):OnChanged(function(v) Settings.TeamCheck = v end)
	EspSec:AddToggle("FriendsCheck", { Title = "Ignorar Amigos no ESP", Default = Settings.FriendsCheck }):OnChanged(function(v) Settings.FriendsCheck = v end)
	EspSec:AddToggle("BoxEnabled", { Title = "Caixa (Box)", Default = Settings.BoxEnabled }):OnChanged(function(v) Settings.BoxEnabled = v end)
	EspSec:AddDropdown("BoxStyle", { Title = "Estilo da Caixa", Values = { "Corner", "Full" }, Default = Settings.BoxStyle }):OnChanged(function(v) Settings.BoxStyle = v end)
	EspSec:AddDropdown("BoxColorPreset", {
		Title = "Cor da Caixa",
		Values = { "Branco", "Vermelho", "Verde", "Ciano", "Amarelo", "Roxo" },
		Default = "Branco"
	}):OnChanged(function(v)
		if FOV_COLOR_PRESETS[v] then
			Settings.BoxColor = FOV_COLOR_PRESETS[v]
		end
	end)
	EspSec:AddToggle("HealthBarEnabled", { Title = "Barra de Vida", Default = Settings.HealthBarEnabled }):OnChanged(function(v) Settings.HealthBarEnabled = v end)
	EspSec:AddToggle("SkeletonEnabled", { Title = "Skeleton", Default = Settings.SkeletonEnabled }):OnChanged(function(v) Settings.SkeletonEnabled = v end)
	EspSec:AddToggle("TracersEnabled", { Title = "Tracers", Default = Settings.TracersEnabled }):OnChanged(function(v) Settings.TracersEnabled = v end)
end

do
	local CrossSec = Tabs.Crosshair:AddSection("Crosshair")
	CrossSec:AddToggle("CrosshairEnabled", { Title = "Ativar Crosshair", Default = Settings.CrosshairEnabled }):OnChanged(function(v) Settings.CrosshairEnabled = v end)
	CrossSec:AddDropdown("CrosshairStyle", {
		Title = "Estilo",
		Values = { "Cross", "Dot", "Circle", "Cross + Dot", "Circle + Dot" },
		Default = Settings.CrosshairStyle
	}):OnChanged(function(v) Settings.CrosshairStyle = v end)
	CrossSec:AddSlider("CrosshairRadius", { Title = "Raio Círculo", Default = Settings.CrosshairCircleRadius, Min = 4, Max = 40, Rounding = 0 }):OnChanged(function(v) Settings.CrosshairCircleRadius = v end)
	CrossSec:AddSlider("CrosshairSize", { Title = "Tamanho Linhas", Default = Settings.CrosshairSize, Min = 2, Max = 25, Rounding = 0 }):OnChanged(function(v) Settings.CrosshairSize = v end)
	CrossSec:AddSlider("CrosshairGap", { Title = "Abertura", Default = Settings.CrosshairGap, Min = 0, Max = 20, Rounding = 0 }):OnChanged(function(v) Settings.CrosshairGap = v end)
	CrossSec:AddDropdown("CrosshairColorPreset", {
		Title = "Cor do Crosshair",
		Values = { "Verde", "Branco", "Vermelho", "Ciano", "Amarelo", "Roxo" },
		Default = "Verde"
	}):OnChanged(function(v)
		if FOV_COLOR_PRESETS[v] then
			Settings.CrosshairColor = FOV_COLOR_PRESETS[v]
		end
	end)
end

do
	local InvSec = Tabs.Inventory:AddSection("Inventário no ESP")
	InvSec:AddToggle("InventoryOnESP", { Title = "Mostrar Inventário na Lateral do ESP", Default = Settings.InventoryOnESP }):OnChanged(function(v) Settings.InventoryOnESP = v end)
	InvSec:AddToggle("InventoryIncludeBackpack", { Title = "Incluir Backpack", Default = Settings.InventoryIncludeBackpack }):OnChanged(function(v) Settings.InventoryIncludeBackpack = v end)
	InvSec:AddToggle("InventoryShowEquippedOnly", { Title = "Apenas Equipados", Default = Settings.InventoryShowEquippedOnly }):OnChanged(function(v) Settings.InventoryShowEquippedOnly = v end)
	InvSec:AddSlider("InventoryESPMaxItems", { Title = "Máx. Itens na Lateral", Default = Settings.InventoryESPMaxItems, Min = 1, Max = 20, Rounding = 0 }):OnChanged(function(v) Settings.InventoryESPMaxItems = v end)
end

do
	local PrefSec = Tabs.Config:AddSection("Preferências")
	PrefSec:AddButton({
		Title = "Salvar Preferências",
		Callback = function()
			SavePreferences()
		end
	})
	PrefSec:AddButton({
		Title = "Carregar Preferências",
		Callback = function()
			LoadPreferences()
		end
	})
	PrefSec:AddButton({
		Title = "Resetar Padrões",
		Callback = function()
			ResetPreferences()
		end
	})

	local CfgSec = Tabs.Config:AddSection("Sistema")
	CfgSec:AddButton({
		Title = "Sincronizar Jogadores Agora",
		Callback = function()
			SyncPlayers()
		end
	})
	CfgSec:AddButton({
		Title = "Unload Cheat (End)",
		Callback = function()
			CleanupAll()
		end
	})
end


end
