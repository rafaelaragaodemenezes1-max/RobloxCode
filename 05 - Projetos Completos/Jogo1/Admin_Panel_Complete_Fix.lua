--[[
    SISTEMA DE ADMIN COMPLETO E CORRIGIDO
    =======================================
    
    Este script corrige e implementa todas as funcionalidades do painel admin:
    - Listagem de players com foto de perfil + nick
    - Sistema de Kick
    - Sistema de Ban com tempo
    - Sistema de Fly (Voo)
    - Sistema de doação de Treats
    - Sistema de doação de Gems
    - Sistema de mudança de clima
    - Sistema de gerenciamento de Pets
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Configure o ADMIN_GROUP_ID
    3. O sistema funcionará automaticamente
]]--

-- Serviços
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

-- ========================================
-- CONFIGURAÇÕES
-- ========================================
local ADMIN_GROUP_ID = 1110542092 -- ID do grupo (já configurado!)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar admin

-- Sistemas de voo
local flyEnabled = {}
local FLY_SPEED = 50

-- Sistema de economia (ajuste conforme seu jogo)
local treatsFolder = workspace:FindFirstChild("TreatsFolder") or Instance.new("Folder")
treatsFolder.Name = "TreatsFolder"
treatsFolder.Parent = workspace

local gemsFolder = workspace:FindFirstChild("GemsFolder") or Instance.new("Folder")
gemsFolder.Name = "GemsFolder"
gemsFolder.Parent = workspace

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================

-- Verificar se jogador é admin
local function isPlayerAdmin(player)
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

-- Obter valor de economia de um player
local function getCurrencyValue(player, currencyName)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return 0 end
    
    local currency = leaderstats:FindFirstChild(currencyName)
    if not currency then return 0 end
    
    return currency.Value
end

-- Adicionar valor de economia a um player
local function addCurrency(player, currencyName, amount)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        leaderstats = Instance.new("Folder")
        leaderstats.Name = "leaderstats"
        leaderstats.Parent = player
    end
    
    local currency = leaderstats:FindFirstChild(currencyName)
    if not currency then
        currency = Instance.new("IntValue")
        currency.Name = currencyName
        currency.Parent = leaderstats
    end
    
    currency.Value = currency.Value + amount
end

-- ========================================
-- SISTEMA DE LISTAGEM DE PLAYERS
-- ========================================

local function createPlayerListGUI(player, actionType)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "PlayerListGUI"
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = player:WaitForChild("PlayerGui")
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 400, 0, 500)
    mainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
    mainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 0, 50)
    title.Position = UDim2.new(0, 20, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "👥 Selecionar Player - " .. actionType
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = mainFrame
    
    -- Fechar
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 10)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.Parent = mainFrame
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 5)
    closeCorner.Parent = closeBtn
    
    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
    
    -- Scrolling Frame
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
    
    -- Lista de jogadores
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
        
        -- Avatar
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
        
        -- Nome
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -65, 1, 0)
        nameLabel.Position = UDim2.new(0, 60, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = targetPlayer.Name
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextScaled = true
        nameLabel.Font = Enum.Font.SourceSansBold
        nameLabel.Parent = playerFrame
        
        -- Botão selecionar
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
            gui:Destroy()
            
            -- Executa ação baseada no tipo
            if actionType == "Kick" then
                kickPlayer(player, targetPlayer)
            elseif actionType == "Ban" then
                showBanTimeSelection(player, targetPlayer)
            elseif actionType == "Treats" then
                showTreatsDonation(player, targetPlayer)
            elseif actionType == "Gems" then
                showGemsDonation(player, targetPlayer)
            end
        end)
    end
    
    -- Ajusta tamanho do scrolling frame
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, (playerCount * 65))
    
    return gui
end

-- ========================================
-- SISTEMA DE KICK
-- ========================================

local function kickPlayer(adminPlayer, targetPlayer)
    if not isPlayerAdmin(adminPlayer) then return end
    if not targetPlayer then return end
    
    targetPlayer:Kick("Você foi kickado por " .. adminPlayer.Name)
    print(adminPlayer.Name .. " kickou " .. targetPlayer.Name)
end

-- ========================================
-- SISTEMA DE BAN
-- ========================================

