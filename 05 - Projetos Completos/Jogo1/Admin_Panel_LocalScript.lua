--[[
    LOCALSCRIPT PARA PAINEL ADMIN
    ============================
    
    Este script deve ser colocado DENTRO do ScreenGui do painel admin
    como um LocalScript
]]--

-- Serviços
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

-- Configurações
local ADMIN_GROUP_ID = 1110542092
local ADMIN_RANKS = {255, 254, 253}
local flyEnabled = false
local FLY_SPEED = 50

-- Referências do GUI
local gui = script.Parent
local adminFrame = gui.Admin
local commandsFrame = adminFrame.Commands.ScrollingFrame

-- Função para verificar se jogador é admin
local function isPlayerAdmin()
    local player = Players.LocalPlayer
    if not player then return false end
    
    local success, result = pcall(function()
        return player:GetRankInGroup(ADMIN_GROUP_ID)
    end)
    
    if not success then return false end
    
    for _, rank in pairs(ADMIN_RANKS) do
        if result >= rank then
            return true
        end
    end
    
    return false
end

-- Função para criar lista de players
local function createPlayerListGUI(actionType)
    if not isPlayerAdmin() then return end
    
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    local listGui = Instance.new("ScreenGui")
    listGui.Name = "PlayerListGUI"
    listGui.Parent = playerGui
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 400, 0, 500)
    mainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
    mainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = listGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 0, 50)
    title.Position = UDim2.new(0, 20, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "Selecionar Player - " .. actionType
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = mainFrame
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 10)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.Parent = mainFrame
    
    closeBtn.MouseButton1Click:Connect(function()
        listGui:Destroy()
    end)
    
    local scrollingFrame = Instance.new("ScrollingFrame")
    scrollingFrame.Size = UDim2.new(1, -40, 1, -70)
    scrollingFrame.Position = UDim2.new(0, 20, 0, 65)
    scrollingFrame.BackgroundTransparency = 1
    scrollingFrame.BorderSizePixel = 0
    scrollingFrame.ScrollBarThickness = 5
    scrollingFrame.Parent = mainFrame
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 5)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scrollingFrame
    
    local playerCount = 0
    for _, targetPlayer in pairs(Players:GetPlayers()) do
        playerCount = playerCount + 1
        
        local playerFrame = Instance.new("Frame")
        playerFrame.Size = UDim2.new(1, 0, 0, 60)
        playerFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        playerFrame.BorderSizePixel = 0
        playerFrame.Parent = scrollingFrame
        
        local playerCorner = Instance.new("UICorner")
        playerCorner.CornerRadius = UDim.new(0, 8)
        playerCorner.Parent = playerFrame
        
        local avatar = Instance.new("ImageLabel")
        avatar.Size = UDim2.new(0, 50, 0, 50)
        avatar.Position = UDim2.new(0, 5, 0, 5)
        avatar.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
        avatar.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. targetPlayer.UserId .. "&width=180&height=180&format=png"
        avatar.BorderSizePixel = 0
        avatar.Parent = playerFrame
        
        local avatarCorner = Instance.new("UICorner")
        avatarCorner.CornerRadius = UDim.new(0, 8)
        avatarCorner.Parent = avatar
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -65, 1, 0)
        nameLabel.Position = UDim2.new(0, 60, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = targetPlayer.Name
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextScaled = true
        nameLabel.Font = Enum.Font.SourceSansBold
        nameLabel.Parent = playerFrame
        
        local selectBtn = Instance.new("TextButton")
        selectBtn.Size = UDim2.new(0, 80, 0, 50)
        selectBtn.Position = UDim2.new(1, -85, 0, 5)
        selectBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
        selectBtn.Text = "Selecionar"
        selectBtn.TextColor3 = Color3.new(1, 1, 1)
        selectBtn.TextScaled = true
        selectBtn.Font = Enum.Font.SourceSansBold
        selectBtn.Parent = playerFrame
        
        selectBtn.MouseButton1Click:Connect(function()
            listGui:Destroy()
            
            -- Envia comando para o servidor via RemoteEvent
            if ReplicatedStorage:FindFirstChild("RemoteEvents") then
                local remoteEvents = ReplicatedStorage.RemoteEvents
                
                if actionType == "Kick" and remoteEvents:FindFirstChild("KickPlayer") then
                    remoteEvents.KickPlayer:FireServer(targetPlayer.Name)
                elseif actionType == "Ban" and remoteEvents:FindFirstChild("BanPlayer") then
                    remoteEvents.BanPlayer:FireServer(targetPlayer.Name)
                end
            end
        end)
    end
    
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, (playerCount * 65))
end

