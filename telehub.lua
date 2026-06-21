local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- HÀM HỖ TRỢ KÉO THẢ GUI (DRAGGABLE MULTI-TOUCH)
-- ==========================================
local function makeDraggable(guiObject, dragHandle)
	local dragging, dragInput, dragStart, startPos
	dragHandle = dragHandle or guiObject
	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = guiObject.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			guiObject.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

-- ==========================================
-- 1. THIẾT KẾ GIAO DIỆN SIÊU CẤP (UI CYBER)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DtexPremiumTeleport"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- NÚT MỞ MENU (Có thể kéo thả)
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 110, 0, 42)
openBtn.Position = UDim2.new(0, 30, 0.4, 0)
openBtn.Text = "OPEN MENU"
openBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
openBtn.TextColor3 = Color3.fromRGB(0, 215, 255)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 13
openBtn.Parent = screenGui
makeDraggable(openBtn)

Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 9)
local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Color = Color3.fromRGB(0, 170, 255)
openStroke.Thickness = 1.5

-- KHUNG MENU CHÍNH
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 0, 0, 0) -- Khởi tạo bằng 0 để chạy hiệu ứng Pop
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)
local frameStroke = Instance.new("UIStroke", mainFrame)
frameStroke.Thickness = 2.5

-- Tạo hiệu ứng màu Gradient cho viền Menu thanh lịch hơn
local strokeGradient = Instance.new("UIGradient", frameStroke)
strokeGradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 170, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 0, 255))
}

-- TIÊU ĐỀ MENU (Dùng làm thanh kéo thả Frame)
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 45)
titleLabel.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
titleLabel.Text = "dtex Teleport"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 17
titleLabel.Active = true
titleLabel.Parent = mainFrame
makeDraggable(mainFrame, titleLabel) -- Giữ tiêu đề để kéo menu

Instance.new("UICorner", titleLabel).CornerRadius = UDim.new(0, 14)

-- NÚT CÔNG TẮC TELEPORT (TOGGLE)
local teleBtn = Instance.new("TextButton")
teleBtn.Size = UDim2.new(0.86, 0, 0, 48)
teleBtn.Position = UDim2.new(0.07, 0, 0.55, 0)
teleBtn.Text = "SYSTEM: OFF"
teleBtn.BackgroundColor3 = Color3.fromRGB(235, 60, 60)
teleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
teleBtn.Font = Enum.Font.GothamBold
teleBtn.TextSize = 14
teleBtn.Parent = mainFrame

Instance.new("UICorner", teleBtn).CornerRadius = UDim.new(0, 10)
local teleStroke = Instance.new("UIStroke", teleBtn)
teleStroke.Color = Color3.fromRGB(255, 255, 255)
teleStroke.Thickness = 1
teleStroke.Transparency = 0.7

-- ==========================================
-- 2. ANIMATION & HIỆU ỨNG HOVER
-- ==========================================
local isMenuOpen = false
local menuSize = UDim2.new(0, 260, 0, 140)

openBtn.MouseButton1Click:Connect(function()
	isMenuOpen = not isMenuOpen
	local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	
	if isMenuOpen then
		openBtn.Text = "CLOSE MENU"
		TweenService:Create(mainFrame, tweenInfo, {Size = menuSize}):Play()
	else
		openBtn.Text = "OPEN MENU"
		TweenService:Create(mainFrame, tweenInfo, {Size = UDim2.new(0, 0, 0, 0)}):Play()
	end
end)

local function applyHover(btn, normColor, hoverColor)
	btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = hoverColor}):Play() end)
	btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = normColor}):Play() end)
end
applyHover(openBtn, Color3.fromRGB(20, 20, 25), Color3.fromRGB(35, 35, 45))

-- ==========================================
-- 3. LOGIC GHOST DI CHUYỂN & ĐÓNG BĂNG XÁC CŨ
-- ==========================================
local isTeleportOn = false
local ghostChar = nil
local loopConn = nil

teleBtn.MouseButton1Click:Connect(function()
	local char = player.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then return end
	
	local root = char.HumanoidRootPart
	local humanoid = char:FindFirstChild("Humanoid")
	
	isTeleportOn = not isTeleportOn
	
	if isTeleportOn then
		-- [BẬT CHẾ ĐỘ]
		teleBtn.Text = "SYSTEM: ACTIVE"
		teleBtn.BackgroundColor3 = Color3.fromRGB(45, 200, 100)
		
		-- 1. Đóng băng hoàn toàn xác cũ (Xác cũ đứng yên tuyệt đối)
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		root.Anchored = true 
		
		-- Vô hiệu hóa script Animate gốc trên xác cũ để nó không thực hiện động tác chạy tại chỗ
		local animateScript = char:FindFirstChild("Animate")
		if animateScript then animateScript.Disabled = true end
		
		-- 2. Tạo Ghost
		char.Archivable = true
		ghostChar = char:Clone()
		char.Archivable = false
		
		-- Kích hoạt lại cử động chạy nhảy cho Ghost
		local ghostAnimate = ghostChar:FindFirstChild("Animate")
		if ghostAnimate then ghostAnimate.Disabled = false end
		
		-- ẨN TÊN KHỎI ĐẦU GHOST (Xóa Display Name / Health Bar)
		local ghostHumanoid = ghostChar:FindFirstChild("Humanoid")
		if ghostHumanoid then
			ghostHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		
		-- Làm mờ ngoại hình Ghost
		for _, part in pairs(ghostChar:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Transparency = 0.4
				part.CanCollide = false
			end
		end
		
		-- Tháo ghim cho Ghost tự do chạy
		if ghostChar:FindFirstChild("HumanoidRootPart") then
			ghostChar.HumanoidRootPart.Anchored = false
		end
		
		ghostChar.Parent = workspace
		workspace.CurrentCamera.CameraSubject = ghostHumanoid
		
		-- Đồng bộ phím di chuyển cho Ghost
		loopConn = RunService.RenderStepped:Connect(function()
			if ghostChar and ghostHumanoid and humanoid then
				ghostHumanoid:Move(humanoid.MoveDirection, true)
				-- Đồng bộ trạng thái nhảy của Ghost khi bạn ấn Space
				ghostHumanoid.Jump = UserInputService:IsKeyDown(Enum.KeyCode.Space)
			end
		end)
	else
		-- [TẮT CHẾ ĐỘ - BIẾN HÌNH]
		teleBtn.Text = "SYSTEM: OFF"
		teleBtn.BackgroundColor3 = Color3.fromRGB(235, 60, 60)
		
		-- Đưa xác thật tới vị trí Ghost
		if ghostChar and ghostChar:FindFirstChild("HumanoidRootPart") then
			root.CFrame = ghostChar.HumanoidRootPart.CFrame
		end
		
		-- Giải phóng xác thật
		root.Anchored = false
		humanoid.WalkSpeed = 16
		humanoid.JumpPower = 50
		
		local animateScript = char:FindFirstChild("Animate")
		if animateScript then animateScript.Disabled = false end
		
		-- Trả camera, xóa Ghost
		if loopConn then loopConn:Disconnect() end
		if ghostChar then ghostChar:Destroy() end
		ghostChar = nil
		
		workspace.CurrentCamera.CameraSubject = humanoid
	end
end)
