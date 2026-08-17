local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

if CoreGui:FindFirstChild("ReworkAbilityMenu") then
    CoreGui.ReworkAbilityMenu:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ReworkAbilityMenu"
ScreenGui.Parent = CoreGui

local ToggleMenuBtn = Instance.new("TextButton")
ToggleMenuBtn.Name = "ToggleMenuBtn"
ToggleMenuBtn.Size = UDim2.new(0, 45, 0, 45)
ToggleMenuBtn.Position = UDim2.new(0, 20, 0.5, -35)
ToggleMenuBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ToggleMenuBtn.Text = "Logo"
ToggleMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleMenuBtn.TextSize, ToggleMenuBtn.Font = 12, Enum.Font.GothamBold
ToggleMenuBtn.Draggable = true
ToggleMenuBtn.Active = true
ToggleMenuBtn.Parent = ScreenGui

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(1, 0)
LogoCorner.Parent = ToggleMenuBtn

-- Khung chứa chính (đã mở rộng để vừa các nút mới bên phải menu cũ)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 255, 0, 75)
MainFrame.Position = UDim2.new(0, 75, 0.5, -37)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 180, 0, 28)
Title.BackgroundTransparency = 1
Title.Text = "Rework Ability"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local ToggleSwingAoeBtn = Instance.new("TextButton")
ToggleSwingAoeBtn.Name = "ToggleSwingAoeBtn"
ToggleSwingAoeBtn.Size = UDim2.new(0, 162, 0, 32)
ToggleSwingAoeBtn.Position = UDim2.new(0, 9, 0, 32)
ToggleSwingAoeBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
ToggleSwingAoeBtn.Text = "Swing Slam (<=50% HP): ON"
ToggleSwingAoeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleSwingAoeBtn.TextSize = 10
ToggleSwingAoeBtn.Font = Enum.Font.GothamBold
ToggleSwingAoeBtn.Parent = MainFrame

local ToggleSwingCorner = Instance.new("UICorner")
ToggleSwingCorner.CornerRadius = UDim.new(0, 6)
ToggleSwingCorner.Parent = ToggleSwingAoeBtn

-- Hàm tạo 3 button phụ nằm bên phải menu chính theo đúng vị trí yêu cầu
local function createSubButton(name, position, text, color)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0, 22, 0, 22)
    btn.Position = position
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 9
    btn.Font = Enum.Font.GothamBold
    btn.Parent = MainFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = btn
    return btn
end

local Btn1 = createSubButton("Btn1", UDim2.new(0, 180, 0, 4), "1", Color3.fromRGB(40, 40, 40))
local Btn2 = createSubButton("Btn2", UDim2.new(0, 206, 0, 4), "2", Color3.fromRGB(0, 120, 200))
local Btn3 = createSubButton("Btn3", UDim2.new(0, 232, 0, 4), "3", Color3.fromRGB(200, 50, 50))

local menuVisible = true
ToggleMenuBtn.MouseButton1Click:Connect(function()
    menuVisible = not menuVisible
    MainFrame.Visible = menuVisible
    ToggleMenuBtn.BackgroundColor3 = menuVisible and Color3.fromRGB(40, 40, 40) or Color3.fromRGB(80, 40, 40)
end)

local swingAoeEnabled = true
ToggleSwingAoeBtn.MouseButton1Click:Connect(function()
    swingAoeEnabled = not swingAoeEnabled
    ToggleSwingAoeBtn.BackgroundColor3 = swingAoeEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(200, 50, 50)
    ToggleSwingAoeBtn.Text = swingAoeEnabled and "Swing Slam (<=50% HP): ON" : "Swing Slam (<=50% HP): OFF"
end)

local isSwinging = false
local isTeapotThrowing = false

local SWING_ANIM_ID = "99881191150215"
local LOW_HP_SWING_ID = "74660250225424"
local TEAPOT_ANIM_ID = "126991906303498"
local EMOTE_ID = "85864587896777"

local cd1 = false
local cd2 = false

local function playCustomAnimation(animator, targetId, speedMultiplier)
    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://" .. targetId
    local track = animator:LoadAnimation(anim)
    track:Play()
    track:AdjustSpeed(speedMultiplier or 1.0)
    return track
end