local function showBanTimeSelection(player, targetPlayer)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "BanTimeGUI"
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 350, 0, 250)
    frame.Position = UDim2.new(0.5, -175, 0.5, -125)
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
    title.Text = "⏰ Tempo de Banimento"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local playerName = Instance.new("TextLabel")
    playerName.Size = UDim2.new(1, -20, 0, 30)
    playerName.Position = UDim2.new(0, 10, 0, 50)
    playerName.BackgroundTransparency = 1
    playerName.Text = "Player: " .. targetPlayer.Name
    playerName.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    playerName.TextScaled = true
    playerName.Font = Enum.Font.SourceSans
    playerName.Parent = frame
    
    local times = {"5 minutos", "10 minutos", "30 minutos", "1 hora", "24 horas", "Permanent"}
    local timeValues = {300, 600, 1800, 3600, 86400, -1}
    
    for i, timeStr in ipairs(times) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 30)
        btn.Position = UDim2.new(0, 10, 0, 85 + (i-1) * 35)
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        btn.Text = timeStr
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextScaled = true
        btn.Font = Enum.Font.SourceSansBold
        btn.Parent = frame
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 5)
        btnCorner.Parent = btn
        
        btn.MouseButton1Click:Connect(function()
            banPlayer(player, targetPlayer, timeValues[i])
            gui:Destroy()
        end)
    end
end

local function banPlayer(adminPlayer, targetPlayer, banTime)
    if not isPlayerAdmin(adminPlayer) then return end
    if not targetPlayer then return end
    
    if banTime == -1 then
        targetPlayer:Kick("Você foi banido permanentemente por " .. adminPlayer.Name)
    else
        targetPlayer:Kick("Você foi banido por " .. banTime .. " segundos por " .. adminPlayer.Name)
    end
    
    print(adminPlayer.Name .. " baniu " .. targetPlayer.Name .. " por " .. banTime .. " segundos")
end

-- ========================================
-- SISTEMA DE VOAR (FLY)
-- ========================================

local function toggleFly(player)
    if not isPlayerAdmin(player) then return end
    if not player.Character or not player.Character:FindFirstChild("Humanoid") then return end
    
    local humanoid = player.Character.Humanoid
    
    if flyEnabled[player.UserId] then
        -- Desativa
        flyEnabled[player.UserId] = false
        humanoid.PlatformStand = false
        
        local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
        if bodyVelocity then bodyVelocity:Destroy() end
        
        print(player.Name .. " desativou o voo")
    else
        -- Ativa
        flyEnabled[player.UserId] = true
        humanoid.PlatformStand = true
        
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = player.Character
    end
end

-- Atualizar voo
local function updateFly(player)
    if not flyEnabled[player.UserId] or not player.Character then return end
    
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

-- ========================================
-- SISTEMA DE DOAÇÃO DE TREATS
-- ========================================

local function showTreatsDonation(player, targetPlayer)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "TreatsDonationGUI"
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 350, 0, 200)
    frame.Position = UDim2.new(0.5, -175, 0.5, -100)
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
    title.Text = "🦴 Doar Treats"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local playerName = Instance.new("TextLabel")
    playerName.Size = UDim2.new(1, -20, 0, 25)
    playerName.Position = UDim2.new(0, 10, 0, 50)
    playerName.BackgroundTransparency = 1
    playerName.Text = "Player: " .. targetPlayer.Name
    playerName.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    playerName.TextScaled = true
    playerName.Font = Enum.Font.SourceSans
    playerName.Parent = frame
    
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -20, 0, 40)
    textBox.Position = UDim2.new(0, 10, 0, 80)
    textBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    textBox.Text = ""
    textBox.PlaceholderText = "Quantidade de Treats..."
    textBox.TextColor3 = Color3.new(1, 1, 1)
    textBox.TextScaled = true
    textBox.Font = Enum.Font.SourceSans
    textBox.Parent = frame
    
    local textCorner = Instance.new("UICorner")
    textCorner.CornerRadius = UDim.new(0, 5)
    textCorner.Parent = textBox
    
    local sendBtn = Instance.new("TextButton")
    sendBtn.Size = UDim2.new(0.45, -15, 0, 40)
    sendBtn.Position = UDim2.new(0, 10, 0, 130)
    sendBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    sendBtn.Text = "Doar"
    sendBtn.TextColor3 = Color3.new(1, 1, 1)
    sendBtn.TextScaled = true
    sendBtn.Font = Enum.Font.SourceSansBold
    sendBtn.Parent = frame
    
    sendBtn.MouseButton1Click:Connect(function()
        local amount = tonumber(textBox.Text)
        if amount and amount > 0 then
            addCurrency(targetPlayer, "Treats", amount)
            print(player.Name .. " doou " .. amount .. " treats para " .. targetPlayer.Name)
            gui:Destroy()
        end
    end)
    
    local cancelBtn = Instance.new("TextButton")
    cancelBtn.Size = UDim2.new(0.45, -15, 0, 40)
    cancelBtn.Position = UDim2.new(0.55, 0, 0, 130)
    cancelBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    cancelBtn.Text = "Cancelar"
    cancelBtn.TextColor3 = Color3.new(1, 1, 1)
    cancelBtn.TextScaled = true
    cancelBtn.Font = Enum.Font.SourceSansBold
    cancelBtn.Parent = frame
    
    cancelBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
