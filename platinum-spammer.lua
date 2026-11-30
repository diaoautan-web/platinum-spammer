-- PLATINUM SPAMMER | Side-by-Side Admin Commands & Player List + Brainrot-Only Auto Steal Hold + Anti Lag + Auto Giant Potion + ESP + Anti Ragdoll + Speed 24

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.05)
	LocalPlayer = Players.LocalPlayer
end

local function resolveUiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
	if pg then return pg end
	return CoreGui
end

local UiParent = resolveUiParent()

pcall(function()
	for _, c in ipairs({ UiParent, LocalPlayer:FindFirstChildOfClass("PlayerGui"), CoreGui }) do
		if c then
			local old = c:FindFirstChild("PlatinumSpammerGui")
			if old then old:Destroy() end
		end
	end
end)

--// STATE
local State = {
	GuiOpen = true,
	ActiveTab = "Spam",
	SpamActive = false,
	AutoStealHold = true,
	AutoGiantPotion = true,
	AntiLag = true,
	EspPlayers = true,
	EspBaseTimer = true,
	EspBaseAllow = true,
	AntiRagdoll = true,
	SpeedBoost24 = true,
	BypassSpeed = 24,
	SpamDelay = 0.22,
	SelectedPlayer = "ALL",
	SelectedCommand = "ALL",
}

local PanelCommands = {
	";rocket",
	";ragdoll",
	";balloon",
	";inverse",
	";nightvision",
	";jail",
	";control",
	";tiny",
	";jumpscare",
	";morph",
}

--// HELPERS
local function getChar()
	return LocalPlayer.Character
end

local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function getRoot()
	local c = getChar()
	return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChildWhichIsA("BasePart")) or nil
end

--// ANTI RAGDOLL, SPEED BOOST 24 & ANTI LAG
local cleanedObjects = {}
local lastAntiLagTick = 0

local function stepAntiLag()
	if not State.AntiLag then return end
	if os.clock() - lastAntiLagTick < 1.5 then return end
	lastAntiLagTick = os.clock()

	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 100000
	end)

	local char = getChar()
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if not cleanedObjects[obj] and (not char or not obj:IsDescendantOf(char)) then
			if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
				cleanedObjects[obj] = true
				pcall(function() obj.Enabled = false end)
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				cleanedObjects[obj] = true
				pcall(function() obj.Transparency = 1 end)
			end
		end
	end
end

local function stepMovementAndRagdoll()
	local char = getChar()
	local hum = getHum()
	local root = getRoot()
	if not char or not hum or hum.Health <= 0 then return end

	if State.AntiRagdoll then
		pcall(function()
			if hum.PlatformStand then hum.PlatformStand = false end
			if hum.Sit then hum.Sit = false end
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Ragdoll
				or st == Enum.HumanoidStateType.FallingDown
				or st == Enum.HumanoidStateType.Physics
			then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BallSocketConstraint") or d:IsA("HingeConstraint") then
				pcall(function() d.Enabled = false end)
			elseif d:IsA("Motor6D") and not d.Active then
				pcall(function() d.Active = true end)
			end
		end
		if root and root.AssemblyAngularVelocity.Magnitude > 14 then
			pcall(function() root.AssemblyAngularVelocity = Vector3.zero end)
		end
	end

	if State.SpeedBoost24 then
		pcall(function() hum.WalkSpeed = State.BypassSpeed end)
		if root and hum.MoveDirection.Magnitude > 0.05 then
			local dir = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z).Unit * State.BypassSpeed
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.new(dir.X, root.AssemblyLinearVelocity.Y, dir.Z)
			end)
		end
	end
end

--// AUTO STEAL HOLD (BRAINROTS ONLY — NO SHOP / BUY / CRATES)
local heldBrainrotPrompts = {}

local function getPromptPosition(prompt)
	local p = prompt and prompt.Parent
	if not p then return nil end
	if p:IsA("BasePart") then return p.Position end
	if p:IsA("Attachment") then return p.WorldPosition end
	if p:IsA("Model") then
		local prim = p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart")
		return prim and prim.Position
	end
	return nil
end

local function getHierarchyBlob(instanceObj)
	local parts = {}
	local cur = instanceObj
	local depth = 0
	while cur and cur ~= Workspace and depth < 8 do
		table.insert(parts, tostring(cur.Name):lower())
		for attrName, attrVal in pairs(cur:GetAttributes()) do
			table.insert(parts, tostring(attrName):lower() .. "=" .. tostring(attrVal):lower())
		end
		cur = cur.Parent
		depth += 1
	end
	return table.concat(parts, " ")
end

