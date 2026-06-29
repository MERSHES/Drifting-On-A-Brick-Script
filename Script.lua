local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

print("Controller script started")

-- SMART DETECTION: Automatically looks for a model named after YOU
local brickModel = workspace:FindFirstChild(player.Name .. "farm3") 

-- FALLBACK DETECTION: If it can't find it by your name, it looks for any farm brick in the workspace
if not brickModel then
    for _, child in ipairs(workspace:GetChildren()) do
        if string.match(child.Name, "farm") or string.match(child.Name, "brick") then
            brickModel = child
            break
        end
    end
end

local mainPart = nil
if brickModel then
	for _, obj in ipairs(brickModel:GetDescendants()) do
		if obj:IsA("BasePart") then
			mainPart = obj
			break
		end
	end
end

if not mainPart then
	warn("No valid model found. GUI will still work, movement disabled.")
end

local gui = Instance.new("ScreenGui")
gui.Name = "Cobel Scripts GUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 240)
frame.Position = UDim2.new(0.3, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "Cobel Scripts: Movement"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.Parent = frame

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.9, 0, 0, 35)
speedBox.Position = UDim2.new(0.05, 0, 0.25, 0)
speedBox.Text = "50"
speedBox.BackgroundColor3 = Color3.fromRGB(60,60,60)
speedBox.TextColor3 = Color3.new(1,1,1)
speedBox.Parent = frame

local manualBtn = Instance.new("TextButton")
manualBtn.Size = UDim2.new(0.9, 0, 0, 40)
manualBtn.Position = UDim2.new(0.05, 0, 0.45, 0)
manualBtn.Text = "Manual: OFF"
manualBtn.BackgroundColor3 = Color3.fromRGB(70,120,220)
manualBtn.TextColor3 = Color3.new(1,1,1)
manualBtn.Parent = frame

local autoBtn = Instance.new("TextButton")
autoBtn.Size = UDim2.new(0.9, 0, 0, 40)
autoBtn.Position = UDim2.new(0.05, 0, 0.65, 0)
autoBtn.Text = "Auto Play: OFF"
autoBtn.BackgroundColor3 = Color3.fromRGB(70,120,220)
autoBtn.TextColor3 = Color3.new(1,1,1)
autoBtn.Parent = frame

local keys = {W=false,A=false,S=false,D=false}

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.W then keys.W = true end
	if input.KeyCode == Enum.KeyCode.A then keys.A = true end
	if input.KeyCode == Enum.KeyCode.S then keys.S = true end
	if input.KeyCode == Enum.KeyCode.D then keys.D = true end
end)

UserInputService.InputEnded:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.W then keys.W = false end
	if input.KeyCode == Enum.KeyCode.A then keys.A = false end
	if input.KeyCode == Enum.KeyCode.S then keys.S = false end
	if input.KeyCode == Enum.KeyCode.D then keys.D = false end
end)

local manual = false
local auto = false
local velocity = Vector3.zero

manualBtn.MouseButton1Click:Connect(function()
	manual = not manual
	manualBtn.Text = "Manual: " .. (manual and "ON" or "OFF")
	if manual then
		auto = false
		autoBtn.Text = "Auto Play: OFF"
	end
end)

autoBtn.MouseButton1Click:Connect(function()
	auto = not auto
	autoBtn.Text = "Auto Play: " .. (auto and "ON" or "OFF")
	if auto then
		manual = false
		manualBtn.Text = "Manual: OFF"
	end
end)

local attachment, lv

if mainPart then
	attachment = Instance.new("Attachment")
	attachment.Parent = mainPart

	lv = Instance.new("LinearVelocity")
	lv.Attachment0 = attachment
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = mainPart
end

RunService.Heartbeat:Connect(function()
	local speed = math.clamp(tonumber(speedBox.Text) or 0, 0, 500)
	local move = Vector3.zero

	if mainPart and lv then
		if auto then
			move = mainPart.CFrame.LookVector * speed
		elseif manual then
			local cam = camera.CFrame

			local forward = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z)
			local right = Vector3.new(cam.RightVector.X, 0, cam.RightVector.Z)

			if forward.Magnitude > 0 then forward = forward.Unit end
			if right.Magnitude > 0 then right = right.Unit end

			if keys.W then move += forward end
			if keys.S then move -= forward end
			if keys.D then move += right end
			if keys.A then move -= right end
		end

		if move.Magnitude > 0 then
			move = move.Unit * speed
		end

		velocity = velocity:Lerp(move, 0.2)

		lv.VectorVelocity = Vector3.new(velocity.X, 0, velocity.Z)
	end
end)
