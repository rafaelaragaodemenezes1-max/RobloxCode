--[[
    Tycoon Simples - Geração Automática de Moedas
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema completo de tycoon que permite jogadores construírem máquinas geradoras de moedas
    Dependências: Players, TweenService, RunService
--]]

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

-- Configurações
local CONFIG = {
    MACHINE_TYPES = {
        BASIC = {
            name = "Máquina Básica",
            price = 100,
            income = 1,
            interval = 2, -- segundos
            color = Color3.new(0.2, 0.8, 0.2),
            size = Vector3.new(4, 4, 4)
        },
        ADVANCED = {
            name = "Máquina Avançada",
            price = 500,
            income = 5,
            interval = 1.5,
            color = Color3.new(0.2, 0.2, 0.8),
            size = Vector3.new(6, 6, 6)
        },
        PREMIUM = {
            name = "Máquina Premium",
            price = 2000,
            income = 20,
            interval = 1,
            color = Color3.new(0.8, 0.2, 0.8),
            size = Vector3.new(8, 8, 8)
        }
    },
    TYCOON_SIZE = 50, -- Tamanho da área do tycoon
    MACHINE_SPACING = 10, -- Espaçamento entre máquinas
    SOUND_IDS = {
        PURCHASE = "rbxasset://sounds/electronicpingshort.wav",
        INCOME = "rbxasset://sounds/button.wav",
        ERROR = "rbxasset://sounds/error.wav"
    }
}

-- Variáveis globais
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local tycoonGUI = nil
local playerCoins = 1000 -- Moedas iniciais
local playerMachines = {}
local tycoonSounds = {}
local tycoonArea = nil

-- Função para criar sons
local function createSounds()
    tycoonSounds.purchase = Instance.new("Sound")
    tycoonSounds.purchase.SoundId = CONFIG.SOUND_IDS.PURCHASE
    tycoonSounds.purchase.Volume = 0.7
    tycoonSounds.purchase.Parent = SoundService
    
    tycoonSounds.income = Instance.new("Sound")
    tycoonSounds.income.SoundId = CONFIG.SOUND_IDS.INCOME
    tycoonSounds.income.Volume = 0.3
    tycoonSounds.income.Parent = SoundService
    
    tycoonSounds.error = Instance.new("Sound")
    tycoonSounds.error.SoundId = CONFIG.SOUND_IDS.ERROR
    tycoonSounds.error.Volume = 0.5
    tycoonSounds.error.Parent = SoundService
end

-- Função para criar GUI do tycoon
local function createTycoonGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "TycoonGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 400, 0, 500)
    mainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
    mainFrame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = mainFrame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 50)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    title.Text = "🏭 TYCOON"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Cantos arredondados para título
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 15)
    titleCorner.Parent = title
    
    -- Informações do jogador
    local playerInfo = Instance.new("Frame")
    playerInfo.Name = "PlayerInfo"
    playerInfo.Size = UDim2.new(1, -20, 0, 60)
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
    coinsLabel.Size = UDim2.new(1, -10, 0, 30)
    coinsLabel.Position = UDim2.new(0, 5, 0, 5)
    coinsLabel.BackgroundTransparency = 1
    coinsLabel.Text = "💰 Moedas: 1000"
    coinsLabel.TextColor3 = Color3.new(1, 1, 0)
    coinsLabel.TextScaled = true
    coinsLabel.TextXAlignment = Enum.TextXAlignment.Left
    coinsLabel.Font = Enum.Font.GothamBold
    coinsLabel.Parent = playerInfo
    
    -- Renda por segundo
    local incomeLabel = Instance.new("TextLabel")
    incomeLabel.Name = "IncomeLabel"
    incomeLabel.Size = UDim2.new(1, -10, 0, 25)
    incomeLabel.Position = UDim2.new(0, 5, 0, 30)
    incomeLabel.BackgroundTransparency = 1
    incomeLabel.Text = "💸 Renda/s: 0"
    incomeLabel.TextColor3 = Color3.new(0, 1, 0)
    incomeLabel.TextScaled = true
    incomeLabel.TextXAlignment = Enum.TextXAlignment.Left
    incomeLabel.Font = Enum.Font.Gotham
    incomeLabel.Parent = playerInfo
    
    -- Lista de máquinas
    local machinesFrame = Instance.new("ScrollingFrame")
    machinesFrame.Name = "MachinesFrame"
    machinesFrame.Size = UDim2.new(1, -20, 1, -140)
    machinesFrame.Position = UDim2.new(0, 10, 0, 130)
    machinesFrame.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
    machinesFrame.BorderSizePixel = 0
    machinesFrame.ScrollBarThickness = 8
    machinesFrame.Parent = mainFrame
    
    -- Cantos arredondados para máquinas
    local machinesCorner = Instance.new("UICorner")
    machinesCorner.CornerRadius = UDim.new(0, 8)
    machinesCorner.Parent = machinesFrame
    
    -- Layout das máquinas
    local machinesList = Instance.new("UIListLayout")
    machinesList.SortOrder = Enum.SortOrder.LayoutOrder
    machinesList.Padding = UDim.new(0, 5)
    machinesList.Parent = machinesFrame
    
    -- Inicialmente oculto
    mainFrame.Visible = false
    
    return mainFrame
