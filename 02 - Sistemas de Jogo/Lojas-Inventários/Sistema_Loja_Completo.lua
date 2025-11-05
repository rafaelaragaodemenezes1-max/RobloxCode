--[[
    Sistema de Loja Completo
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema completo de loja para compra de itens com moedas do jogo
    Dependências: Players, ReplicatedStorage, TweenService
--]]

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

-- Configurações
local CONFIG = {
    PURCHASE_SOUND_ID = "rbxasset://sounds/electronicpingshort.wav",
    ERROR_SOUND_ID = "rbxasset://sounds/error.wav",
    ANIMATION_DURATION = 0.3,
    SHOP_ITEMS = {
        {
            id = "sword_001",
            name = "Espada de Ferro",
            description = "Uma espada básica de ferro",
            price = 100,
            icon = "⚔️",
            category = "Weapons"
        },
        {
            id = "shield_001",
            name = "Escudo de Madeira",
            description = "Escudo resistente de madeira",
            price = 75,
            icon = "🛡️",
            category = "Defense"
        },
        {
            id = "potion_001",
            name = "Poção de Cura",
            description = "Restaura 50 de vida",
            price = 25,
            icon = "🧪",
            category = "Consumables"
        },
        {
            id = "armor_001",
            name = "Armadura de Couro",
            description = "Armadura leve de couro",
            price = 150,
            icon = "🦺",
            category = "Armor"
        },
        {
            id = "gem_001",
            name = "Gema Rara",
            description = "Uma gema rara e valiosa",
            price = 500,
            icon = "💎",
            category = "Special"
        }
    }
}

-- Variáveis globais
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local shopGUI = nil
local playerInventory = {}
local playerCoins = 0
local purchaseSound = nil
local errorSound = nil

-- Função para criar sons
local function createSounds()
    purchaseSound = Instance.new("Sound")
    purchaseSound.SoundId = CONFIG.PURCHASE_SOUND_ID
    purchaseSound.Volume = 0.7
    purchaseSound.Parent = SoundService
    
    errorSound = Instance.new("Sound")
    errorSound.SoundId = CONFIG.ERROR_SOUND_ID
    errorSound.Volume = 0.5
    errorSound.Parent = SoundService
end

-- Função para criar GUI da loja
local function createShopGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ShopGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 600, 0, 500)
    mainFrame.Position = UDim2.new(0.5, -300, 0.5, -250)
    mainFrame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = mainFrame
    
    -- Sombra
    local shadow = Instance.new("Frame")
    shadow.Name = "Shadow"
    shadow.Size = UDim2.new(1, 6, 1, 6)
    shadow.Position = UDim2.new(0, -3, 0, -3)
    shadow.BackgroundColor3 = Color3.new(0, 0, 0)
    shadow.BackgroundTransparency = 0.7
    shadow.ZIndex = mainFrame.ZIndex - 1
    shadow.Parent = screenGui
    
    -- Cantos arredondados para sombra
    local shadowCorner = Instance.new("UICorner")
    shadowCorner.CornerRadius = UDim.new(0, 15)
    shadowCorner.Parent = shadow
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 50)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    title.Text = "🛒 LOJA DE ITENS"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Cantos arredondados para título
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 15)
    titleCorner.Parent = title
    
    -- Botão de fechar
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 30, 0, 30)
    closeButton.Position = UDim2.new(1, -40, 0, 10)
    closeButton.BackgroundColor3 = Color3.new(1, 0, 0)
    closeButton.Text = "✕"
    closeButton.TextColor3 = Color3.new(1, 1, 1)
    closeButton.TextScaled = true
    closeButton.Font = Enum.Font.GothamBold
    closeButton.Parent = mainFrame
    
    -- Cantos arredondados para botão fechar
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 5)
    closeCorner.Parent = closeButton
    
    -- Informações do jogador
    local playerInfo = Instance.new("Frame")
    playerInfo.Name = "PlayerInfo"
    playerInfo.Size = UDim2.new(1, -20, 0, 40)
    playerInfo.Position = UDim2.new(0, 10, 0, 60)
    playerInfo.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    playerInfo.BorderSizePixel = 0
    playerInfo.Parent = mainFrame
    
    -- Cantos arredondados para info do jogador
    local infoCorner = Instance.new("UICorner")
    infoCorner.CornerRadius = UDim.new(0, 8)
    infoCorner.Parent = playerInfo
    
    -- Moedas do jogador
    local coinsLabel = Instance.new("TextLabel")
    coinsLabel.Name = "CoinsLabel"
    coinsLabel.Size = UDim2.new(0, 150, 1, 0)
    coinsLabel.Position = UDim2.new(0, 10, 0, 0)
    coinsLabel.BackgroundTransparency = 1
    coinsLabel.Text = "💰 Moedas: 0"
    coinsLabel.TextColor3 = Color3.new(1, 1, 0)
    coinsLabel.TextScaled = true
    coinsLabel.TextXAlignment = Enum.TextXAlignment.Left
    coinsLabel.Font = Enum.Font.GothamBold
    coinsLabel.Parent = playerInfo
    
    -- Categorias
    local categoriesFrame = Instance.new("Frame")
    categoriesFrame.Name = "CategoriesFrame"
    categoriesFrame.Size = UDim2.new(1, -20, 0, 40)
    categoriesFrame.Position = UDim2.new(0, 10, 0, 110)
    categoriesFrame.BackgroundTransparency = 1
    categoriesFrame.Parent = mainFrame
    
    -- Lista de categorias
    local categoriesList = Instance.new("UIListLayout")
    categoriesList.FillDirection = Enum.FillDirection.Horizontal
    categoriesList.HorizontalAlignment = Enum.HorizontalAlignment.Left
    categoriesList.Padding = UDim.new(0, 5)
    categoriesList.Parent = categoriesFrame
    
    -- Itens da loja
    local itemsFrame = Instance.new("ScrollingFrame")
    itemsFrame.Name = "ItemsFrame"
    itemsFrame.Size = UDim2.new(1, -20, 1, -160)
    itemsFrame.Position = UDim2.new(0, 10, 0, 160)
    itemsFrame.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
    itemsFrame.BorderSizePixel = 0
    itemsFrame.ScrollBarThickness = 8
    itemsFrame.Parent = mainFrame
    
    -- Cantos arredondados para itens
    local itemsCorner = Instance.new("UICorner")
    itemsCorner.CornerRadius = UDim.new(0, 8)
    itemsCorner.Parent = itemsFrame
    
    -- Layout dos itens
    local itemsList = Instance.new("UIListLayout")
    itemsList.SortOrder = Enum.SortOrder.LayoutOrder
    itemsList.Padding = UDim.new(0, 5)
    itemsList.Parent = itemsFrame
    
    -- Inicialmente oculto
    mainFrame.Visible = false
    
    return mainFrame