local function isBrainrotPromptOnly(prompt)
	if not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Enabled then
		return false
	end

	local actionText = tostring(prompt.ActionText or ""):lower()
	local objectText = tostring(prompt.ObjectText or ""):lower()
	local promptName = tostring(prompt.Name or ""):lower()
	local blob = actionText .. " " .. objectText .. " " .. promptName .. " " .. getHierarchyBlob(prompt.Parent)

	-- Block shop / buy / merchant / crate / gamepass / upgrade / door-lock prompts
	local blockedTerms = {
		"shop", "store", "vendor", "merchant", "dealer", "buy", "purchase",
		"robux", "gamepass", "pass", "crate", "case", "spin", "roll", "egg",
		"cashier", "register", "upgrade", "sell", "market", "potion", "gear",
		"lock", "unlock", "door"
	}
	for _, bad in ipairs(blockedTerms) do
		if blob:find(bad, 1, true) then
			return false
		end
	end

	-- Require steal / brainrot / stand / slot / base-item context
	local stealTerms = {
		"steal", "brainrot", "grab", "take", "snatch", "yoink", "stand", "pedestal", "slot", "podium"
	}
	for _, good in ipairs(stealTerms) do
		if blob:find(good, 1, true) then
			return true
		end
	end

	-- If action says "Steal" without explicit shop words
	if actionText:find("steal", 1, true) then
		return true
	end

	return false
end

local function releaseBrainrotPrompts()
	for prompt in pairs(heldBrainrotPrompts) do
		pcall(function() prompt:InputHoldEnd() end)
		heldBrainrotPrompts[prompt] = nil
	end
end

local function stepAutoStealHold()
	if not State.AutoStealHold then
		releaseBrainrotPrompts()
		return
	end

	local root = getRoot()
	if not root then
		releaseBrainrotPrompts()
		return
	end

	local activeNow = {}
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if isBrainrotPromptOnly(desc) then
			local pos = getPromptPosition(desc)
			if pos and (pos - root.Position).Magnitude <= (desc.MaxActivationDistance + 3) then
				activeNow[desc] = true
				if not heldBrainrotPrompts[desc] then
					pcall(function() desc:InputHoldBegin() end)
					heldBrainrotPrompts[desc] = os.clock()
				end
			end
		end
	end

	for prompt in pairs(heldBrainrotPrompts) do
		if not activeNow[prompt] or not prompt.Parent or not prompt.Enabled then
			pcall(function() prompt:InputHoldEnd() end)
			heldBrainrotPrompts[prompt] = nil
		end
	end
end

ProximityPromptService.PromptShown:Connect(function(prompt)
	if State.AutoStealHold and isBrainrotPromptOnly(prompt) then
		local root = getRoot()
		local pos = getPromptPosition(prompt)
		if root and pos and (pos - root.Position).Magnitude <= (prompt.MaxActivationDistance + 3) then
			pcall(function() prompt:InputHoldBegin() end)
			heldBrainrotPrompts[prompt] = os.clock()
		end
	end
end)

--// AUTO GIANT POTION ON STEAL
local function isGiantPotionTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local low = tool.Name:lower()
	return low:find("giant") or low:find("potion") or low:find("mega") or low:find("grow")
end

local function isStolenCarryTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	if isGiantPotionTool(tool) then return false end
	local low = tool.Name:lower()
	if low:find("bat") or low:find("club") or low:find("hammer") or low:find("coil") or low:find("radar") or low:find("taser") then
		return false
	end
	return true
end

local lastPotionTick = 0
local potionStatus = "Giant Potion: READY"

local function useGiantPotionNow()
	if not State.AutoGiantPotion then return end
	if os.clock() - lastPotionTick < 0.8 then return end
	lastPotionTick = os.clock()

	local char = getChar()
	local hum = getHum()
	if not char or not hum or hum.Health <= 0 then return end

	local potion = nil
	for _, item in ipairs(char:GetChildren()) do
		if isGiantPotionTool(item) then
			potion = item
			break
		end
	end
	if not potion then
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
		if bp then
			for _, item in ipairs(bp:GetChildren()) do
				if isGiantPotionTool(item) then
					potion = item
					break
				end
			end
		end
	end

	if potion then
		pcall(function()
			if potion.Parent ~= char then hum:EquipTool(potion) end
			task.wait(0.05)
			potion:Activate()
		end)
		potionStatus = "Giant Potion: USED!"
	else
		potionStatus = "Giant Potion: NONE FOUND"
	end
end

local function hookStealWatch(char)
	if not char then return end
	char.ChildAdded:Connect(function(child)
		if State.AutoGiantPotion and child:IsA("Tool") and isStolenCarryTool(child) then
			task.defer(useGiantPotionNow)
		end
	end)
	char.AttributeChanged:Connect(function(attr)
		if not State.AutoGiantPotion then return end
		local low = tostring(attr):lower()
		if low:find("steal") or low:find("carry") or low:find("brainrot") then
			local val = char:GetAttribute(attr)
			if val == true or (type(val) == "string" and val ~= "") then
				task.defer(useGiantPotionNow)
			end
		end
	end)
end

