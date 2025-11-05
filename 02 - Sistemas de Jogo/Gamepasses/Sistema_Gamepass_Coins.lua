--[[
    Sistema de Gamepasses - Moedas Duplas
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema de gamepasses que dobra a quantidade de moedas coletadas
    Dependências: Players, MarketplaceService, ReplicatedStorage
--]]

-- Services
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

-- Configurações
local CONFIG = {
    GAMEPASS_ID = 123456789, -- Substitua pelo ID real do gamepass
    DATASTORE_NAME = "GamepassData",
    DOUBLE_COINS_MULTIPLIER = 2,
    VIP_MULTIPLIER = 1.5,
    SAVE_INTERVAL = 30 -- Salvar a cada 30 segundos
}

-- Variáveis globais
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local gamepassData = {}
local lastSaveTime = 0

-- DataStore
local gamepassDataStore = DataStoreService:GetDataStore(CONFIG.DATASTORE_NAME)

-- Função para verificar se jogador possui gamepass
local function hasGamepass(player, gamepassId)
    local success, hasPass = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamepassId)
    end)
    
    if success then
        return hasPass
    else
        warn("Erro ao verificar gamepass para", player.Name)
        return false
    end
end

-- Função para carregar dados do gamepass
local function loadGamepassData(player)
    local success, data = pcall(function()
        return gamepassDataStore:GetAsync(player.UserId)
    end)
    
    if success and data then
        gamepassData[player.UserId] = data
    else
        -- Dados padrão
        gamepassData[player.UserId] = {
            doubleCoins = false,
            vip = false,
            lastCheck = 0
        }
    end
end

-- Função para salvar dados do gamepass
local function saveGamepassData(player)
    local userId = player.UserId
    if not gamepassData[userId] then return end
    
    local success = pcall(function()
        gamepassDataStore:SetAsync(userId, gamepassData[userId])
    end)
    
    if not success then
        warn("Erro ao salvar dados do gamepass para", player.Name)
    end
end

-- Função para verificar gamepasses do jogador
local function checkPlayerGamepasses(player)
    local userId = player.UserId
    if not gamepassData[userId] then return end
    
    -- Verificar gamepass de moedas duplas
    local hasDoubleCoins = hasGamepass(player, CONFIG.GAMEPASS_ID)
    gamepassData[userId].doubleCoins = hasDoubleCoins
    
    -- Verificar VIP (exemplo adicional)
    local hasVIP = hasGamepass(player, CONFIG.GAMEPASS_ID + 1) -- Assumindo que VIP é o próximo ID
    gamepassData[userId].vip = hasVIP
    
    -- Atualizar timestamp
    gamepassData[userId].lastCheck = tick()
    
    print("Gamepasses verificados para", player.Name)
    print("- Moedas Duplas:", hasDoubleCoins)
    print("- VIP:", hasVIP)
end

-- Função para aplicar multiplicador de moedas
local function applyCoinMultiplier(player, baseAmount)
    local userId = player.UserId
    if not gamepassData[userId] then return baseAmount end
    
    local multiplier = 1
    
    -- Aplicar multiplicador de moedas duplas
    if gamepassData[userId].doubleCoins then
        multiplier = multiplier * CONFIG.DOUBLE_COINS_MULTIPLIER
    end
    
    -- Aplicar multiplicador VIP
    if gamepassData[userId].vip then
        multiplier = multiplier * CONFIG.VIP_MULTIPLIER
    end
    
    local finalAmount = math.floor(baseAmount * multiplier)
    
    if multiplier > 1 then
        print("💰 Multiplicador aplicado:", multiplier .. "x")
        print("💰 Moedas base:", baseAmount, "→ Final:", finalAmount)
    end
    
    return finalAmount
end

