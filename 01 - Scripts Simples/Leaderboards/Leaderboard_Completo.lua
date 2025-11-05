--[[
    Leaderboard Completo - Sistema de Ranking
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema completo de leaderboard que conta moedas de cada jogador e atualiza em tempo real
    Dependências: DataStoreService, Players, ReplicatedStorage
--]]

-- Services
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Configurações
local CONFIG = {
    DATASTORE_NAME = "PlayerCoins",
    UPDATE_INTERVAL = 1, -- Atualizar a cada 1 segundo
    SAVE_INTERVAL = 30, -- Salvar a cada 30 segundos
    MAX_LEADERBOARD_SIZE = 10
}

-- Variáveis globais
local playerData = {}
local leaderboardData = {}
local lastSaveTime = 0

-- DataStore
local coinsDataStore = DataStoreService:GetDataStore(CONFIG.DATASTORE_NAME)

-- Função para criar leaderstats para um jogador
local function createLeaderstats(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    
    -- Moedas
    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Value = 0
    coins.Parent = leaderstats
    
    -- Nível
    local level = Instance.new("IntValue")
    level.Name = "Level"
    level.Value = 1
    level.Parent = leaderstats
    
    -- Kills (exemplo adicional)
    local kills = Instance.new("IntValue")
    kills.Name = "Kills"
    kills.Value = 0
    kills.Parent = leaderstats
    
    return leaderstats
end

-- Função para carregar dados do jogador
local function loadPlayerData(player)
    local success, data = pcall(function()
        return coinsDataStore:GetAsync(player.UserId)
    end)
    
    if success and data then
        playerData[player.UserId] = data
        local leaderstats = player:FindFirstChild("leaderstats")
        if leaderstats then
            leaderstats.Coins.Value = data.coins or 0
            leaderstats.Level.Value = data.level or 1
            leaderstats.Kills.Value = data.kills or 0
        end
    else
        -- Dados padrão para novos jogadores
        playerData[player.UserId] = {
            coins = 0,
            level = 1,
            kills = 0
        }
    end
end

-- Função para salvar dados do jogador
local function savePlayerData(player)
    local userId = player.UserId
    if not playerData[userId] then return end
    
    local success = pcall(function()
        coinsDataStore:SetAsync(userId, playerData[userId])
    end)
    
    if not success then
        warn("Erro ao salvar dados do jogador:", player.Name)
    end
end

-- Função para atualizar leaderboard global
local function updateGlobalLeaderboard()
    local players = Players:GetPlayers()
    local tempLeaderboard = {}
    
    for _, player in pairs(players) do
        local leaderstats = player:FindFirstChild("leaderstats")
        if leaderstats and leaderstats:FindFirstChild("Coins") then
            table.insert(tempLeaderboard, {
                name = player.Name,
                coins = leaderstats.Coins.Value,
                level = leaderstats.Level.Value,
                kills = leaderstats.Kills.Value
            })
        end
    end
    
    -- Ordenar por moedas (decrescente)
    table.sort(tempLeaderboard, function(a, b)
        return a.coins > b.coins
    end)
    
    leaderboardData = tempLeaderboard
    
    -- Atualizar GUI do leaderboard (se existir)
    updateLeaderboardGUI()
end

-- Função para criar GUI do leaderboard
local function createLeaderboardGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LeaderboardGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 400)
    frame.Position = UDim2.new(1, -320, 0, 10)
    frame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    title.Text = "🏆 RANKING"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = frame
    
    -- Cantos arredondados para o título
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = title
    
    -- Lista de jogadores
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -10, 1, -50)
    scrollFrame.Position = UDim2.new(0, 5, 0, 45)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 6
    scrollFrame.Parent = frame
    
    -- Layout da lista
    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 2)
    listLayout.Parent = scrollFrame
    
    return scrollFrame
end

