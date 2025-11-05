--[[
    Sistema de Economia Reutilizável
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema completo de economia com funções reutilizáveis para gerenciar moedas
    Dependências: Players, DataStoreService, ReplicatedStorage
--]]

-- Services
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Configurações
local CONFIG = {
    DATASTORE_NAME = "PlayerEconomy",
    SAVE_INTERVAL = 30, -- Salvar a cada 30 segundos
    AUTO_SAVE = true,
    CURRENCY_TYPES = {
        COINS = "coins",
        GEMS = "gems",
        EXPERIENCE = "experience"
    }
}

-- Variáveis globais
local playerEconomy = {}
local lastSaveTime = 0

-- DataStore
local economyDataStore = DataStoreService:GetDataStore(CONFIG.DATASTORE_NAME)

-- Função para carregar dados econômicos do jogador
local function loadPlayerEconomy(player)
    local success, data = pcall(function()
        return economyDataStore:GetAsync(player.UserId)
    end)
    
    if success and data then
        playerEconomy[player.UserId] = data
    else
        -- Dados padrão para novos jogadores
        playerEconomy[player.UserId] = {
            coins = 0,
            gems = 0,
            experience = 0,
            level = 1,
            totalSpent = 0,
            totalEarned = 0,
            lastSave = 0
        }
    end
end

-- Função para salvar dados econômicos do jogador
local function savePlayerEconomy(player)
    local userId = player.UserId
    if not playerEconomy[userId] then return end
    
    playerEconomy[userId].lastSave = tick()
    
    local success = pcall(function()
        economyDataStore:SetAsync(userId, playerEconomy[userId])
    end)
    
    if not success then
        warn("Erro ao salvar dados econômicos para", player.Name)
    end
end

-- Função para obter moedas do jogador
local function getCoins(player)
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    return playerEconomy[userId] and playerEconomy[userId].coins or 0
end

-- Função para definir moedas do jogador
local function setCoins(player, amount)
    if amount < 0 then return false end
    
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    playerEconomy[userId].coins = amount
    return true
end

-- Função para adicionar moedas ao jogador
local function addCoins(player, amount)
    if amount <= 0 then return false end
    
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    playerEconomy[userId].coins = playerEconomy[userId].coins + amount
    playerEconomy[userId].totalEarned = playerEconomy[userId].totalEarned + amount
    
    print("💰 +" .. amount .. " moedas para", player.Name, "| Total:", playerEconomy[userId].coins)
    return true
end

-- Função para remover moedas do jogador
local function removeCoins(player, amount)
    if amount <= 0 then return false end
    
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    if playerEconomy[userId].coins >= amount then
        playerEconomy[userId].coins = playerEconomy[userId].coins - amount
        playerEconomy[userId].totalSpent = playerEconomy[userId].totalSpent + amount
        
        print("💸 -" .. amount .. " moedas de", player.Name, "| Total:", playerEconomy[userId].coins)
        return true
    else
        print("❌ Moedas insuficientes para", player.Name)
        return false
    end
end

-- Função para transferir moedas entre jogadores
local function transferCoins(fromPlayer, toPlayer, amount)
    if amount <= 0 then return false end
    
    local fromUserId = fromPlayer.UserId
    local toUserId = toPlayer.UserId
    
    if not playerEconomy[fromUserId] then
        loadPlayerEconomy(fromPlayer)
    end
    
    if not playerEconomy[toUserId] then
        loadPlayerEconomy(toPlayer)
    end
    
    if playerEconomy[fromUserId].coins >= amount then
        playerEconomy[fromUserId].coins = playerEconomy[fromUserId].coins - amount
        playerEconomy[fromUserId].totalSpent = playerEconomy[fromUserId].totalSpent + amount
        
        playerEconomy[toUserId].coins = playerEconomy[toUserId].coins + amount
        playerEconomy[toUserId].totalEarned = playerEconomy[toUserId].totalEarned + amount
        
        print("💸 Transferência:", amount, "moedas de", fromPlayer.Name, "para", toPlayer.Name)
        return true
    else
        print("❌ Moedas insuficientes para transferência")
        return false
    end
end

-- Função para obter gems do jogador
local function getGems(player)
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    return playerEconomy[userId] and playerEconomy[userId].gems or 0
end

-- Função para adicionar gems ao jogador
local function addGems(player, amount)
    if amount <= 0 then return false end
    
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    playerEconomy[userId].gems = playerEconomy[userId].gems + amount
    
    print("💎 +" .. amount .. " gems para", player.Name, "| Total:", playerEconomy[userId].gems)
    return true