if LocalPlayer.Character then hookStealWatch(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(hookStealWatch)

ProximityPromptService.PromptTriggered:Connect(function(prompt, plrWhoTriggered)
	if plrWhoTriggered == LocalPlayer and State.AutoGiantPotion and isBrainrotPromptOnly(prompt) then
		task.defer(useGiantPotionNow)
	end
end)

--// ESP: PLAYERS (NAME + HIGHLIGHT) & BASE TIMER + ALLOW STATUS (GREEN / RED)
local playerEspCache = {}
local baseEspCache = {}

local function clearPlayerEsp()
	for plr, pack in pairs(playerEspCache) do
		if pack.hl then pcall(function() pack.hl:Destroy() end) end
		if pack.bb then pcall(function() pack.bb:Destroy() end) end
		playerEspCache[plr] = nil
	end
end

local function clearBaseEsp()
	for key, bb in pairs(baseEspCache) do
		if bb then pcall(function() bb:Destroy() end) end
		baseEspCache[key] = nil
	end
end

local function inspectBaseStatus(baseModel)
	local timerStr = nil
	local isAllowed = nil

	for attr, val in pairs(baseModel:GetAttributes()) do
		local low = tostring(attr):lower()
		if low:find("allow") or low:find("friend") or low:find("open") or low:find("unlock") then
			if type(val) == "boolean" then isAllowed = val end
		elseif low:find("lock") then
			if type(val) == "boolean" then isAllowed = not val end
		elseif low:find("time") or low:find("timer") or low:find("cd") then
			if type(val) == "number" and val >= 0 then
				timerStr = string.format("%ds", math.ceil(val))
			end
		end
	end

	for _, desc in ipairs(baseModel:GetDescendants()) do
		if desc:IsA("TextLabel") and desc.Visible and desc.Text ~= "" then
			local txt = desc.Text
			local low = txt:lower()
			if not timerStr and (txt:match("%d+:%d+") or txt:match("%d+s") or low:find("unlock") or low:find("lock")) then
				timerStr = txt
			end
			if isAllowed == nil then
				if low:find("allow") or low:find("unlocked") or low:find("open") then
					isAllowed = true
				elseif low:find("not allow") or low:find("locked") or low:find("closed") or low:find("private") then
					isAllowed = false
				end
			end
		elseif desc:IsA("BoolValue") then
			local low = desc.Name:lower()
			if low:find("allow") or low:find("open") or low:find("unlock") then
				isAllowed = desc.Value
			elseif low:find("lock") then
				isAllowed = not desc.Value
			end
		elseif desc:IsA("NumberValue") or desc:IsA("IntValue") then
			local low = desc.Name:lower()
			if not timerStr and (low:find("time") or low:find("timer")) and desc.Value >= 0 then
				timerStr = string.format("%ds", math.ceil(desc.Value))
			end
		end
	end

	if isAllowed == nil then
		for _, desc in ipairs(baseModel:GetDescendants()) do
			if desc:IsA("BasePart") then
				local low = desc.Name:lower()
				if low:find("door") or low:find("barrier") or low:find("laser") or low:find("shield") then
					isAllowed = (not desc.CanCollide) or (desc.Transparency >= 0.85)
					break
				end
			end
		end
	end

	return timerStr or "N/A", isAllowed
end

local lastEspTick = 0
local function stepEsp()
	if os.clock() - lastEspTick < 0.25 then return end
	lastEspTick = os.clock()

	if State.EspPlayers then
		local seenPlrs = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local root = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChildWhichIsA("BasePart")
				local head = plr.Character:FindFirstChild("Head") or root
				if root and head then
					seenPlrs[plr] = true
					local pack = playerEspCache[plr]
					if not pack then
						pack = {}
						playerEspCache[plr] = pack
					end
					if not pack.hl or not pack.hl.Parent then
						local hl = Instance.new("Highlight")
						hl.Name = "PlatinumPlrHL"
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.FillColor = Color3.fromRGB(165, 95, 255)
						hl.OutlineColor = Color3.fromRGB(235, 210, 255)
						hl.FillTransparency = 0.55
						hl.OutlineTransparency = 0
						hl.Parent = plr.Character
						pack.hl = hl
					end
					if not pack.bb or not pack.bb.Parent then
						local bb = Instance.new("BillboardGui")
						bb.Name = "PlatinumPlrTag"
						bb.Size = UDim2.new(0, 140, 0, 26)
						bb.StudsOffset = Vector3.new(0, 2.8, 0)
						bb.AlwaysOnTop = true
						bb.Adornee = head
						bb.Parent = head

						local lbl = Instance.new("TextLabel", bb)
						lbl.Name = "NameLbl"
						lbl.Size = UDim2.new(1, 0, 1, 0)
						lbl.BackgroundTransparency = 1
						lbl.Font = Enum.Font.GothamBlack
						lbl.TextSize = 11
						lbl.TextStrokeTransparency = 0.25
						lbl.TextColor3 = Color3.fromRGB(245, 235, 255)
						pack.bb = bb
					end
					local myRoot = getRoot()
					local dist = myRoot and math.floor((root.Position - myRoot.Position).Magnitude) or 0
					local lbl = pack.bb:FindFirstChild("NameLbl")
					if lbl then
						lbl.Text = string.format("%s [%dm]", plr.Name, dist)
					end
				end
			end
		end
		for plr, pack in pairs(playerEspCache) do
			if not seenPlrs[plr] then
				if pack.hl then pcall(function() pack.hl:Destroy() end) end
				if pack.bb then pcall(function() pack.bb:Destroy() end) end
				playerEspCache[plr] = nil
			end
		end
	else
		clearPlayerEsp()
	end

	if State.EspBaseTimer or State.EspBaseAllow then
		local seenBases = {}
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("Model") then
				local low = obj.Name:lower()
				if low:find("base") or low:find("plot") or low:find("tycoon") or low:find("house") then
					local anchor = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
					if anchor then
						seenBases[obj] = true
						local bb = baseEspCache[obj]
						if not bb or not bb.Parent then
							bb = Instance.new("BillboardGui")
							bb.Name = "PlatinumBaseESP"
							bb.Size = UDim2.new(0, 165, 0, 42)
							bb.StudsOffset = Vector3.new(0, 8, 0)
							bb.AlwaysOnTop = true
							bb.Adornee = anchor
							bb.Parent = anchor

							local bg = Instance.new("Frame", bb)
							bg.Name = "Card"
							bg.Size = UDim2.new(1, 0, 1, 0)
							bg.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
							bg.BackgroundTransparency = 0.2
							Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 6)
							local st = Instance.new("UIStroke", bg)
							st.Name = "Border"
							st.Thickness = 1.4

							local top = Instance.new("TextLabel", bg)
							top.Name = "TimerLbl"
							top.Size = UDim2.new(1, -6, 0, 18)
							top.Position = UDim2.new(0, 3, 0, 2)
							top.BackgroundTransparency = 1
							top.Font = Enum.Font.GothamBlack
							top.TextSize = 10
							top.TextColor3 = Color3.fromRGB(245, 245, 255)

							local bot = Instance.new("TextLabel", bg)
							bot.Name = "AllowLbl"
							bot.Size = UDim2.new(1, -6, 0, 18)
							bot.Position = UDim2.new(0, 3, 0, 20)
							bot.BackgroundTransparency = 1
							bot.Font = Enum.Font.GothamBlack
							bot.TextSize = 10

							baseEspCache[obj] = bb
						end

						local timerText, allowed = inspectBaseStatus(obj)
						local card = bb:FindFirstChild("Card")
						if card then
							local tLbl = card:FindFirstChild("TimerLbl")
							local aLbl = card:FindFirstChild("AllowLbl")
							local bdr = card:FindFirstChild("Border")

							if tLbl then
								tLbl.Visible = State.EspBaseTimer
								tLbl.Text = string.format("%s | Timer: %s", obj.Name, timerText)
							end
							if aLbl then
								aLbl.Visible = State.EspBaseAllow
								if allowed == true then
									aLbl.Text = "BASE: ALLOW (OPEN)"
									aLbl.TextColor3 = Color3.fromRGB(55, 235, 115)
									if bdr then bdr.Color = Color3.fromRGB(55, 235, 115) end
								else
									aLbl.Text = "BASE: NOT ALLOWED"
									aLbl.TextColor3 = Color3.fromRGB(245, 60, 75)
									if bdr then bdr.Color = Color3.fromRGB(245, 60, 75) end
								end
							end
						end
					end
				end
			end
		end
		for baseObj, bb in pairs(baseEspCache) do
			if not seenBases[baseObj] or not baseObj.Parent then
				if bb then pcall(function() bb:Destroy() end) end
				baseEspCache[baseObj] = nil
			end
		end
	else
		clearBaseEsp()
	end