local function isValidTarget(obj)
    if not obj:IsA("Model") then return false end
    local objName = string.lower(obj.Name)

    if objName == "lil cesus" then return false end

    local player = Players:GetPlayerFromCharacter(obj)
    if player then
        if player.Team and string.find(string.lower(player.Team.Name), "blue") then
            return false
        end
        local lowerName = string.lower(player.Name)
        if lowerName == "livefraudreac" or lowerName == "skibidibattle" or string.find(lowerName, "blue") then
            return false
        end
    end
    
    if string.find(objName, "blue") or objName == "livefraudreac" or objName == "skibidibattle" then
        return false
    end

    if not (string.find(objName, "battler") or string.find(objName, "zombie") or string.find(objName, "boss")) then
        return false
    end

    return true
end

task.spawn(function()
    while true do
        task.wait(1)
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                local name = string.lower(obj.Name)
                if name ~= "lil cesus" and (string.find(name, "boss") or string.find(name, "battler")) and name ~= "zombie" then
                    if not string.find(name, "blue") and obj.Name ~= "livefraudreac" and obj.Name ~= "skibidibattle" then
                        obj.Name = "zombie"
                    end
                end
            end
        end
    end
end)

-- 1. BUTTON 1: Bị đẩy lại (Cooldown 3.5s)
Btn1.MouseButton1Click:Connect(function()
    if cd1 then return end
    cd1 = true
    Btn1.BackgroundColor3 = Color3.fromRGB(100, 100, 100)

    local character = LocalPlayer.Character
    if character then
        local RootPart = character:FindFirstChild("HumanoidRootPart")
        if RootPart then
            local pushBack = Instance.new("LinearVelocity")
            local attachment = Instance.new("Attachment", RootPart)
            pushBack.Attachment0 = attachment
            pushBack.MaxForce = 999999
            pushBack.VectorVelocity = -RootPart.CFrame.LookVector * 50 + Vector3.new(0, 15, 0)
            pushBack.Parent = RootPart
            
            task.wait(0.2)
            if pushBack then pushBack:Destroy() end
            if attachment then attachment:Destroy() end
        end
    end

    task.wait(3.5)
    cd1 = false
    Btn1.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
end)

-- 2. BUTTON 2: Nhảy emote và TP đến NPC gần nhất (Cooldown 15s)
Btn2.MouseButton1Click:Connect(function()
    if cd2 then return end
    cd2 = true
    Btn2.BackgroundColor3 = Color3.fromRGB(100, 100, 100)

    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local RootPart = character:FindFirstChild("HumanoidRootPart")
        
        if humanoid and RootPart then
            local animator = humanoid:FindFirstChildOfClass("Animator")
            if animator then
                pcall(function()
                    local anim = Instance.new("Animation")
                    anim.AnimationId = "rbxassetid://" .. EMOTE_ID
                    local track = animator:LoadAnimation(anim)
                    track:Play()
                end)
            end

            local nearestTarget = nil
            local shortestDist = math.huge

            for _, obj in ipairs(Workspace:GetDescendants()) do
                if isValidTarget(obj) then
                    local enemyRoot = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
                    if enemyRoot then
                        local dist = (enemyRoot.Position - RootPart.Position).Magnitude
                        if dist < shortestDist then
                            shortestDist = dist
                            nearestTarget = enemyRoot
                        end
                    end
                end
            end

            if nearestTarget then
                RootPart.CFrame = nearestTarget.CFrame + Vector3.new(0, 3, 3)
            end
        end
    end

    task.wait(15)
    cd2 = false
    Btn2.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
end)

-- 3. BUTTON 3: Reset nhân vật
Btn3.MouseButton1Click:Connect(function()
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Health = 0
        end
    end
end)