end

-- Função para criar botão de máquina
local function createMachineButton(machineType, parent)
    local machineData = CONFIG.MACHINE_TYPES[machineType]
    if not machineData then return nil end
    
    local button = Instance.new("TextButton")
    button.Name = machineType .. "Button"
    button.Size = UDim2.new(1, -10, 0, 80)
    button.BackgroundColor3 = machineData.color
    button.Text = ""
    button.Parent = parent
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button
    
    -- Nome da máquina
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.Size = UDim2.new(0, 200, 0, 25)
    nameLabel.Position = UDim2.new(0, 10, 0, 5)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = machineData.name
    nameLabel.TextColor3 = Color3.new(1, 1, 1)
    nameLabel.TextScaled = true
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = button
    
    -- Preço
    local priceLabel = Instance.new("TextLabel")
    priceLabel.Name = "PriceLabel"
    priceLabel.Size = UDim2.new(0, 200, 0, 20)
    priceLabel.Position = UDim2.new(0, 10, 0, 30)
    priceLabel.BackgroundTransparency = 1
    priceLabel.Text = "💰 Preço: " .. machineData.price
    priceLabel.TextColor3 = Color3.new(1, 1, 0)
    priceLabel.TextScaled = true
    priceLabel.TextXAlignment = Enum.TextXAlignment.Left
    priceLabel.Font = Enum.Font.Gotham
    priceLabel.Parent = button
    
    -- Renda
    local incomeLabel = Instance.new("TextLabel")
    incomeLabel.Name = "IncomeLabel"
    incomeLabel.Size = UDim2.new(0, 200, 0, 20)
    incomeLabel.Position = UDim2.new(0, 10, 0, 50)
    incomeLabel.BackgroundTransparency = 1
    incomeLabel.Text = "💸 Renda: " .. machineData.income .. "/s"
    incomeLabel.TextColor3 = Color3.new(0, 1, 0)
    incomeLabel.TextScaled = true
    incomeLabel.TextXAlignment = Enum.TextXAlignment.Left
    incomeLabel.Font = Enum.Font.Gotham
    incomeLabel.Parent = button
    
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
    buyButton.Parent = button
    
    -- Cantos arredondados para botão
    local buyCorner = Instance.new("UICorner")
    buyCorner.CornerRadius = UDim.new(0, 5)
    buyCorner.Parent = buyButton
    
    -- Conectar evento de compra
    buyButton.MouseButton1Click:Connect(function()
        buyMachine(machineType)
    end)
    
    return button
end

-- Função para comprar máquina
local function buyMachine(machineType)
    local machineData = CONFIG.MACHINE_TYPES[machineType]
    if not machineData then return end
    
    if playerCoins >= machineData.price then
        -- Deduzir moedas
        playerCoins = playerCoins - machineData.price
        
        -- Criar máquina
        local machine = createMachine(machineType)
        if machine then
            table.insert(playerMachines, machine)
            
            -- Tocar som de compra
            if tycoonSounds.purchase then
                tycoonSounds.purchase:Play()
            end
            
            print("✅ Máquina", machineData.name, "comprada por", machineData.price, "moedas")
        end
    else
        -- Tocar som de erro
        if tycoonSounds.error then
            tycoonSounds.error:Play()
        end
        
        print("❌ Moedas insuficientes! Preciso de", machineData.price, "moedas")
    end
    
    -- Atualizar GUI
    updateTycoonGUI()
end