end

--// ADMIN PANEL SPAM DISPATCHER
local cachedRemotes = {}
local lastRemoteScan = 0

local function getAdminRemotes()
	if os.clock() - lastRemoteScan > 4 then
		lastRemoteScan = os.clock()
		table.clear(cachedRemotes)
		for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
			if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
				local low = obj.Name:lower()
				if low:find("admin") or low:find("cmd") or low:find("command") or low:find("panel") or low:find("mod") or low:find("exec") or low:find("run") then
					table.insert(cachedRemotes, obj)
				end
			end
		end
	end
	return cachedRemotes
end

local function sendChatMessage(msg)
	local sent = false
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local channels = TextChatService:FindFirstChild("TextChannels")
			local general = channels and (channels:FindFirstChild("RBXGeneral") or channels:FindFirstChildWhichIsA("TextChannel"))
			if general and typeof(general.SendAsync) == "function" then
				general:SendAsync(msg)
				sent = true
			end
		end
	end)
	if not sent then
		pcall(function()
			local sayReq = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
			local sayRemote = sayReq and sayReq:FindFirstChild("SayMessageRequest")
			if sayRemote and sayRemote:IsA("RemoteEvent") then
				sayRemote:FireServer(msg, "All")
			end
		end)
	end
end

local function sendCommandToPlayer(cmd, targetName)
	local line = string.format("%s %s", cmd, targetName)
	sendChatMessage(line)
	for _, rem in ipairs(getAdminRemotes()) do
		if rem:IsA("RemoteEvent") then
			pcall(function() rem:FireServer(cmd, targetName) end)
			pcall(function() rem:FireServer(line) end)
		elseif rem:IsA("RemoteFunction") then
			pcall(function() rem:InvokeServer(cmd, targetName) end)
			pcall(function() rem:InvokeServer(line) end)
		end
	end