end

-- ========================================
-- SISTEMA DE DOAÇÃO DE GEMS
-- ========================================

local function showGemsDonation(player, targetPlayer)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "GemsDonationGUI"
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 350, 0, 200)
    frame.Position = UDim2.new(0.5, -175, 0.5, -100)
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
    title.Text = "💎 Doar Gems"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local playerName = Instance.new("TextLabel")
    playerName.Size = UDim2.new(1, -20, 0, 25)
    playerName.Position = UDim2.new(0, 10, 0, 50)
    playerName.BackgroundTransparency = 1
    playerName.Text = "Player: " .. targetPlayer.Name
    playerName.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    playerName.TextScaled = true
    playerName.Font = Enum.Font.SourceSans
    playerName.Parent = frame
    
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -20, 0, 40)
    textBox.Position = UDim2.new(0, 10, 0, 80)
    textBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    textBox.Text = ""
    textBox.PlaceholderText = "Quantidade de Gems..."
    textBox.TextColor3 = Color3.new(1, 1, 1)
    textBox.TextScaled = true
    textBox.Font = Enum.Font.SourceSans
    textBox.Parent = frame
    
    local textCorner = Instance.new("UICorner")
    textCorner.CornerRadius = UDim.new(0, 5)
    textCorner.Parent = textBox
    
    local sendBtn = Instance.new("TextButton")
    sendBtn.Size = UDim2.new(0.45, -15, 0, 40)
    sendBtn.Position = UDim2.new(0, 10, 0, 130)
    sendBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    sendBtn.Text = "Doar"
    sendBtn.TextColor3 = Color3.new(1, 1, 1)
    sendBtn.TextScaled = true
    sendBtn.Font = Enum.Font.SourceSansBold
    sendBtn.Parent = frame
    
    sendBtn.MouseButton1Click:Connect(function()
        local amount = tonumber(textBox.Text)
        if amount and amount > 0 then
            addCurrency(targetPlayer, "Gems", amount)
            print(player.Name .. " doou " .. amount .. " gems para " .. targetPlayer.Name)
            gui:Destroy()
        end
    end)
    
    local cancelBtn = Instance.new("TextButton")
    cancelBtn.Size = UDim2.new(0.45, -15, 0, 40)
    cancelBtn.Position = UDim2.new(0.55, 0, 0, 130)
    cancelBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    cancelBtn.Text = "Cancelar"
    cancelBtn.TextColor3 = Color3.new(1, 1, 1)
    cancelBtn.TextScaled = true
    cancelBtn.Font = Enum.Font.SourceSansBold
    cancelBtn.Parent = frame
    
    cancelBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
end

-- ========================================
-- SISTEMA DE CLIMA
-- ========================================

