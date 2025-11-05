--[[
    Contador de Moedas em Tempo Real
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema completo de contagem e exibição de moedas coletadas em tempo real
    Dependências: Players, ReplicatedStorage, TweenService
--]]

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

-- Configurações
local CONFIG = {
    COIN_SOUND_ID = "rbxasset://sounds/electronicpingshort.wav",
    ANIMATION_DURATION = 0.5,
    UPDATE_INTERVAL = 0.1,
    PULSE_SCALE = 1.2
}

-- Variáveis globais
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local coins = 0
local coinGUI = nil
local coinSound = nil

-- Função para criar o som de moeda
local function createCoinSound()
    coinSound = Instance.new("Sound")
    coinSound.SoundId = CONFIG.COIN_SOUND_ID
    coinSound.Volume = 0.5
    coinSound.Parent = SoundService
end

-- Função para criar a GUI do contador
local function createCoinGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "CoinCounterGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 200, 0, 60)
    mainFrame.Position = UDim2.new(0, 20, 0, 20)
    mainFrame.BackgroundColor3 = Color3.new(0, 0, 0)
    mainFrame.BackgroundTransparency = 0.3
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = mainFrame
    
    -- Sombra
    local shadow = Instance.new("Frame")
    shadow.Name = "Shadow"
    shadow.Size = UDim2.new(1, 4, 1, 4)
    shadow.Position = UDim2.new(0, -2, 0, -2)
    shadow.BackgroundColor3 = Color3.new(0, 0, 0)
    shadow.BackgroundTransparency = 0.7
    shadow.ZIndex = mainFrame.ZIndex - 1
    shadow.Parent = screenGui
    
    -- Cantos arredondados para sombra
    local shadowCorner = Instance.new("UICorner")
    shadowCorner.CornerRadius = UDim.new(0, 15)
    shadowCorner.Parent = shadow
    
    -- Ícone de moeda
    local coinIcon = Instance.new("TextLabel")
    coinIcon.Name = "CoinIcon"
    coinIcon.Size = UDim2.new(0, 40, 1, 0)
    coinIcon.Position = UDim2.new(0, 10, 0, 0)
    coinIcon.BackgroundTransparency = 1
    coinIcon.Text = "💰"
    coinIcon.TextColor3 = Color3.new(1, 1, 0)
    coinIcon.TextScaled = true
    coinIcon.Font = Enum.Font.GothamBold
    coinIcon.Parent = mainFrame
    
    -- Texto do contador
    local coinText = Instance.new("TextLabel")
    coinText.Name = "CoinText"
    coinText.Size = UDim2.new(1, -60, 1, 0)
    coinText.Position = UDim2.new(0, 50, 0, 0)
    coinText.BackgroundTransparency = 1
    coinText.Text = "Moedas: 0"
    coinText.TextColor3 = Color3.new(1, 1, 1)
    coinText.TextScaled = true
    coinText.TextXAlignment = Enum.TextXAlignment.Left
    coinText.Font = Enum.Font.GothamBold
    coinText.Parent = mainFrame
    
    -- Efeito de brilho
    local glow = Instance.new("Frame")
    glow.Name = "Glow"
    glow.Size = UDim2.new(1, 0, 1, 0)
    glow.BackgroundColor3 = Color3.new(1, 1, 0)
    glow.BackgroundTransparency = 0.8
    glow.BorderSizePixel = 0
    glow.ZIndex = mainFrame.ZIndex + 1
    glow.Parent = mainFrame
    
    -- Cantos arredondados para brilho
    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(0, 15)
    glowCorner.Parent = glow
    
    -- Gradiente para o brilho
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.new(1, 1, 0))
    }
    gradient.Rotation = 45
    gradient.Parent = glow
    
    -- Inicialmente ocultar o brilho
    glow.Visible = false
    
    return mainFrame
end

-- Função para atualizar o contador
local function updateCounter()
    if not coinGUI then return end
    
    local coinText = coinGUI:FindFirstChild("CoinText")
    if coinText then
        coinText.Text = "Moedas: " .. coins
    end
end