end

local function fireCommand(cmd)
	sendCommandToPlayer(cmd, State.SelectedPlayer)
end

--// 3D UI & DRAG
local function make3D(frame, radius, accentColor)
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, radius or 8)

	local shadow = Instance.new("Frame")
	shadow.Size = UDim2.new(1, 4, 1, 5)
	shadow.Position = UDim2.new(0, -2, 0, 3)
	shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	shadow.BackgroundTransparency = 0.45
	shadow.BorderSizePixel = 0
	shadow.ZIndex = math.max(0, frame.ZIndex - 1)
	shadow.Parent = frame
	Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, (radius or 8) + 2)

	local rim = Instance.new("Frame")
	rim.Size = UDim2.new(1, -12, 0, 1)
	rim.Position = UDim2.new(0, 6, 0, 1)
	rim.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	rim.BackgroundTransparency = 0.72
	rim.BorderSizePixel = 0
	rim.ZIndex = frame.ZIndex + 2
	rim.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.3
	stroke.Color = accentColor or Color3.fromRGB(165, 110, 255)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = frame
	return stroke
end

local function makeDraggable(handle, target)
	local activeInput, startPos, startTarget = nil, nil, nil
	handle.InputBegan:Connect(function(inp)
		if not activeInput and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) then
			activeInput = inp
			startPos = inp.Position
			startTarget = target.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if activeInput and inp == activeInput and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType.MouseMovement) then
			local d = inp.Position - startPos
			target.Position = UDim2.new(startTarget.X.Scale, startTarget.X.Offset + d.X, startTarget.Y.Scale, startTarget.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if activeInput and inp == activeInput then activeInput = nil end
	end)
end

--// GUI ROOT
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PlatinumSpammerGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = UiParent

local AccentMain = Color3.fromRGB(158, 92, 255)
local AccentDeep = Color3.fromRGB(62, 34, 108)
local BgMain = Color3.fromRGB(12, 11, 18)
local PanelMain = Color3.fromRGB(24, 22, 36)

-- Reopen Pill
local ReopenBtn = Instance.new("TextButton", ScreenGui)
ReopenBtn.Size = UDim2.new(0, 134, 0, 28)
ReopenBtn.Position = UDim2.new(0, 14, 0.5, -14)
ReopenBtn.BackgroundColor3 = PanelMain
ReopenBtn.TextColor3 = Color3.fromRGB(245, 242, 255)
ReopenBtn.Font = Enum.Font.GothamBlack
ReopenBtn.TextSize = 9
ReopenBtn.Text = "PLATINUM SPAMMER"
ReopenBtn.Visible = not State.GuiOpen
ReopenBtn.ZIndex = 15
make3D(ReopenBtn, 9, AccentMain)
makeDraggable(ReopenBtn, ReopenBtn)

-- Main Window
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 294, 0, 358)
MainFrame.Position = UDim2.new(0, 12, 0.5, -179)
MainFrame.BackgroundColor3 = BgMain
MainFrame.Active = true
MainFrame.Visible = State.GuiOpen
MainFrame.ZIndex = 10
make3D(MainFrame, 12, AccentMain)

-- Header
local Header = Instance.new("Frame", MainFrame)
Header.Size = UDim2.new(1, -10, 0, 32)
Header.Position = UDim2.new(0, 5, 0, 5)
Header.BackgroundColor3 = PanelMain
Header.BorderSizePixel = 0
Header.ZIndex = 12
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 9)
makeDraggable(Header, MainFrame)