end

-- Função para criar botão de categoria
local function createCategoryButton(category, parent)
    local button = Instance.new("TextButton")
    button.Name = category
    button.Size = UDim2.new(0, 100, 1, 0)
    button.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    button.Text = category
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextScaled = true
    button.Font = Enum.Font.Gotham
    button.Parent = parent
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = button
    
    -- Efeito hover
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = Color3.new(0.4, 0.4, 0.4)}):Play()
    end)
    
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)}):Play()
    end)
    
    return button
end

-- Função para criar item da loja
local function createShopItem(item, parent)
    local itemFrame = Instance.new("Frame")
    itemFrame.Name = item.id
    itemFrame.Size = UDim2.new(1, -10, 0, 80)
    itemFrame.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    itemFrame.BorderSizePixel = 0
    itemFrame.Parent = parent
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = itemFrame
    
    -- Ícone do item
    local icon = Instance.new("TextLabel")
    icon.Name = "Icon"
    icon.Size = UDim2.new(0, 60, 1, 0)
    icon.Position = UDim2.new(0, 10, 0, 0)
    icon.BackgroundTransparency = 1
    icon.Text = item.icon
    icon.TextColor3 = Color3.new(1, 1, 1)
    icon.TextScaled = true
    icon.Font = Enum.Font.GothamBold
    icon.Parent = itemFrame
    
    -- Nome do item
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.Size = UDim2.new(0, 200, 0, 25)
    nameLabel.Position = UDim2.new(0, 80, 0, 5)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = item.name
    nameLabel.TextColor3 = Color3.new(1, 1, 1)
    nameLabel.TextScaled = true
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = itemFrame
    
    -- Descrição do item
    local descLabel = Instance.new("TextLabel")
    descLabel.Name = "DescLabel"
    descLabel.Size = UDim2.new(0, 200, 0, 20)
    descLabel.Position = UDim2.new(0, 80, 0, 30)
    descLabel.BackgroundTransparency = 1
    descLabel.Text = item.description
    descLabel.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    descLabel.TextScaled = true
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.Font = Enum.Font.Gotham
    descLabel.Parent = itemFrame
    
    -- Preço
    local priceLabel = Instance.new("TextLabel")
    priceLabel.Name = "PriceLabel"
    priceLabel.Size = UDim2.new(0, 100, 0, 25)
    priceLabel.Position = UDim2.new(0, 80, 0, 50)
    priceLabel.BackgroundTransparency = 1
    priceLabel.Text = "💰 " .. item.price
    priceLabel.TextColor3 = Color3.new(1, 1, 0)
    priceLabel.TextScaled = true
    priceLabel.TextXAlignment = Enum.TextXAlignment.Left
    priceLabel.Font = Enum.Font.GothamBold
    priceLabel.Parent = itemFrame
    
    -- Botão de compra
    local buyButton = Instance.new("TextButton")
    buyButton.Name = "BuyButton"
    buyButton.Size = UDim2.new(0, 80, 0, 30)
    buyButton.Position = UDim2.new(1, -90, 0, 25)
    buyButton.BackgroundColor3 = Color3.new(0, 0.5, 0)
    buyButton.Text = "Comprar"
    buyButton.TextColor3 = Color3.new(1, 1, 1)
    buyButton.TextScaled = true
    buyButton.Font = Enum.Font.GothamBold
    buyButton.Parent = itemFrame
    
    -- Cantos arredondados para botão
    local buyCorner = Instance.new("UICorner")
    buyCorner.CornerRadius = UDim.new(0, 5)
    buyCorner.Parent = buyButton
    
    -- Efeito hover para botão
    buyButton.MouseEnter:Connect(function()
        TweenService:Create(buyButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.new(0, 0.7, 0)}):Play()
    end)
    
    buyButton.MouseLeave:Connect(function()
        TweenService:Create(buyButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.new(0, 0.5, 0)}):Play()
    end)
    
    -- Conectar evento de compra
    buyButton.MouseButton1Click:Connect(function()
        buyItem(item)
    end)
    
    return itemFrame
