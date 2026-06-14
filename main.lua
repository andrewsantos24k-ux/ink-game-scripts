-- == INK GAME PREMIUM MOD MENU V2 + ANTI-CRASH AVANÇADO ==
-- Pressione INSERT para abrir o menu

local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local CONFIG = {
    MENU_KEY = Enum.KeyCode.Insert,
    KILL_RANGE = 55,
    ANTI_CRASH_INTERVAL = 0.8,
    DEFAULT_SPEED = 16,
    MAX_HUMANOIDS_PER_FRAME = 10
}

local STATE = {
    killAuraEnabled = false,
    godmodeEnabled = false,
    currentSpeed = CONFIG.DEFAULT_SPEED,
    killConn = nil,
    protectionConn = nil,
    menuOpen = false
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "InkGameModMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Name = "MainFrame"
Main.Size = UDim2.new(0, 380, 0, 580)
Main.Position = UDim2.new(0.5, -190, 0.5, -290)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Visible = false
Main.Parent = ScreenGui

local shadow = Instance.new("UICorner")
shadow.CornerRadius = UDim.new(0, 10)
shadow.Parent = Main

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, 0, 0, 70)
Title.BackgroundColor3 = Color3.fromRGB(200, 20, 100)
Title.Text = "🎮 INK GAME PREMIUM v2"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = Title

local Subtitle = Instance.new("TextLabel")
Subtitle.Name = "Subtitle"
Subtitle.Size = UDim2.new(1, 0, 0, 30)
Subtitle.Position = UDim2.new(0, 0, 0, 70)
Subtitle.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
Subtitle.Text = "ANTI-CRASH + FEATURES AVANÇADAS"
Subtitle.TextColor3 = Color3.fromRGB(150, 150, 255)
Subtitle.TextSize = 14
Subtitle.Font = Enum.Font.GothamSemibold
Subtitle.Parent = Main

local ButtonContainer = Instance.new("Frame")
ButtonContainer.Name = "ButtonContainer"
ButtonContainer.Size = UDim2.new(1, 0, 1, -100)
ButtonContainer.Position = UDim2.new(0, 0, 0, 100)
ButtonContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
ButtonContainer.BorderSizePixel = 0
ButtonContainer.ClipsDescendants = true
ButtonContainer.Parent = Main

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ButtonContainer

local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingLeft = UDim.new(0, 10)
UIPadding.PaddingRight = UDim.new(0, 10)
UIPadding.PaddingTop = UDim.new(0, 10)
UIPadding.PaddingBottom = UDim.new(0, 10)
UIPadding.Parent = ButtonContainer

local function safeCall(func)
    return pcall(func)
end

local function createButton(text, callback, isToggle)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 50)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamSemibold
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = ButtonContainer
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    
    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    end)
    
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    end)
    
    btn.MouseButton1Click:Connect(function()
        safeCall(function()
            callback(btn)
        end)
    end)
    
    btn.Text = text
    return btn
end

createButton("🔴 Kill Aura: OFF", function(btn)
    STATE.killAuraEnabled = not STATE.killAuraEnabled
    btn.Text = "🔴 Kill Aura: " .. (STATE.killAuraEnabled and "ON ⚡" or "OFF")
    btn.BackgroundColor3 = STATE.killAuraEnabled and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(40, 40, 55)
    
    if STATE.killAuraEnabled then
        if STATE.killConn then STATE.killConn:Disconnect() end
        
        STATE.killConn = RunService.Heartbeat:Connect(function()
            safeCall(function()
                local char = player.Character
                if not char or not char:FindFirstChild("HumanoidRootPart") then return end
                
                local processed = 0
                for _, v in ipairs(workspace:GetDescendants()) do
                    if processed >= CONFIG.MAX_HUMANOIDS_PER_FRAME then break end
                    
                    local hum = v:FindFirstChild("Humanoid")
                    local root = v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Head")
                    
                    if hum and root and hum.Health > 0 and v ~= char then
                        local dist = (root.Position - char.HumanoidRootPart.Position).Magnitude
                        if dist < CONFIG.KILL_RANGE then
                            hum.Health = 0
                            pcall(function()
                                root.Velocity = Vector3.new(math.random(-40, 40), 140, math.random(-40, 40))
                            end)
                            processed = processed + 1
                        end
                    end
                end
            end)
        end)
    else
        if STATE.killConn then 
            STATE.killConn:Disconnect() 
            STATE.killConn = nil 
        end
    end
end)

