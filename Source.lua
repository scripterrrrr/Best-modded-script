-- Сервисы
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

-- Локальный игрок
local player = Players.LocalPlayer

-- Переменные
local savedCFrame = nil
local isTweening = false 
local currentTween = nil 
local isDashing = false 

-- --- СОЗДАНИЕ ИНТЕРФЕЙСА (GUI) ---
local screenGui = Instance.new("ScreenGui", player.PlayerGui)
screenGui.ResetOnSpawn = false

-- Кнопка для СОХРАНЕНИЯ позиции
local setPositionButton = Instance.new("TextButton", screenGui)
setPositionButton.Name = "SetPositionButton"
setPositionButton.Text = "Set Target Position"
setPositionButton.Size = UDim2.new(0, 150, 0, 40)
setPositionButton.Position = UDim2.new(0.5, -235, 0.8, 0)
setPositionButton.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
setPositionButton.TextColor3 = Color3.fromRGB(255, 255, 255)
setPositionButton.Font = Enum.Font.SourceSansBold

-- Кнопка для ПЕРЕМЕЩЕНИЯ (с возможностью отмены)
local tweenButton = Instance.new("TextButton", screenGui)
tweenButton.Name = "TweenButton"
tweenButton.Text = "Tween to Target"
tweenButton.Size = UDim2.new(0, 150, 0, 40)
tweenButton.Position = UDim2.new(0.5, -75, 0.8, 0)
tweenButton.BackgroundColor3 = Color3.fromRGB(85, 170, 255)
tweenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
tweenButton.Font = Enum.Font.SourceSansBold

-- Кнопка для РЫВКА ("Laser Bypass")
local laserBypassButton = Instance.new("TextButton", screenGui)
laserBypassButton.Name = "LaserBypassButton"
laserBypassButton.Text = "Laser Bypass"
laserBypassButton.Size = UDim2.new(0, 150, 0, 40)
laserBypassButton.Position = UDim2.new(0.5, 85, 0.8, 0)
laserBypassButton.BackgroundColor3 = Color3.fromRGB(80, 200, 120)
laserBypassButton.TextColor3 = Color3.fromRGB(255, 255, 255)
laserBypassButton.Font = Enum.Font.SourceSansBold

-- ЭЛЕМЕНТ ДЛЯ ВИЗУАЛЬНОГО ЭФФЕКТА "LASER BYPASSING"
local bypassStatusLabel = Instance.new("TextLabel", screenGui)
bypassStatusLabel.Name = "BypassStatusLabel"
bypassStatusLabel.Size = UDim2.new(1, 0, 1, 0)
bypassStatusLabel.Position = UDim2.new(0, 0, 0, 0)
bypassStatusLabel.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
bypassStatusLabel.BackgroundTransparency = 0
bypassStatusLabel.Text = "LASER BYPASSING"
bypassStatusLabel.Font = Enum.Font.SourceSansBold
bypassStatusLabel.TextScaled = true
bypassStatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
bypassStatusLabel.TextStrokeTransparency = 0
bypassStatusLabel.Visible = false

-- --- ЛОГИКА КНОПОК ---
setPositionButton.MouseButton1Click:Connect(function()
 local character = player.Character
 if character and character:FindFirstChild("HumanoidRootPart") then
 savedCFrame = character.HumanoidRootPart.CFrame
 setPositionButton.Text = "Position Saved!"
 task.wait(1.5)
 setPositionButton.Text = "Set Target Position"
 end
end)

tweenButton.MouseButton1Click:Connect(function()
 local character = player.Character
 local humanoid = character and character:FindFirstChildOfClass("Humanoid")

 if isTweening and currentTween then
 currentTween:Cancel()
 if humanoid then humanoid.PlatformStand = false end
 isTweening = false
 currentTween = nil
 tweenButton.Text = "Tween to Target"
 tweenButton.BackgroundColor3 = Color3.fromRGB(85, 170, 255)
 return 
 end

 if savedCFrame and not isTweening and humanoid and humanoid.Health > 0 then
 isTweening = true
 local humanoidRootPart = character.HumanoidRootPart
 local duration = (humanoidRootPart.Position - savedCFrame.Position).Magnitude / 40

 currentTween = TweenService:Create(humanoidRootPart, TweenInfo.new(duration), {CFrame = savedCFrame})

 humanoid.PlatformStand = true
 tweenButton.Text = "Cancel Tweening..."
 tweenButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50) 
 currentTween:Play()
 currentTween.Completed:Wait() 

 if humanoid then humanoid.PlatformStand = false end 
 isTweening = false
 currentTween = nil
 tweenButton.Text = "Tween to Target"
 tweenButton.BackgroundColor3 = Color3.fromRGB(85, 170, 255)
 else
 tweenButton.Text = "Set position first!"
 task.wait(1.5)
 tweenButton.Text = "Tween to Target"
 end
end)

laserBypassButton.MouseButton1Click:Connect(function()
 local character = player.Character
 if not isDashing and character and character:FindFirstChild("HumanoidRootPart") then
 isDashing = true

 local hrp = character.HumanoidRootPart
 local dashDistance = 2.5 
 local targetCFrame = hrp.CFrame * CFrame.new(0, 0, -dashDistance)

 local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad)
 local tween = TweenService:Create(hrp, tweenInfo, {CFrame = targetCFrame})

 bypassStatusLabel.Visible = true
 tween:Play()
 tween.Completed:Wait()
 bypassStatusLabel.Visible = false

 isDashing = false
 end
end)