end

-- Função para comprar item
local function buyItem(item)
    if playerCoins >= item.price then
        -- Deduzir moedas
        playerCoins = playerCoins - item.price
        
        -- Adicionar ao inventário
        if not playerInventory[item.id] then
            playerInventory[item.id] = 0
        end
        playerInventory[item.id] = playerInventory[item.id] + 1
        
        -- Tocar som de compra
        if purchaseSound then
            purchaseSound:Play()
        end
        
        -- Atualizar GUI
        updatePlayerInfo()
        
        print("✅ Comprou:", item.name, "por", item.price, "moedas")
    else
        -- Tocar som de erro
        if errorSound then
            errorSound:Play()
        end
        
        print("❌ Moedas insuficientes! Preciso de", item.price, "moedas")
    end
end

-- Função para atualizar informações do jogador
local function updatePlayerInfo()
    if not shopGUI then return end
    
    local playerInfo = shopGUI:FindFirstChild("PlayerInfo")
    if not playerInfo then return end
    
    local coinsLabel = playerInfo:FindFirstChild("CoinsLabel")
    if coinsLabel then
        coinsLabel.Text = "💰 Moedas: " .. playerCoins
    end
end

-- Função para mostrar/ocultar loja
local function toggleShop()
    if not shopGUI then return end
    
    shopGUI.Visible = not shopGUI.Visible
    
    if shopGUI.Visible then
        -- Animação de entrada
        shopGUI.Size = UDim2.new(0, 0, 0, 0)
        shopGUI.Position = UDim2.new(0.5, 0, 0.5, 0)
        
        local tween = TweenService:Create(
            shopGUI,
            TweenInfo.new(CONFIG.ANIMATION_DURATION, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            {
                Size = UDim2.new(0, 600, 0, 500),
                Position = UDim2.new(0.5, -300, 0.5, -250)
            }
        )
        tween:Play()
    end
end

-- Função para adicionar moedas
local function addCoins(amount)
    playerCoins = playerCoins + amount
    updatePlayerInfo()
    print("💰 +" .. amount .. " moedas! Total: " .. playerCoins)
end

-- Função para obter inventário
local function getInventory()
    return playerInventory
end

-- Função para obter moedas
local function getCoins()
    return playerCoins
end

-- Inicialização
local function initialize()
    -- Criar sons
    createSounds()
    
    -- Criar GUI
    shopGUI = createShopGUI()
    
    -- Criar categorias
    local categories = {"All", "Weapons", "Defense", "Consumables", "Armor", "Special"}
    local categoriesFrame = shopGUI:FindFirstChild("CategoriesFrame")
    
    for _, category in ipairs(categories) do
        local button = createCategoryButton(category, categoriesFrame)
        
        -- Conectar evento de filtro
        button.MouseButton1Click:Connect(function()
            filterItems(category)
        end)
    end
    
    -- Criar itens da loja
    local itemsFrame = shopGUI:FindFirstChild("ItemsFrame")
    for _, item in ipairs(CONFIG.SHOP_ITEMS) do
        createShopItem(item, itemsFrame)
    end
    
    -- Conectar botão de fechar
    local closeButton = shopGUI:FindFirstChild("CloseButton")
    closeButton.MouseButton1Click:Connect(function()
        shopGUI.Visible = false
    end)
    
    -- Atualizar informações do jogador
    updatePlayerInfo()
    
    print("✅ Sistema de Loja carregado com sucesso!")
end

-- Função para filtrar itens por categoria
local function filterItems(category)
    local itemsFrame = shopGUI:FindFirstChild("ItemsFrame")
    if not itemsFrame then return end
    
    -- Limpar itens atuais
    for _, child in pairs(itemsFrame:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "UIListLayout" then
            child:Destroy()
        end
    end
    
    -- Adicionar itens filtrados
    for _, item in ipairs(CONFIG.SHOP_ITEMS) do
        if category == "All" or item.category == category then
            createShopItem(item, itemsFrame)
        end
    end
end

-- Expor funções para uso externo
_G.ShopSystem = {
    toggleShop = toggleShop,
    addCoins = addCoins,
    getInventory = getInventory,
    getCoins = getCoins,
    buyItem = buyItem
}

-- Inicializar
initialize()

-- Exemplo de uso: adicionar algumas moedas iniciais
addCoins(1000)