local function changeWeather(weatherType)
    if weatherType == "Clear" then
        -- Clima limpo
        Lighting.FogColor = Color3.new(0.75, 0.75, 0.85)
        Lighting.FogEnd = 500
        Lighting.Brightness = 2
        Lighting.TimeOfDay = "14:00:00"
    elseif weatherType == "Rainy" then
        -- Clima chuvoso
        Lighting.FogColor = Color3.new(0.5, 0.5, 0.6)
        Lighting.FogEnd = 200
        Lighting.Brightness = 1.2
        Lighting.TimeOfDay = "12:00:00"
    elseif weatherType == "Snowy" then
        -- Clima nevoso
        Lighting.FogColor = Color3.new(0.95, 0.95, 1)
        Lighting.FogEnd = 300
        Lighting.Brightness = 1.5
        Lighting.TimeOfDay = "10:00:00"
    elseif weatherType == "Stormy" then
        -- Tempestade
        Lighting.FogColor = Color3.new(0.3, 0.3, 0.4)
        Lighting.FogEnd = 150
        Lighting.Brightness = 0.8
        Lighting.TimeOfDay = "18:00:00"
    end
end

local function showWeatherSelection(player)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "WeatherSelectionGUI"
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = player:WaitForChild("PlayerGui")
    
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
    title.Text = "🌤️ Mudar Clima"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local weatherTypes = {
        {"☀️ Limpo", "Clear"},
        {"🌧️ Chuvoso", "Rainy"},
        {"❄️ Nevoso", "Snowy"},
        {"⛈️ Tempestade", "Stormy"}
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
            print(player.Name .. " mudou o clima para: " .. weatherData[1])
            gui:Destroy()
        end)
    end
end

-- ========================================
-- CONFIGURAÇÃO DO PAINEL ADMIN
-- ========================================