createButton("🛡️ Godmode: OFF", function(btn)
    STATE.godmodeEnabled = not STATE.godmodeEnabled
    btn.Text = "🛡️ Godmode: " .. (STATE.godmodeEnabled and "ON ∞" or "OFF")
    btn.BackgroundColor3 = STATE.godmodeEnabled and Color3.fromRGB(50, 200, 100) or Color3.fromRGB(40, 40, 55)
    
    if STATE.godmodeEnabled then
        if STATE.protectionConn then STATE.protectionConn:Disconnect() end
        
        STATE.protectionConn = RunService.Heartbeat:Connect(function()
            safeCall(function()
                if player.Character and player.Character:FindFirstChild("Humanoid") then
                    local hum = player.Character.Humanoid
                    hum.MaxHealth = math.huge
                    hum.Health = math.huge
                end
            end)
        end)
    else
        if STATE.protectionConn then 
            STATE.protectionConn:Disconnect() 
            STATE.protectionConn = nil 
        end
    end
end)

createButton("⚡ Velocidade 120", function()
    STATE.currentSpeed = 120
    safeCall(function()
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = STATE.currentSpeed
        end
    end)
end)

createButton("⚡⚡ Velocidade Ultra 180", function()
    STATE.currentSpeed = 180
    safeCall(function()
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = STATE.currentSpeed
        end
    end)
end)

createButton("🚀 Velocidade Turbo 250", function()
    STATE.currentSpeed = 250
    safeCall(function()
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = STATE.currentSpeed
        end
    end)
end)

createButton("✓ Velocidade Normal", function()
    STATE.currentSpeed = CONFIG.DEFAULT_SPEED
    safeCall(function()
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = STATE.currentSpeed
        end
    end)
end)

createButton("📈 Jump Power Máximo", function()
    safeCall(function()
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.JumpPower = 150
        end
    end)
end)

createButton("👻 Invisibilidade Toggle", function(btn)
    safeCall(function()
        if not player.Character then return end
        local isVisible = player.Character.Humanoid.Health > 0
        for _, part in ipairs(player.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Transparency = isVisible and 1 or 0
            end
        end
    end)
end)

createButton("✈️ Fly Mode", function()
    safeCall(function()
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
        
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bodyVelocity.Parent = player.Character.HumanoidRootPart
        
        local flySpeed = 50
        local connection
        connection = RunService.Heartbeat:Connect(function()
            if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
                connection:Disconnect()
                if bodyVelocity then bodyVelocity:Destroy() end
                return
            end
            
            local direction = Vector3.new(0, 0, 0)
            if UIS:IsKeyDown(Enum.KeyCode.W) then direction = direction + (player.Character.HumanoidRootPart.CFrame.LookVector) end
            if UIS:IsKeyDown(Enum.KeyCode.S) then direction = direction - (player.Character.HumanoidRootPart.CFrame.LookVector) end
            if UIS:IsKeyDown(Enum.KeyCode.A) then direction = direction - (player.Character.HumanoidRootPart.CFrame.RightVector) end
            if UIS:IsKeyDown(Enum.KeyCode.D) then direction = direction + (player.Character.HumanoidRootPart.CFrame.RightVector) end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction - Vector3.new(0, 1, 0) end
            
            bodyVelocity.Velocity = direction.Unit * flySpeed
        end)
        
        wait(30)
        connection:Disconnect()
        bodyVelocity:Destroy()
    end)
end)

createButton("❌ Fechar Menu", function()
    Main.Visible = false
    STATE.menuOpen = false
end)

UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == CONFIG.MENU_KEY then
        Main.Visible = not Main.Visible
        STATE.menuOpen = Main.Visible
    end
end)

player.CharacterAdded:Connect(function(newChar)
    wait(1)
    safeCall(function()
        if newChar:FindFirstChild("Humanoid") then
            newChar.Humanoid.WalkSpeed = STATE.currentSpeed
            if STATE.godmodeEnabled then
                newChar.Humanoid.MaxHealth = math.huge
                newChar.Humanoid.Health = math.huge
            end
        end
    end)
end)

spawn(function()
    while wait(CONFIG.ANTI_CRASH_INTERVAL) do
        safeCall(function()
            local char = player.Character
            if not char or not char:FindFirstChild("Humanoid") then return end
            
            local hum = char.Humanoid
            
            if STATE.godmodeEnabled and hum.Health < math.huge then
                hum.MaxHealth = math.huge
                hum.Health = math.huge
            end
            
            if hum.WalkSpeed ~= STATE.currentSpeed and STATE.currentSpeed > 0 then
                hum.WalkSpeed = STATE.currentSpeed
            end
            
            if #char:GetChildren() > 100 then
                for _, v in ipairs(char:GetChildren()) do
                    if v:IsA("BasePart") and v.Name ~= "Head" and v.Name ~= "Torso" then
                        v:Destroy()
                    end
                end
            end
        end)
    end
end)

player.Humanoid.Died:Connect(function()
    if STATE.killConn then STATE.killConn:Disconnect() end
    if STATE.protectionConn then STATE.protectionConn:Disconnect() end
end)

print("✅ INK GAME PREMIUM v2 CARREGADO COM SUCESSO!")
print("📌 Pressione INSERT para abrir o menu")
print("⚠️ Use responsavelmente - Features anti-crash ativas")