-- Função para criar máquina
local function createMachine(machineType)
    local machineData = CONFIG.MACHINE_TYPES[machineType]
    if not machineData then return nil end
    
    local machine = Instance.new("Model")
    machine.Name = machineData.name
    machine.Parent = workspace
    
    -- Corpo da máquina
    local body = Instance.new("Part")
    body.Name = "Body"
    body.Size = machineData.size
    body.Position = Vector3.new(math.random(-CONFIG.TYCOON_SIZE/2, CONFIG.TYCOON_SIZE/2), 5, math.random(-CONFIG.TYCOON_SIZE/2, CONFIG.TYCOON_SIZE/2))
    body.Material = Enum.Material.Neon
    body.Color = machineData.color
    body.Anchored = true
    body.CanCollide = true
    body.Parent = machine
    
    -- Efeito de brilho
    local pointLight = Instance.new("PointLight")
    pointLight.Color = machineData.color
    pointLight.Brightness = 1
    pointLight.Range = 15
    pointLight.Parent = body
    
    -- Efeito de partículas
    local attachment = Instance.new("Attachment")
    attachment.Parent = body
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Lifetime = NumberRange.new(1, 2)
    particles.Rate = 20
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(2, 5)
    particles.Color = ColorSequence.new(machineData.color)
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    -- Iniciar geração de moedas
    startMachineIncome(machine, machineType)
    
    return machine
end

-- Função para iniciar geração de moedas da máquina
local function startMachineIncome(machine, machineType)
    local machineData = CONFIG.MACHINE_TYPES[machineType]
    if not machineData then return end
    
    spawn(function()
        while machine.Parent do
            wait(machineData.interval)
            
            if machine.Parent then
                -- Adicionar moedas
                playerCoins = playerCoins + machineData.income
                
                -- Tocar som de renda
                if tycoonSounds.income then
                    tycoonSounds.income:Play()
                end
                
                -- Atualizar GUI
                updateTycoonGUI()
                
                -- Criar efeito visual de moeda
                createCoinEffect(machine)
            end
        end
    end)
end

-- Função para criar efeito visual de moeda
local function createCoinEffect(machine)
    local body = machine:FindFirstChild("Body")
    if not body then return end
    
    -- Criar moeda visual
    local coin = Instance.new("Part")
    coin.Name = "CoinEffect"
    coin.Size = Vector3.new(0.5, 0.5, 0.1)
    coin.Position = body.Position + Vector3.new(0, 2, 0)
    coin.Material = Enum.Material.Neon
    coin.Color = Color3.new(1, 1, 0)
    coin.CanCollide = false
    coin.Anchored = true
    coin.Parent = workspace
    
    -- Animação da moeda
    local coinTween = TweenService:Create(
        coin,
        TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            Position = coin.Position + Vector3.new(0, 5, 0),
            Transparency = 1
        }
    )
    
    coinTween:Play()
    
    -- Remover moeda após animação
    coinTween.Completed:Connect(function()
        coin:Destroy()
    end)
end

-- Função para atualizar GUI
local function updateTycoonGUI()
    if not tycoonGUI then return end
    
    local playerInfo = tycoonGUI:FindFirstChild("PlayerInfo")
    if not playerInfo then return end
    
    -- Atualizar moedas
    local coinsLabel = playerInfo:FindFirstChild("CoinsLabel")
    if coinsLabel then
        coinsLabel.Text = "💰 Moedas: " .. playerCoins
    end
    
    -- Calcular renda total
    local totalIncome = 0
    for _, machine in pairs(playerMachines) do
        local machineType = machine.Name
        local machineData = CONFIG.MACHINE_TYPES[machineType]
        if machineData then
            totalIncome = totalIncome + machineData.income
        end
    end
    
    -- Atualizar renda
    local incomeLabel = playerInfo:FindFirstChild("IncomeLabel")
    if incomeLabel then
        incomeLabel.Text = "💸 Renda/s: " .. totalIncome
    end
end

-- Função para mostrar/ocultar tycoon
local function toggleTycoon()
    if not tycoonGUI then return end
    
    tycoonGUI.Visible = not tycoonGUI.Visible
end

-- Função para obter moedas
local function getCoins()
    return playerCoins
end

-- Função para obter máquinas
local function getMachines()
    return playerMachines
end

-- Inicialização
local function initialize()
    -- Criar sons
    createSounds()
    
    -- Criar GUI
    tycoonGUI = createTycoonGUI()
    
    -- Criar botões de máquinas
    local machinesFrame = tycoonGUI:FindFirstChild("MachinesFrame")
    if machinesFrame then
        for machineType, _ in pairs(CONFIG.MACHINE_TYPES) do
            createMachineButton(machineType, machinesFrame)
        end
    end
    
    -- Atualizar GUI
    updateTycoonGUI()
    
    print("✅ Sistema de Tycoon carregado com sucesso!")
end

-- Expor funções para uso externo
_G.TycoonSystem = {
    toggleTycoon = toggleTycoon,
    buyMachine = buyMachine,
    createMachine = createMachine,
    getCoins = getCoins,
    getMachines = getMachines
}

-- Inicializar
initialize()

-- Exemplo de uso: mostrar tycoon após 2 segundos
spawn(function()
    wait(2)
    toggleTycoon()
end)