-- Função para animar o contador
local function animateCounter()
    if not coinGUI then return end
    
    local glow = coinGUI:FindFirstChild("Glow")
    if not glow then return end
    
    -- Mostrar brilho
    glow.Visible = true
    
    -- Animação de escala
    local scaleInfo = TweenInfo.new(
        CONFIG.ANIMATION_DURATION / 2,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    
    local scaleTween = TweenService:Create(
        coinGUI,
        scaleInfo,
        {Size = UDim2.new(0, 200 * CONFIG.PULSE_SCALE, 0, 60 * CONFIG.PULSE_SCALE)}
    )
    
    -- Animação de transparência do brilho
    local glowInfo = TweenInfo.new(
        CONFIG.ANIMATION_DURATION,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    
    local glowTween = TweenService:Create(
        glow,
        glowInfo,
        {BackgroundTransparency = 1}
    )
    
    -- Executar animações
    scaleTween:Play()
    glowTween:Play()
    
    -- Voltar ao tamanho normal
    local returnScaleInfo = TweenInfo.new(
        CONFIG.ANIMATION_DURATION / 2,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.In
    )
    
    local returnTween = TweenService:Create(
        coinGUI,
        returnScaleInfo,
        {Size = UDim2.new(0, 200, 0, 60)}
    )
    
    -- Aguardar e executar retorno
    scaleTween.Completed:Connect(function()
        returnTween:Play()
    end)
    
    -- Ocultar brilho após animação
    glowTween.Completed:Connect(function()
        glow.Visible = false
        glow.BackgroundTransparency = 0.8
    end)
end

-- Função para tocar som de moeda
local function playCoinSound()
    if coinSound then
        coinSound:Play()
    end
end

-- Função para adicionar moedas
local function addCoins(amount)
    if amount <= 0 then return end
    
    coins = coins + amount
    updateCounter()
    animateCounter()
    playCoinSound()
    
    print("💰 +" .. amount .. " moedas! Total: " .. coins)
end

-- Função para remover moedas
local function removeCoins(amount)
    if amount <= 0 then return end
    
    coins = math.max(0, coins - amount)
    updateCounter()
    
    print("💸 -" .. amount .. " moedas! Total: " .. coins)
end

-- Função para definir moedas
local function setCoins(amount)
    if amount < 0 then return end
    
    coins = amount
    updateCounter()
    
    print("💰 Moedas definidas para: " .. coins)
end

-- Função para obter moedas
local function getCoins()
    return coins
end

-- Função para criar partículas de moeda
local function createCoinParticles(position)
    local attachment = Instance.new("Attachment")
    attachment.Parent = workspace.Terrain
    
    local positionAttachment = Instance.new("Attachment")
    positionAttachment.Position = position
    positionAttachment.Parent = workspace.Terrain
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Lifetime = NumberRange.new(1, 2)
    particles.Rate = 50
    particles.SpreadAngle = Vector2.new(45, 45)
    particles.Speed = NumberRange.new(5, 10)
    particles.Color = ColorSequence.new(Color3.new(1, 1, 0))
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    -- Conectar posição
    attachment.Position = position
    
    -- Parar após 2 segundos
    wait(2)
    particles.Enabled = false
    attachment:Destroy()
end

-- Função para criar moeda coletável
local function createCollectibleCoin(position)
    local coin = Instance.new("Part")
    coin.Name = "CollectibleCoin"
    coin.Size = Vector3.new(1, 1, 0.2)
    coin.Position = position
    coin.Shape = Enum.PartType.Cylinder
    coin.Material = Enum.Material.Neon
    coin.Color = Color3.new(1, 1, 0)
    coin.CanCollide = false
    coin.Anchored = true
    coin.Parent = workspace
    
    -- Brilho
    local pointLight = Instance.new("PointLight")
    pointLight.Color = Color3.new(1, 1, 0)
    pointLight.Brightness = 2
    pointLight.Range = 10
    pointLight.Parent = coin
    
    -- Animação de rotação
    local rotationConnection
    rotationConnection = RunService.Heartbeat:Connect(function()
        coin.CFrame = coin.CFrame * CFrame.Angles(0, math.rad(5), 0)
    end)
    
    -- Animação de flutuação
    local floatConnection
    local startY = position.Y
    local time = 0
    floatConnection = RunService.Heartbeat:Connect(function()
        time = time + 0.1
        coin.Position = Vector3.new(position.X, startY + math.sin(time) * 0.5, position.Z)
    end)
    
    -- Detectar coleta
    local function onTouched(hit)
        local humanoid = hit.Parent:FindFirstChild("Humanoid")
        if humanoid and hit.Parent:FindFirstChild("HumanoidRootPart") then
            addCoins(10) -- Adicionar 10 moedas
            createCoinParticles(coin.Position)
            
            -- Parar animações
            rotationConnection:Disconnect()
            floatConnection:Disconnect()
            
            -- Remover moeda
            coin:Destroy()
        end
    end
    
    coin.Touched:Connect(onTouched)
    
    return coin
end

-- Inicialização
local function initialize()
    -- Criar GUI
    coinGUI = createCoinGUI()
    
    -- Criar som
    createCoinSound()
    
    -- Atualizar contador inicial
    updateCounter()
    
    print("✅ Contador de Moedas carregado com sucesso!")
end

-- Expor funções para uso externo
_G.CoinCounter = {
    addCoins = addCoins,
    removeCoins = removeCoins,
    setCoins = setCoins,
    getCoins = getCoins,
    createCollectibleCoin = createCollectibleCoin,
    createCoinParticles = createCoinParticles
}

-- Inicializar quando o script carregar
initialize()

-- Exemplo de uso: criar algumas moedas coletáveis
spawn(function()
    wait(2)
    createCollectibleCoin(Vector3.new(0, 10, 0))
    createCollectibleCoin(Vector3.new(5, 10, 0))
    createCollectibleCoin(Vector3.new(-5, 10, 0))
end)