end

-- Função para remover gems do jogador
local function removeGems(player, amount)
    if amount <= 0 then return false end
    
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    if playerEconomy[userId].gems >= amount then
        playerEconomy[userId].gems = playerEconomy[userId].gems - amount
        
        print("💎 -" .. amount .. " gems de", player.Name, "| Total:", playerEconomy[userId].gems)
        return true
    else
        print("❌ Gems insuficientes para", player.Name)
        return false
    end
end

-- Função para obter experiência do jogador
local function getExperience(player)
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    return playerEconomy[userId] and playerEconomy[userId].experience or 0
end

-- Função para adicionar experiência ao jogador
local function addExperience(player, amount)
    if amount <= 0 then return false end
    
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    playerEconomy[userId].experience = playerEconomy[userId].experience + amount
    
    -- Verificar se subiu de nível
    local newLevel = math.floor(playerEconomy[userId].experience / 100) + 1
    if newLevel > playerEconomy[userId].level then
        playerEconomy[userId].level = newLevel
        print("🎉", player.Name, "subiu para o nível", newLevel, "!")
    end
    
    print("⭐ +" .. amount .. " XP para", player.Name, "| Total:", playerEconomy[userId].experience)
    return true
end

-- Função para obter nível do jogador
local function getLevel(player)
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    return playerEconomy[userId] and playerEconomy[userId].level or 1
end

-- Função para obter estatísticas do jogador
local function getPlayerStats(player)
    local userId = player.UserId
    if not playerEconomy[userId] then
        loadPlayerEconomy(player)
    end
    
    return {
        coins = playerEconomy[userId].coins,
        gems = playerEconomy[userId].gems,
        experience = playerEconomy[userId].experience,
        level = playerEconomy[userId].level,
        totalSpent = playerEconomy[userId].totalSpent,
        totalEarned = playerEconomy[userId].totalEarned
    }
end

-- Função para obter ranking de moedas
local function getCoinsRanking()
    local players = Players:GetPlayers()
    local ranking = {}
    
    for _, player in pairs(players) do
        local userId = player.UserId
        if playerEconomy[userId] then
            table.insert(ranking, {
                name = player.Name,
                coins = playerEconomy[userId].coins,
                level = playerEconomy[userId].level
            })
        end
    end
    
    -- Ordenar por moedas (decrescente)
    table.sort(ranking, function(a, b)
        return a.coins > b.coins
    end)
    
    return ranking
end

-- Função para obter ranking de nível
local function getLevelRanking()
    local players = Players:GetPlayers()
    local ranking = {}
    
    for _, player in pairs(players) do
        local userId = player.UserId
        if playerEconomy[userId] then
            table.insert(ranking, {
                name = player.Name,
                level = playerEconomy[userId].level,
                experience = playerEconomy[userId].experience
            })
        end
    end
    
    -- Ordenar por nível (decrescente)
    table.sort(ranking, function(a, b)
        return a.level > b.level
    end)
    
    return ranking
end

-- Função para criar GUI de economia
local function createEconomyGUI()
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "EconomyGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 250, 0, 150)
    mainFrame.Position = UDim2.new(0, 20, 0, 20)
    mainFrame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    title.Text = "💰 ECONOMIA"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Cantos arredondados para título
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = title
    
    -- Moedas
    local coinsLabel = Instance.new("TextLabel")
    coinsLabel.Name = "CoinsLabel"
    coinsLabel.Size = UDim2.new(1, -10, 0, 25)
    coinsLabel.Position = UDim2.new(0, 5, 0, 35)
    coinsLabel.BackgroundTransparency = 1
    coinsLabel.Text = "💰 Moedas: 0"
    coinsLabel.TextColor3 = Color3.new(1, 1, 0)
    coinsLabel.TextScaled = true
    coinsLabel.TextXAlignment = Enum.TextXAlignment.Left
    coinsLabel.Font = Enum.Font.Gotham
    coinsLabel.Parent = mainFrame
    
    -- Gems
    local gemsLabel = Instance.new("TextLabel")
    gemsLabel.Name = "GemsLabel"
    gemsLabel.Size = UDim2.new(1, -10, 0, 25)
    gemsLabel.Position = UDim2.new(0, 5, 0, 60)
    gemsLabel.BackgroundTransparency = 1
    gemsLabel.Text = "💎 Gems: 0"
    gemsLabel.TextColor3 = Color3.new(0, 1, 1)
    gemsLabel.TextScaled = true
    gemsLabel.TextXAlignment = Enum.TextXAlignment.Left
    gemsLabel.Font = Enum.Font.Gotham
    gemsLabel.Parent = mainFrame
    
    -- Nível
    local levelLabel = Instance.new("TextLabel")
    levelLabel.Name = "LevelLabel"
    levelLabel.Size = UDim2.new(1, -10, 0, 25)
    levelLabel.Position = UDim2.new(0, 5, 0, 85)
    levelLabel.BackgroundTransparency = 1
    levelLabel.Text = "⭐ Nível: 1"
    levelLabel.TextColor3 = Color3.new(1, 0.5, 0)
    levelLabel.TextScaled = true
    levelLabel.TextXAlignment = Enum.TextXAlignment.Left
    levelLabel.Font = Enum.Font.Gotham
    levelLabel.Parent = mainFrame
    
    -- XP
    local xpLabel = Instance.new("TextLabel")
    xpLabel.Name = "XPLabel"
    xpLabel.Size = UDim2.new(1, -10, 0, 25)
    xpLabel.Position = UDim2.new(0, 5, 0, 110)
    xpLabel.BackgroundTransparency = 1
    xpLabel.Text = "⭐ XP: 0"
    xpLabel.TextColor3 = Color3.new(1, 0.5, 0)
    xpLabel.TextScaled = true
    xpLabel.TextXAlignment = Enum.TextXAlignment.Left
    xpLabel.Font = Enum.Font.Gotham
    xpLabel.Parent = mainFrame
    
    return mainFrame