-- Função para atualizar GUI do leaderboard
function updateLeaderboardGUI()
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    local screenGui = playerGui:FindFirstChild("LeaderboardGUI")
    
    if not screenGui then
        return
    end
    
    local scrollFrame = screenGui.Frame:FindFirstChild("ScrollingFrame")
    if not scrollFrame then return end
    
    -- Limpar lista atual
    for _, child in pairs(scrollFrame:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    
    -- Adicionar jogadores ao ranking
    for i, playerData in ipairs(leaderboardData) do
        if i > CONFIG.MAX_LEADERBOARD_SIZE then break end
        
        local playerFrame = Instance.new("Frame")
        playerFrame.Size = UDim2.new(1, 0, 0, 30)
        playerFrame.BackgroundColor3 = i <= 3 and Color3.new(0.2, 0.4, 0.2) or Color3.new(0.15, 0.15, 0.15)
        playerFrame.BorderSizePixel = 0
        playerFrame.Parent = scrollFrame
        
        -- Cantos arredondados
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 5)
        corner.Parent = playerFrame
        
        -- Posição
        local positionLabel = Instance.new("TextLabel")
        positionLabel.Size = UDim2.new(0, 30, 1, 0)
        positionLabel.Position = UDim2.new(0, 5, 0, 0)
        positionLabel.BackgroundTransparency = 1
        positionLabel.Text = "#" .. i
        positionLabel.TextColor3 = Color3.new(1, 1, 1)
        positionLabel.TextScaled = true
        positionLabel.Font = Enum.Font.GothamBold
        positionLabel.Parent = playerFrame
        
        -- Nome do jogador
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(0, 120, 1, 0)
        nameLabel.Position = UDim2.new(0, 40, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = playerData.name
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextScaled = true
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Font = Enum.Font.Gotham
        nameLabel.Parent = playerFrame
        
        -- Moedas
        local coinsLabel = Instance.new("TextLabel")
        coinsLabel.Size = UDim2.new(0, 80, 1, 0)
        coinsLabel.Position = UDim2.new(0, 170, 0, 0)
        coinsLabel.BackgroundTransparency = 1
        coinsLabel.Text = "💰 " .. playerData.coins
        coinsLabel.TextColor3 = Color3.new(1, 1, 0)
        coinsLabel.TextScaled = true
        coinsLabel.TextXAlignment = Enum.TextXAlignment.Right
        coinsLabel.Font = Enum.Font.GothamBold
        coinsLabel.Parent = playerFrame
    end
    
    -- Atualizar tamanho do canvas
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, #leaderboardData * 32)
end

-- Função para adicionar moedas a um jogador
local function addCoins(player, amount)
    local userId = player.UserId
    if not playerData[userId] then return end
    
    playerData[userId].coins = playerData[userId].coins + amount
    
    local leaderstats = player:FindFirstChild("leaderstats")
    if leaderstats and leaderstats:FindFirstChild("Coins") then
        leaderstats.Coins.Value = playerData[userId].coins
    end
    
    -- Atualizar leaderboard
    updateGlobalLeaderboard()
end

-- Função para remover moedas de um jogador
local function removeCoins(player, amount)
    local userId = player.UserId
    if not playerData[userId] then return end
    
    playerData[userId].coins = math.max(0, playerData[userId].coins - amount)
    
    local leaderstats = player:FindFirstChild("leaderstats")
    if leaderstats and leaderstats:FindFirstChild("Coins") then
        leaderstats.Coins.Value = playerData[userId].coins
    end
    
    -- Atualizar leaderboard
    updateGlobalLeaderboard()
end

-- Eventos
Players.PlayerAdded:Connect(function(player)
    -- Aguardar o jogador carregar
    player.CharacterAdded:Connect(function(character)
        wait(2) -- Aguardar um pouco para garantir que tudo carregou
        
        -- Criar leaderstats
        createLeaderstats(player)
        
        -- Carregar dados
        loadPlayerData(player)
        
        -- Atualizar leaderboard
        updateGlobalLeaderboard()
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    -- Salvar dados antes do jogador sair
    savePlayerData(player)
    
    -- Remover dados da memória
    playerData[player.UserId] = nil
    
    -- Atualizar leaderboard
    updateGlobalLeaderboard()
end)

-- Loop principal para atualizações
RunService.Heartbeat:Connect(function()
    local currentTime = tick()
    
    -- Atualizar leaderboard periodicamente
    if currentTime - lastSaveTime >= CONFIG.UPDATE_INTERVAL then
        updateGlobalLeaderboard()
        lastSaveTime = currentTime
    end
    
    -- Salvar dados periodicamente
    if currentTime - lastSaveTime >= CONFIG.SAVE_INTERVAL then
        for _, player in pairs(Players:GetPlayers()) do
            savePlayerData(player)
        end
    end
end)

-- Criar GUI do leaderboard para o jogador local
if Players.LocalPlayer then
    createLeaderboardGUI()
end

-- Expor funções para uso externo
_G.LeaderboardManager = {
    addCoins = addCoins,
    removeCoins = removeCoins,
    getPlayerCoins = function(player)
        return playerData[player.UserId] and playerData[player.UserId].coins or 0
    end,
    getLeaderboard = function()
        return leaderboardData
    end
}

print("✅ Sistema de Leaderboard carregado com sucesso!")