local TitleLbl = Instance.new("TextLabel", Header)
TitleLbl.Size = UDim2.new(1, -56, 1, 0)
TitleLbl.Position = UDim2.new(0, 9, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextSize = 10
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextColor3 = Color3.fromRGB(248, 246, 255)
TitleLbl.Text = "Platinum spammer"
TitleLbl.ZIndex = 13

local MinBtn = Instance.new("TextButton", Header)
MinBtn.Size = UDim2.new(0, 20, 0, 20)
MinBtn.Position = UDim2.new(1, -46, 0.5, -10)
MinBtn.BackgroundColor3 = AccentDeep
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.TextSize = 11
MinBtn.Text = "—"
MinBtn.ZIndex = 13
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size = UDim2.new(0, 20, 0, 20)
CloseBtn.Position = UDim2.new(1, -23, 0.5, -10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(165, 36, 64)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.TextSize = 10
CloseBtn.Text = "X"
CloseBtn.ZIndex = 13
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local function setGuiVisible(open)
	State.GuiOpen = open
	MainFrame.Visible = open
	ReopenBtn.Visible = not open
end

MinBtn.MouseButton1Click:Connect(function() setGuiVisible(false) end)
CloseBtn.MouseButton1Click:Connect(function() setGuiVisible(false) end)
ReopenBtn.MouseButton1Click:Connect(function() setGuiVisible(true) end)

-- Tabs: SPAM | ESP | MOVE
local TabBar = Instance.new("Frame", MainFrame)
TabBar.Size = UDim2.new(1, -12, 0, 24)
TabBar.Position = UDim2.new(0, 6, 0, 42)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 12

local tabLayout = Instance.new("UIListLayout", TabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)

local pages = {}
local tabBtns = {}
local tabStrokes = {}

local function makePage(name)
	local p = Instance.new("Frame", MainFrame)
	p.Size = UDim2.new(1, -12, 1, -74)
	p.Position = UDim2.new(0, 6, 0, 70)
	p.BackgroundTransparency = 1
	p.Visible = (State.ActiveTab == name)
	p.ZIndex = 12
	pages[name] = p
	return p
end

local spamPage = makePage("Spam")
local espPage = makePage("ESP")
local movePage = makePage("Move")

local refreshFns = {}
local function refreshAll()
	for _, fn in ipairs(refreshFns) do fn() end
end

local function selectTab(name)
	State.ActiveTab = name
	for k, p in pairs(pages) do p.Visible = (k == name) end
	refreshAll()
end

for _, tabName in ipairs({ "Spam", "ESP", "Move" }) do
	local tb = Instance.new("TextButton", TabBar)
	tb.Size = UDim2.new(1/3, -3, 1, 0)
	tb.Font = Enum.Font.GothamBlack
	tb.TextSize = 8
	tb.Text = string.upper(tabName)
	tb.ZIndex = 13
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
	local st = Instance.new("UIStroke", tb)
	st.Thickness = 1
	tabBtns[tabName] = tb
	tabStrokes[tabName] = st
	tb.MouseButton1Click:Connect(function() selectTab(tabName) end)
end

table.insert(refreshFns, function()
	for k, tb in pairs(tabBtns) do
		local active = (State.ActiveTab == k)
		tb.BackgroundColor3 = active and AccentDeep or PanelMain
		tb.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 160, 185)
		tabStrokes[k].Color = active and AccentMain or Color3.fromRGB(48, 42, 72)
	end
end)

--// SPAM TAB: SIDE-BY-SIDE ADMIN COMMANDS (LEFT) & PLAYER LIST (RIGHT) + TOP CONTROLS
local TopSpamControls = Instance.new("Frame", spamPage)
TopSpamControls.Size = UDim2.new(1, 0, 0, 56)
TopSpamControls.BackgroundTransparency = 1
TopSpamControls.ZIndex = 13

local SpamLoopBtn = Instance.new("TextButton", TopSpamControls)
SpamLoopBtn.Size = UDim2.new(0.5, -2, 0, 25)
SpamLoopBtn.Position = UDim2.new(0, 0, 0, 0)
SpamLoopBtn.Font = Enum.Font.GothamBlack
SpamLoopBtn.TextSize = 8
SpamLoopBtn.ZIndex = 14
Instance.new("UICorner", SpamLoopBtn).CornerRadius = UDim.new(0, 6)
local spamLoopStroke = Instance.new("UIStroke", SpamLoopBtn)
spamLoopStroke.Thickness = 1

local GiantPotionBtn = Instance.new("TextButton", TopSpamControls)
GiantPotionBtn.Size = UDim2.new(0.5, -2, 0, 25)
GiantPotionBtn.Position = UDim2.new(0.5, 2, 0, 0)
GiantPotionBtn.Font = Enum.Font.GothamBlack
GiantPotionBtn.TextSize = 8
GiantPotionBtn.ZIndex = 14
Instance.new("UICorner", GiantPotionBtn).CornerRadius = UDim.new(0, 6)
local potionStroke = Instance.new("UIStroke", GiantPotionBtn)
potionStroke.Thickness = 1

local SelectedInfoLbl = Instance.new("TextLabel", TopSpamControls)
SelectedInfoLbl.Size = UDim2.new(1, 0, 0, 25)
SelectedInfoLbl.Position = UDim2.new(0, 0, 0, 29)
SelectedInfoLbl.BackgroundColor3 = PanelMain
SelectedInfoLbl.TextColor3 = Color3.fromRGB(230, 215, 255)
SelectedInfoLbl.Font = Enum.Font.GothamBlack
SelectedInfoLbl.TextSize = 8
SelectedInfoLbl.ZIndex = 14
Instance.new("UICorner", SelectedInfoLbl).CornerRadius = UDim.new(0, 6)

SpamLoopBtn.MouseButton1Click:Connect(function()
	State.SpamActive = not State.SpamActive
	refreshAll()
end)

GiantPotionBtn.MouseButton1Click:Connect(function()
	State.AutoGiantPotion = not State.AutoGiantPotion
	refreshAll()
end)

table.insert(refreshFns, function()
	SpamLoopBtn.BackgroundColor3 = State.SpamActive and AccentDeep or PanelMain
	SpamLoopBtn.TextColor3 = State.SpamActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 160, 185)
	spamLoopStroke.Color = State.SpamActive and AccentMain or Color3.fromRGB(48, 42, 72)
	SpamLoopBtn.Text = State.SpamActive and "SPAM LOOP: ON" or "SPAM LOOP: OFF"

	GiantPotionBtn.BackgroundColor3 = State.AutoGiantPotion and AccentDeep or PanelMain
	GiantPotionBtn.TextColor3 = State.AutoGiantPotion and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 160, 185)
	potionStroke.Color = State.AutoGiantPotion and AccentMain or Color3.fromRGB(48, 42, 72)
	GiantPotionBtn.Text = State.AutoGiantPotion and "AUTO GIANT POT: ON" or "AUTO GIANT POT: OFF"

	SelectedInfoLbl.Text = string.format("TARGET: %s | CMD: %s", State.SelectedPlayer, State.SelectedCommand)