-- Função para alternar voo
local function toggleFly()
    if not isPlayerAdmin() then return end
    
    local player = Players.LocalPlayer
    if not player.Character or not player.Character:FindFirstChild("Humanoid") then return end
    
    local humanoid = player.Character.Humanoid
    
    if flyEnabled then
        flyEnabled = false
        humanoid.PlatformStand = false
        
        local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
        if bodyVelocity then bodyVelocity:Destroy() end
        
        print("Voo desativado")
    else
        flyEnabled = true
        humanoid.PlatformStand = true
        
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = player.Character
        
        print("Voo ativado")
    end
end

-- Função para atualizar voo
local function updateFly()
    if not flyEnabled then return end
    
    local player = Players.LocalPlayer
    if not player.Character then return end
    
    local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
    if not bodyVelocity then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local camera = workspace.CurrentCamera
    local moveDirection = humanoid.MoveDirection
    
    local cameraCFrame = camera.CFrame
    local finalDirection = cameraCFrame:VectorToWorldSpace(moveDirection)
    
    bodyVelocity.Velocity = finalDirection * FLY_SPEED
end

-- Função para mudar clima
local function changeWeather(weatherType)
    if weatherType == "Clear" then
        Lighting.FogColor = Color3.new(0.75, 0.75, 0.85)
        Lighting.FogEnd = 500
        Lighting.Brightness = 2
        Lighting.TimeOfDay = "14:00:00"
    elseif weatherType == "Rainy" then
        Lighting.FogColor = Color3.new(0.5, 0.5, 0.6)
        Lighting.FogEnd = 200
        Lighting.Brightness = 1.2
        Lighting.TimeOfDay = "12:00:00"
    elseif weatherType == "Snowy" then
        Lighting.FogColor = Color3.new(0.95, 0.95, 1)
        Lighting.FogEnd = 300
        Lighting.Brightness = 1.5
        Lighting.TimeOfDay = "10:00:00"
    elseif weatherType == "Stormy" then
        Lighting.FogColor = Color3.new(0.3, 0.3, 0.4)
        Lighting.FogEnd = 150
        Lighting.Brightness = 0.8
        Lighting.TimeOfDay = "18:00:00"
    end
end

-- Função para mostrar seleção de clima
local function showWeatherSelection()
    if not isPlayerAdmin() then return end
    
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "WeatherSelectionGUI"
    gui.Parent = playerGui
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 300)
    frame.Position = UDim2.new(0.5, -150, 0.5, -150)
    frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 40)
    title.Position = UDim2.new(0, 10, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "Mudar Clima"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local weatherTypes = {
        {"Limpo", "Clear"},
        {"Chuvoso", "Rainy"},
        {"Nevoso", "Snowy"},
        {"Tempestade", "Stormy"}
    }
    
    for i, weatherData in ipairs(weatherTypes) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 45)
        btn.Position = UDim2.new(0, 10, 0, 55 + (i-1) * 50)
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        btn.Text = weatherData[1]
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextScaled = true
        btn.Font = Enum.Font.SourceSansBold
        btn.Parent = frame
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 5)
        btnCorner.Parent = btn
        
        btn.MouseButton1Click:Connect(function()
            changeWeather(weatherData[2])
            print("Clima mudado para: " .. weatherData[1])
            gui:Destroy()
        end)
    end
end

-- Configuração dos botões
print("Configurando botões do painel admin...")

-- Lista todos os botões disponíveis
print("Botões encontrados:")
for _, child in pairs(commandsFrame:GetChildren()) do
    if child:IsA("TextButton") then
        print("  - " .. child.Name)
    end
end

-- Configura cada botão
local kickBtn = commandsFrame:FindFirstChild("Kick")
if kickBtn and kickBtn:IsA("TextButton") then
    kickBtn.MouseButton1Click:Connect(function()
        createPlayerListGUI("Kick")
    end)
    print("✅ Botão Kick configurado!")
end

local banBtn = commandsFrame:FindFirstChild("Ban")
if banBtn and banBtn:IsA("TextButton") then
    banBtn.MouseButton1Click:Connect(function()
        createPlayerListGUI("Ban")
    end)
    print("✅ Botão Ban configurado!")
end

local flyBtn = commandsFrame:FindFirstChild("Fly") or commandsFrame:FindFirstChild("Voe")
if flyBtn and flyBtn:IsA("TextButton") then
    flyBtn.MouseButton1Click:Connect(function()
        toggleFly()
    end)
    print("✅ Botão Fly configurado!")
end

local weatherBtn = commandsFrame:FindFirstChild("Weather")
if weatherBtn and weatherBtn:IsA("TextButton") then
    weatherBtn.MouseButton1Click:Connect(function()
        showWeatherSelection()
    end)
    print("✅ Botão Weather configurado!")
end

-- Atualiza voo continuamente
RunService.Heartbeat:Connect(function()
    if flyEnabled then
        updateFly()
    end
end)

print("Sistema de Admin LocalScript carregado com sucesso!")