local function setupAnimationListener(character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid then return end
    local animator = humanoid:WaitForChild("Animator", 5)
    if not animator then return end

    animator.AnimationPlayed:Connect(function(track)
        local anim = track.Animation
        if anim then
            local currentId = anim.AnimationId
            local healthPercent = (humanoid.Health / humanoid.MaxHealth) * 100
            local isLowHp = healthPercent <= 50

            -- 1. XỬ LÝ KHI MÁU <= 50% (SWING SLAM)
            if isLowHp and (string.find(currentId, SWING_ANIM_ID) or string.find(currentId, LOW_HP_SWING_ID)) and swingAoeEnabled then
                if not isSwinging then
                    isSwinging = true
                    track:Stop(0)

                    playCustomAnimation(animator, LOW_HP_SWING_ID, 2.2)

                    local RootPart = character:FindFirstChild("HumanoidRootPart")
                    if RootPart then
                        local draggingForce = Instance.new("LinearVelocity")
                        draggingForce.MaxForce = 5000
                        draggingForce.VectorVelocity = Vector3.new(0, 0, 0)
                        draggingForce.Attachment0 = Instance.new("Attachment", RootPart)
                        draggingForce.Parent = RootPart

                        for _, obj in ipairs(Workspace:GetDescendants()) do
                            if isValidTarget(obj) then
                                local enemyRoot = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
                                if enemyRoot then
                                    local distance = (enemyRoot.Position - RootPart.Position).Magnitude
                                    if distance <= 45 then
                                        local pullVel = Instance.new("LinearVelocity")
                                        local att = Instance.new("Attachment", enemyRoot)
                                        pullVel.Attachment0 = att
                                        pullVel.MaxForce = 30000
                                        pullVel.VectorVelocity = (RootPart.Position - enemyRoot.Position).Unit * 25
                                        pullVel.Parent = enemyRoot
                                        task.delay(0.5, function()
                                            if pullVel then pullVel:Destroy() end
                                            if att then att:Destroy() end
                                        end)
                                    end
                                end
                            end
                        end

                        task.delay(2.28, function()
                            if draggingForce then draggingForce:Destroy() end
                            
                            if not RootPart or not RootPart.Parent then 
                                isSwinging = false 
                                return 
                            end

                            local flyUp = Instance.new("LinearVelocity")
                            local attachment = Instance.new("Attachment", RootPart)
                            flyUp.Attachment0 = attachment
                            flyUp.MaxForce = 999999
                            flyUp.VectorVelocity = Vector3.new(0, 75, 0)
                            flyUp.Parent = RootPart

                            task.delay(0.25, function()
                                if flyUp then flyUp:Destroy() end
                                
                                local slamDown = Instance.new("LinearVelocity")
                                slamDown.Attachment0 = attachment
                                slamDown.MaxForce = 999999
                                slamDown.VectorVelocity = Vector3.new(0, -120, 0)
                                slamDown.Parent = RootPart

                                task.wait(0.15)
                                if slamDown then slamDown:Destroy() end
                                if attachment then attachment:Destroy() end

                                task.delay(0.57, function()
                                    if RootPart and RootPart.Parent then
                                        local explosionPos = RootPart.Position
                                        
                                        local explosion = Instance.new("Explosion")
                                        explosion.Position = explosionPos
                                        explosion.BlastRadius = 35
                                        explosion.BlastPressure = 0
                                        explosion.Parent = Workspace

                                        local missingPercent = math.clamp(50 - healthPercent, 0, 50)
                                        local calculatedDamage = 50 + (missingPercent * 50)

                                        for _, obj in ipairs(Workspace:GetDescendants()) do
                                            if isValidTarget(obj) then
                                                local enemyHumanoid = obj:FindFirstChildOfClass("Humanoid")
                                                local enemyRoot = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
                                                if enemyHumanoid and enemyRoot then
                                                    local distance = (enemyRoot.Position - explosionPos).Magnitude
                                                    if distance <= 35 then
                                                        pcall(function()
                                                            enemyHumanoid:TakeDamage(calculatedDamage)
                                                            if enemyHumanoid.Health <= calculatedDamage then
                                                                enemyHumanoid.Health = 0
                                                                enemyHumanoid:ChangeState(Enum.HumanoidStateType.Dead)
                                                            end
                                                        end)
                                                    end
                                                end
                                            end
                                        end
                                    end
                                    isSwinging = false
                                end)
                            end)
                        end)
                    else
                        isSwinging = false
                    end
                end

            -- 2. XỬ LÝ KHI MÁU > 50% (SWING THƯỜNG)
            elseif not isLowHp and string.find(currentId, SWING_ANIM_ID) then
                if not isSwinging then
                    isSwinging = true
                    playCustomAnimation(animator, SWING_ANIM_ID, 1.0)

                    local RootPart = character:FindFirstChild("HumanoidRootPart")
                    if RootPart then
                        local draggingForce = Instance.new("LinearVelocity")
                        draggingForce.MaxForce = 5000
                        draggingForce.VectorVelocity = Vector3.new(0, 0, 0)
                        draggingForce.Attachment0 = Instance.new("Attachment", RootPart)
                        draggingForce.Parent = RootPart

                        task.delay(3.5, function()
                            if isSwinging and RootPart and RootPart.Parent then
                                local pushBack = Instance.new("LinearVelocity")
                                pushBack.MaxForce = 999999
                                pushBack.VectorVelocity = -RootPart.CFrame.LookVector * 50 + Vector3.new(0, 15, 0)
                                pushBack.Attachment0 = draggingForce.Attachment0
                                pushBack.Parent = RootPart
                                
                                task.wait(0.2)
                                if pushBack then pushBack:Destroy() end
                            end
                            
                            if draggingForce then draggingForce:Destroy() end
                            isSwinging = false
                        end)
                    else
                        isSwinging = false
                    end
                end

            -- 3. XỬ LÝ TEAPOT THROW
            elseif string.find(currentId, TEAPOT_ANIM_ID) then
                if isTeapotThrowing then return end
                isTeapotThrowing = true

                local RootPart = character:FindFirstChild("HumanoidRootPart")
                if not RootPart then isTeapotThrowing = false return end

                local pushBack = Instance.new("LinearVelocity")
                local attachment = Instance.new("Attachment", RootPart)
                pushBack.Attachment0 = attachment
                pushBack.MaxForce = 999999
                pushBack.VectorVelocity = Vector3.new(-RootPart.CFrame.LookVector.X * 45, 0, -RootPart.CFrame.LookVector.Z * 45)
                pushBack.Parent = RootPart
                
                task.wait(0.2)
                if pushBack then pushBack:Destroy() end
                if attachment then attachment:Destroy() end

                track.Stopped:Connect(function()
                    local tpVelocity = Instance.new("LinearVelocity")
                    local tpAttachment = Instance.new("Attachment", RootPart)
                    tpVelocity.Attachment0 = tpAttachment
                    tpVelocity.MaxForce = 50000
                    tpVelocity.Parent = RootPart

                    local runConn
                    local elapsedTime = 0
                    local duration = 3.5

                    runConn = RunService.RenderStepped:Connect(function(dt)
                        elapsedTime = elapsedTime + dt
                        if elapsedTime <= duration then
                            if character and RootPart and humanoid and humanoid.MoveDirection.Magnitude > 0 then
                                local moveDir = humanoid.MoveDirection
                                tpVelocity.VectorVelocity = Vector3.new(moveDir.X * 12, tpVelocity.VectorVelocity.Y, moveDir.Z * 12)
                            else
                                tpVelocity.VectorVelocity = Vector3.new(0, 0, 0)
                            end
                        else
                            if runConn then runConn:Disconnect() end
                            if tpVelocity then tpVelocity:Destroy() end
                            if tpAttachment then tpAttachment:Destroy() end
                            
                            if RootPart and RootPart.Parent then
                                local explosionPos = RootPart.Position
                                
                                local explosion = Instance.new("Explosion")
                                explosion.Position = explosionPos
                                explosion.BlastRadius = 35
                                explosion.BlastPressure = 0
                                explosion.Parent = Workspace

                                local missingPercent = math.clamp(50 - healthPercent, 0, 50)
                                local calculatedDamage = 50 + (missingPercent * 50)

                                for _, obj in ipairs(Workspace:GetDescendants()) do
                                    if isValidTarget(obj) then
                                        local enemyHumanoid = obj:FindFirstChildOfClass("Humanoid")
                                        local enemyRoot = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
                                        if enemyHumanoid and enemyRoot then
                                            local distance = (enemyRoot.Position - explosionPos).Magnitude
                                            if distance <= 35 then
                                                pcall(function()
                                                    enemyHumanoid:TakeDamage(calculatedDamage)
                                                    if enemyHumanoid.Health <= calculatedDamage then
                                                        enemyHumanoid.Health = 0
                                                        enemyHumanoid:ChangeState(Enum.HumanoidStateType.Dead)
                                                    end
                                                end)
                                            end
                                        end
                                    end
                                end
                            end

                            isTeapotThrowing = false
                        end
                    end)
                end)
            end
        end
    end)
end

if LocalPlayer.Character then
    setupAnimationListener(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(setupAnimationListener)