end)

-- Left Column: Admin Panel Commands
local CmdCol = Instance.new("ScrollingFrame", spamPage)
CmdCol.Size = UDim2.new(0.54, -3, 1, -62)
CmdCol.Position = UDim2.new(0, 0, 0, 62)
CmdCol.BackgroundColor3 = PanelMain
CmdCol.ScrollBarThickness = 2
CmdCol.CanvasSize = UDim2.new(0, 0, 0, 0)
CmdCol.ZIndex = 13
Instance.new("UICorner", CmdCol).CornerRadius = UDim.new(0, 7)

local cmdLayout = Instance.new("UIListLayout", CmdCol)
cmdLayout.Padding = UDim.new(0, 4)
local cmdPad = Instance.new("UIPadding", CmdCol)
cmdPad.PaddingTop = UDim.new(0, 4)
cmdPad.PaddingLeft = UDim.new(0, 4)
cmdPad.PaddingRight = UDim.new(0, 4)
cmdLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	CmdCol.CanvasSize = UDim2.new(0, 0, 0, cmdLayout.AbsoluteContentSize.Y + 8)
end)

-- Right Column: Player List right next to the Admin Spammer
local PlrCol = Instance.new("ScrollingFrame", spamPage)
PlrCol.Size = UDim2.new(0.46, -3, 1, -62)
PlrCol.Position = UDim2.new(0.54, 3, 0, 62)
PlrCol.BackgroundColor3 = PanelMain
PlrCol.ScrollBarThickness = 2
PlrCol.CanvasSize = UDim2.new(0, 0, 0, 0)
PlrCol.ZIndex = 13
Instance.new("UICorner", PlrCol).CornerRadius = UDim.new(0, 7)

local plrLayout = Instance.new("UIListLayout", PlrCol)
plrLayout.Padding = UDim.new(0, 4)
local plrPad = Instance.new("UIPadding", PlrCol)
plrPad.PaddingTop = UDim.new(0, 4)
plrPad.PaddingLeft = UDim.new(0, 4)
plrPad.PaddingRight = UDim.new(0, 4)
plrLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	PlrCol.CanvasSize = UDim2.new(0, 0, 0, plrLayout.AbsoluteContentSize.Y + 8)
end)

local function buildCmdList()
	for _, ch in ipairs(CmdCol:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end

	local allCmdBtn = Instance.new("TextButton", CmdCol)
	allCmdBtn.Size = UDim2.new(1, 0, 0, 23)
	allCmdBtn.Font = Enum.Font.GothamBlack
	allCmdBtn.TextSize = 8
	allCmdBtn.Text = (State.SelectedCommand == "ALL") and "[*] ALL CMDS" or "ALL CMDS"
	allCmdBtn.BackgroundColor3 = (State.SelectedCommand == "ALL") and AccentDeep or BgMain
	allCmdBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	allCmdBtn.ZIndex = 14
	Instance.new("UICorner", allCmdBtn).CornerRadius = UDim.new(0, 5)
	allCmdBtn.MouseButton1Click:Connect(function()
		State.SelectedCommand = "ALL"
		buildCmdList()
		refreshAll()
	end)

	for _, cmd in ipairs(PanelCommands) do
		local cb = Instance.new("TextButton", CmdCol)
		cb.Size = UDim2.new(1, 0, 0, 23)
		cb.Font = Enum.Font.GothamBold
		cb.TextSize = 8
		local isSel = (State.SelectedCommand == cmd)
		cb.Text = isSel and ("[>] " .. cmd) or cmd
		cb.BackgroundColor3 = isSel and AccentDeep or BgMain
		cb.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 198, 228)
		cb.ZIndex = 14
		Instance.new("UICorner", cb).CornerRadius = UDim.new(0, 5)
		cb.MouseButton1Click:Connect(function()
			State.SelectedCommand = cmd
			fireCommand(cmd)
			buildCmdList()
			refreshAll()
		end)
	end