end

-- Função para atualizar GUI de economia
local function updateEconomyGUI()
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local screenGui = playerGui:FindFirstChild("EconomyGUI")
    
    if not screenGui then return end
    
    local mainFrame = screenGui:FindFirstChild("MainFrame")
    if not mainFrame then return end
    
    local stats = getPlayerStats(player)
    
    -- Atualizar moedas
    local coinsLabel = mainFrame:FindFirstChild("CoinsLabel")
    if coinsLabel then
        coinsLabel.Text = "💰 Moedas: " .. stats.coins
    end
    
    -- Atualizar gems
    local gemsLabel = mainFrame:FindFirstChild("GemsLabel")
    if gemsLabel then
        gemsLabel.Text = "💎 Gems: " .. stats.gems
    end
    
    -- Atualizar nível
    local levelLabel = mainFrame:FindFirstChild("LevelLabel")
    if levelLabel then
        levelLabel.Text = "⭐ Nível: " .. stats.level
    end
    
    -- Atualizar XP
    local xpLabel = mainFrame:FindFirstChild("XPLabel")
    if xpLabel then
        xpLabel.Text = "⭐ XP: " .. stats.experience
    end
end

-- Inicialização
local function initialize()
    -- Carregar dados do jogador local
    loadPlayerEconomy(Players.LocalPlayer)
    
    -- Criar GUI
    createEconomyGUI()
    
    -- Atualizar GUI
    updateEconomyGUI()
    
    print("✅ Sistema de Economia carregado com sucesso!")
end

-- Loop principal para salvar dados
if CONFIG.AUTO_SAVE then
    spawn(function()
        while true do
            wait(CONFIG.SAVE_INTERVAL)
            for _, player in pairs(Players:GetPlayers()) do
                savePlayerEconomy(player)
            end
        end
    end)
end

-- Eventos
Players.PlayerAdded:Connect(function(player)
    loadPlayerEconomy(player)
end)

Players.PlayerRemoving:Connect(function(player)
    savePlayerEconomy(player)
    playerEconomy[player.UserId] = nil
end)

-- Expor funções para uso externo
_G.EconomySystem = {
    -- Moedas
    getCoins = getCoins,
    setCoins = setCoins,
    addCoins = addCoins,
    removeCoins = removeCoins,
    transferCoins = transferCoins,
    
    -- Gems
    getGems = getGems,
    addGems = addGems,
    removeGems = removeGems,
    
    -- Experiência e Nível
    getExperience = getExperience,
    addExperience = addExperience,
    getLevel = getLevel,
    
    -- Estatísticas
    getPlayerStats = getPlayerStats,
    getCoinsRanking = getCoinsRanking,
    getLevelRanking = getLevelRanking,
    
    -- GUI
    updateEconomyGUI = updateEconomyGUI
}

-- Inicializar
initialize()

-- Exemplo de uso: adicionar algumas moedas iniciais
spawn(function()
    wait(2)
    addCoins(Players.LocalPlayer, 1000)
    addGems(Players.LocalPlayer, 50)
    addExperience(Players.LocalPlayer, 200)
    updateEconomyGUI()
end)