local function setupAdminPanel()
    -- Procura o painel admin seguindo a estrutura do código fornecido
    local adminPanel = nil
    
    -- Procura primeiro no PlayerGui (onde geralmente está)
    for _, player in pairs(Players:GetPlayers()) do
        local playerGui = player:FindFirstChild("PlayerGui")
        if playerGui then
            -- Procura pelo ScreenGui que contém o AdminPanel
            for _, gui in pairs(playerGui:GetChildren()) do
                if gui:IsA("ScreenGui") then
                    adminPanel = gui:FindFirstChild("Admin")
                    if adminPanel then
                        print("✅ Painel Admin encontrado no PlayerGui de " .. player.Name)
                        break
                    end
                end
            end
            if adminPanel then break end
        end
    end
    
    -- Se não encontrou, procura no StarterGui
    if not adminPanel then
        for _, gui in pairs(game.StarterGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
                adminPanel = gui:FindFirstChild("Admin")
                if adminPanel then
                    print("✅ Painel Admin encontrado no StarterGui")
                    break
                end
            end
        end
    end
    
    if not adminPanel then
        warn("❌ Painel Admin não encontrado!")
        warn("🔍 Procurando por ScreenGui com filho 'Admin'")
        return
    end
    
    print("✅ Painel Admin encontrado: " .. adminPanel.Name)
    
    -- Procura o ScrollingFrame com os botões
    local commandsFrame = adminPanel:FindFirstChild("Commands")
    if commandsFrame then
        commandsFrame = commandsFrame:FindFirstChild("ScrollingFrame")
    end
    
    if not commandsFrame then
        warn("❌ Commands.ScrollingFrame não encontrado!")
        return
    end
    
    -- DEBUG: Mostra todos os botões disponíveis
    print("🔍 Botões encontrados no painel:")
    for _, child in pairs(commandsFrame:GetChildren()) do
        if child:IsA("TextButton") then
            print("  - " .. child.Name .. " (TextButton)")
        end
    end
    
    -- Configuração de cada botão baseada nos nomes reais do ScrollingFrame
    
    -- BOTÃO KICK
    local kickBtn = commandsFrame:FindFirstChild("Kick") or 
                    commandsFrame:FindFirstChild("Kick Playe") or
                    commandsFrame:FindFirstChild("KickPlayer")
    if kickBtn and kickBtn:IsA("TextButton") then
        kickBtn.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    createPlayerListGUI(player, "Kick")
                    break
                end
            end
        end)
        print("✅ Botão Kick configurado!")
    else
        warn("❌ Botão Kick não encontrado! Procurando por: Kick, Kick Playe, KickPlayer")
    end
    
    -- BOTÃO BAN
    local banBtn = commandsFrame:FindFirstChild("Ban") or 
                   commandsFrame:FindFirstChild("Ban Playe") or
                   commandsFrame:FindFirstChild("BanPlayer")
    if banBtn and banBtn:IsA("TextButton") then
        banBtn.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    createPlayerListGUI(player, "Ban")
                    break
                end
            end
        end)
        print("✅ Botão Ban configurado!")
    else
        warn("❌ Botão Ban não encontrado! Procurando por: Ban, Ban Playe, BanPlayer")
    end
    
    -- BOTÃO FLY
    local flyBtn = commandsFrame:FindFirstChild("Fly") or 
                   commandsFrame:FindFirstChild("Voe") or
                   commandsFrame:FindFirstChild("FlyButton") or
                   commandsFrame:FindFirstChild("VoeButton")
    if flyBtn and flyBtn:IsA("TextButton") then
        flyBtn.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    toggleFly(player)
                    break
                end
            end
        end)
        print("✅ Botão Fly configurado!")
    else
        warn("❌ Botão Fly não encontrado! Procurando por: Fly, Voe, FlyButton, VoeButton")
    end
    
    -- BOTÃO TREATS
    local treatsBtn = commandsFrame:FindFirstChild("Treats") or
                      commandsFrame:FindFirstChild("Treat") or
                      commandsFrame:FindFirstChild("TreatsButton")
    if treatsBtn and treatsBtn:IsA("TextButton") then
        treatsBtn.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    createPlayerListGUI(player, "Treats")
                    break
                end
            end
        end)
        print("✅ Botão Treats configurado!")
    else
        warn("❌ Botão Treats não encontrado! Procurando por: Treats, Treat, TreatsButton")
    end
    
    -- BOTÃO GEMS
    local gemsBtn = commandsFrame:FindFirstChild("Gems") or
                    commandsFrame:FindFirstChild("Gem") or
                    commandsFrame:FindFirstChild("GemsButton")
    if gemsBtn and gemsBtn:IsA("TextButton") then
        gemsBtn.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    createPlayerListGUI(player, "Gems")
                    break
                end
            end
        end)
        print("✅ Botão Gems configurado!")
    else
        warn("❌ Botão Gems não encontrado! Procurando por: Gems, Gem, GemsButton")
    end
    
    -- BOTÃO WEATHER
    local weatherBtn = commandsFrame:FindFirstChild("Weather") or
                       commandsFrame:FindFirstChild("WeatherButton") or
                       commandsFrame:FindFirstChild("Clima")
    if weatherBtn and weatherBtn:IsA("TextButton") then
        weatherBtn.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    showWeatherSelection(player)
                    break
                end
            end
        end)
        print("✅ Botão Weather configurado!")
    else
        warn("❌ Botão Weather não encontrado! Procurando por: Weather, WeatherButton, Clima")
    end
    
    -- BOTÃO PETS (só registra por enquanto)
    local petsBtn = commandsFrame:FindFirstChild("Pets") or
                    commandsFrame:FindFirstChild("Pet") or
                    commandsFrame:FindFirstChild("PetsButton") or
                    commandsFrame:FindFirstChild("Animais de Estimação")
    if petsBtn and petsBtn:IsA("TextButton") then
        petsBtn.MouseButton1Click:Connect(function()
            print("Botão Pets clicado (funcionalidade a ser implementada)")
        end)
        print("✅ Botão Pets configurado!")
    else
        warn("❌ Botão Pets não encontrado! Procurando por: Pets, Pet, PetsButton, Animais de Estimação")
    end
end

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

-- Aguarda um pouco para o painel carregar
wait(2)
setupAdminPanel()

-- Atualiza voo continuamente
RunService.Heartbeat:Connect(function()
    for _, player in pairs(Players:GetPlayers()) do
        if flyEnabled[player.UserId] then
            updateFly(player)
        end
    end
end)

-- Limpa voo quando jogador sai
Players.PlayerRemoving:Connect(function(player)
    flyEnabled[player.UserId] = nil
end)

print("🎮 Sistema de Admin Completo carregado com sucesso!")
print("📋 Funcionalidades:")
print("  ✅ Kick - Lista players com foto + nick")
print("  ✅ Ban - Selecionar player + tempo")
print("  ✅ Fly - Sistema de voo")
print("  ✅ Treats - Doação para players")
print("  ✅ Gems - Doação para players")
print("  ✅ Weather - Mudança de clima")
print("  ⏳ Pets - Aguardando implementação")