end

local function buildPlayerList()
	for _, ch in ipairs(PlrCol:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end

	local names = { "ALL" }
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			table.insert(names, plr.Name)
		end
	end

	for _, nameStr in ipairs(names) do
		local pb = Instance.new("TextButton", PlrCol)
		pb.Size = UDim2.new(1, 0, 0, 23)
		pb.Font = Enum.Font.GothamBold
		pb.TextSize = 8
		local sel = (State.SelectedPlayer == nameStr)
		pb.Text = sel and ("[>] " .. nameStr) or nameStr
		pb.BackgroundColor3 = sel and AccentDeep or BgMain
		pb.TextColor3 = sel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 198, 228)
		pb.ZIndex = 14
		Instance.new("UICorner", pb).CornerRadius = UDim.new(0, 5)
		pb.MouseButton1Click:Connect(function()
			State.SelectedPlayer = nameStr
			buildPlayerList()
			refreshAll()
		end)
	end
end

Players.PlayerAdded:Connect(buildPlayerList)
Players.PlayerRemoving:Connect(function(remPlr)
	if State.SelectedPlayer == remPlr.Name then
		State.SelectedPlayer = "ALL"
	end
	buildPlayerList()
	refreshAll()
end)

buildCmdList()
buildPlayerList()

--// ESP TAB & MOVE TAB
local function addTabToggle(parent, order, label, getter, setter)
	local b = Instance.new("TextButton", parent)
	b.LayoutOrder = order
	b.Size = UDim2.new(1, 0, 0, 28)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 8
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.ZIndex = 13
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

	local pad = Instance.new("UIPadding", b)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)

	local st = Instance.new("UIStroke", b)
	st.Thickness = 1

	local badge = Instance.new("TextLabel", b)
	badge.Size = UDim2.new(0, 34, 0, 15)
	badge.Position = UDim2.new(1, -34, 0.5, -7.5)
	badge.Font = Enum.Font.GothamBlack
	badge.TextSize = 7
	badge.ZIndex = 14
	Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 5)

	table.insert(refreshFns, function()
		local on = getter()
		b.BackgroundColor3 = on and AccentDeep or PanelMain
		b.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 160, 185)
		st.Color = on and AccentMain or Color3.fromRGB(48, 42, 72)
		b.Text = label
		badge.BackgroundColor3 = on and AccentMain or BgMain
		badge.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 145, 170)
		badge.Text = on and "ON" or "OFF"
	end)

	b.MouseButton1Click:Connect(function()
		setter(not getter())
		refreshAll()
	end)
end

local espList = Instance.new("UIListLayout", espPage)
espList.Padding = UDim.new(0, 5)
addTabToggle(espPage, 1, "ESP Players (Name + Highlight)", function() return State.EspPlayers end, function(v)
	State.EspPlayers = v
	if not v then clearPlayerEsp() end
end)
addTabToggle(espPage, 2, "ESP Base Timer", function() return State.EspBaseTimer end, function(v)
	State.EspBaseTimer = v
	if not v and not State.EspBaseAllow then clearBaseEsp() end
end)
addTabToggle(espPage, 3, "ESP Base Allow (Green/Red)", function() return State.EspBaseAllow end, function(v)
	State.EspBaseAllow = v
	if not v and not State.EspBaseTimer then clearBaseEsp() end
end)

local moveList = Instance.new("UIListLayout", movePage)
moveList.Padding = UDim.new(0, 5)
addTabToggle(movePage, 1, "Auto Steal Hold (Brainrots Only)", function() return State.AutoStealHold end, function(v)
	State.AutoStealHold = v
	if not v then releaseBrainrotPrompts() end
end)
addTabToggle(movePage, 2, "Anti Lag", function() return State.AntiLag end, function(v)
	State.AntiLag = v
	table.clear(cleanedObjects)
end)
addTabToggle(movePage, 3, "Anti Ragdoll", function() return State.AntiRagdoll end, function(v) State.AntiRagdoll = v end)
addTabToggle(movePage, 4, "Speed Boost (24)", function() return State.SpeedBoost24 end, function(v) State.SpeedBoost24 = v end)

refreshAll()

--// MAIN LOOP
local cmdIdx = 1
local lastSpamTick = 0
RunService.Heartbeat:Connect(function()
	stepAntiLag()
	stepMovementAndRagdoll()
	stepAutoStealHold()
	stepEsp()

	if State.SpamActive and (os.clock() - lastSpamTick) >= State.SpamDelay then
		lastSpamTick = os.clock()
		if State.SelectedCommand ~= "ALL" then
			fireCommand(State.SelectedCommand)
		else
			local cmd = PanelCommands[cmdIdx]
			cmdIdx = (cmdIdx % #PanelCommands) + 1
			fireCommand(cmd)
		end
	end
end)