-- Função para criar GUI de gamepasses
local function createGamepassGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "GamepassGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 300, 0, 200)
    mainFrame.Position = UDim2.new(0, 20, 1, -220)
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
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    title.Text = "🎫 GAMEPASSES"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Cantos arredondados para título
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = title
    
    -- Status das moedas duplas
    local doubleCoinsStatus = Instance.new("TextLabel")
    doubleCoinsStatus.Name = "DoubleCoinsStatus"
    doubleCoinsStatus.Size = UDim2.new(1, -20, 0, 30)
    doubleCoinsStatus.Position = UDim2.new(0, 10, 0, 50)
    doubleCoinsStatus.BackgroundTransparency = 1
    doubleCoinsStatus.Text = "💰 Moedas Duplas: ❌"
    doubleCoinsStatus.TextColor3 = Color3.new(1, 0, 0)
    doubleCoinsStatus.TextScaled = true
    doubleCoinsStatus.TextXAlignment = Enum.TextXAlignment.Left
    doubleCoinsStatus.Font = Enum.Font.Gotham
    doubleCoinsStatus.Parent = mainFrame
    
    -- Status VIP
    local vipStatus = Instance.new("TextLabel")
    vipStatus.Name = "VIPStatus"
    vipStatus.Size = UDim2.new(1, -20, 0, 30)
    vipStatus.Position = UDim2.new(0, 10, 0, 85)
    vipStatus.BackgroundTransparency = 1
    vipStatus.Text = "👑 VIP: ❌"
    vipStatus.TextColor3 = Color3.new(1, 0, 0)
    vipStatus.TextScaled = true
    vipStatus.TextXAlignment = Enum.TextXAlignment.Left
    vipStatus.Font = Enum.Font.Gotham
    vipStatus.Parent = mainFrame
    
    -- Botão para comprar gamepass
    local buyButton = Instance.new("TextButton")
    buyButton.Name = "BuyButton"
    buyButton.Size = UDim2.new(0, 120, 0, 30)
    buyButton.Position = UDim2.new(0, 10, 0, 130)
    buyButton.BackgroundColor3 = Color3.new(0, 0.5, 0)
    buyButton.Text = "Comprar Gamepass"
    buyButton.TextColor3 = Color3.new(1, 1, 1)
    buyButton.TextScaled = true
    buyButton.Font = Enum.Font.GothamBold
    buyButton.Parent = mainFrame
    
    -- Cantos arredondados para botão
    local buyCorner = Instance.new("UICorner")
    buyCorner.CornerRadius = UDim.new(0, 5)
    buyCorner.Parent = buyButton
    
    -- Botão para verificar gamepasses
    local checkButton = Instance.new("TextButton")
    checkButton.Name = "CheckButton"
    checkButton.Size = UDim2.new(0, 120, 0, 30)
    checkButton.Position = UDim2.new(0, 140, 0, 130)
    checkButton.BackgroundColor3 = Color3.new(0, 0, 0.5)
    checkButton.Text = "Verificar"
    checkButton.TextColor3 = Color3.new(1, 1, 1)
    checkButton.TextScaled = true
    checkButton.Font = Enum.Font.GothamBold
    checkButton.Parent = mainFrame
    
    -- Cantos arredondados para botão
    local checkCorner = Instance.new("UICorner")
    checkCorner.CornerRadius = UDim.new(0, 5)
    checkCorner.Parent = checkButton
    
    -- Conectar eventos dos botões
    buyButton.MouseButton1Click:Connect(function()
        promptGamepassPurchase()
    end)
    
    checkButton.MouseButton1Click:Connect(function()
        checkPlayerGamepasses(player)
        updateGamepassGUI()
    end)
    
    return mainFrame
end

-- Função para atualizar GUI de gamepasses
local function updateGamepassGUI()
    local screenGui = playerGui:FindFirstChild("GamepassGUI")
    if not screenGui then return end
    
    local mainFrame = screenGui:FindFirstChild("MainFrame")
    if not mainFrame then return end
    
    local userId = player.UserId
    if not gamepassData[userId] then return end
    
    -- Atualizar status das moedas duplas
    local doubleCoinsStatus = mainFrame:FindFirstChild("DoubleCoinsStatus")
    if doubleCoinsStatus then
        if gamepassData[userId].doubleCoins then
            doubleCoinsStatus.Text = "💰 Moedas Duplas: ✅"
            doubleCoinsStatus.TextColor3 = Color3.new(0, 1, 0)
        else
            doubleCoinsStatus.Text = "💰 Moedas Duplas: ❌"
            doubleCoinsStatus.TextColor3 = Color3.new(1, 0, 0)
        end
    end
    
    -- Atualizar status VIP
    local vipStatus = mainFrame:FindFirstChild("VIPStatus")
    if vipStatus then
        if gamepassData[userId].vip then
            vipStatus.Text = "👑 VIP: ✅"
            vipStatus.TextColor3 = Color3.new(0, 1, 0)
        else
            vipStatus.Text = "👑 VIP: ❌"
            vipStatus.TextColor3 = Color3.new(1, 0, 0)
        end
    end
end

-- Função para solicitar compra do gamepass
local function promptGamepassPurchase()
    local success = pcall(function()
        MarketplaceService:PromptGamePassPurchase(player, CONFIG.GAMEPASS_ID)
    end)
    
    if not success then
        warn("Erro ao abrir prompt de compra do gamepass")
    end
end

-- Função para processar compra do gamepass
local function processGamepassPurchase(player, gamepassId)
    if gamepassId == CONFIG.GAMEPASS_ID then
        -- Atualizar dados do jogador
        local userId = player.UserId
        if not gamepassData[userId] then
            gamepassData[userId] = {}
        end
        
        gamepassData[userId].doubleCoins = true
        gamepassData[userId].lastCheck = tick()
        
        -- Salvar dados
        saveGamepassData(player)
        
        -- Atualizar GUI
        updateGamepassGUI()
        
        print("✅ Gamepass de Moedas Duplas ativado para", player.Name)
    end
end

-- Função para obter multiplicador de moedas
local function getCoinMultiplier(player)
    local userId = player.UserId
    if not gamepassData[userId] then return 1 end
    
    local multiplier = 1
    
    if gamepassData[userId].doubleCoins then
        multiplier = multiplier * CONFIG.DOUBLE_COINS_MULTIPLIER
    end
    
    if gamepassData[userId].vip then
        multiplier = multiplier * CONFIG.VIP_MULTIPLIER
    end
    
    return multiplier
end

-- Função para verificar se jogador tem gamepass específico
local function hasSpecificGamepass(player, gamepassType)
    local userId = player.UserId
    if not gamepassData[userId] then return false end
    
    if gamepassType == "doubleCoins" then
        return gamepassData[userId].doubleCoins
    elseif gamepassType == "vip" then
        return gamepassData[userId].vip
    end
    
    return false
end

-- Inicialização
local function initialize()
    -- Carregar dados do jogador
    loadGamepassData(player)
    
    -- Verificar gamepasses
    checkPlayerGamepasses(player)
    
    -- Criar GUI
    createGamepassGUI()
    
    -- Atualizar GUI
    updateGamepassGUI()
    
    print("✅ Sistema de Gamepasses carregado com sucesso!")
end

-- Loop principal para salvar dados
spawn(function()
    while true do
        wait(CONFIG.SAVE_INTERVAL)
        saveGamepassData(player)
    end
end)

-- Eventos
Players.PlayerAdded:Connect(function(newPlayer)
    loadGamepassData(newPlayer)
    checkPlayerGamepasses(newPlayer)
end)

Players.PlayerRemoving:Connect(function(leavingPlayer)
    saveGamepassData(leavingPlayer)
    gamepassData[leavingPlayer.UserId] = nil
end)

-- Conectar evento de compra do gamepass
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamepassId, wasPurchased)
    if wasPurchased then
        processGamepassPurchase(player, gamepassId)
    end
end)

-- Expor funções para uso externo
_G.GamepassSystem = {
    applyCoinMultiplier = applyCoinMultiplier,
    getCoinMultiplier = getCoinMultiplier,
    hasSpecificGamepass = hasSpecificGamepass,
    checkPlayerGamepasses = checkPlayerGamepasses,
    promptGamepassPurchase = promptGamepassPurchase
}

-- Inicializar
initialize()









