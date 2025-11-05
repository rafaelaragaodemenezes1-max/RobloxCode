--[[
    Sistema de Checkpoints para Obby
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema completo de checkpoints que salva posição do jogador e permite respawn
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
    CHECKPOINT_SOUND_ID = "rbxasset://sounds/button.wav",
    RESPAWN_SOUND_ID = "rbxasset://sounds/impact_water.wav",
    RESPAWN_TIME = 3, -- Tempo para respawn automático
    CHECKPOINT_ACTIVATION_DISTANCE = 10,
    RESPAWN_PROTECTION_TIME = 2 -- Proteção após respawn
}

-- Variáveis globais
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local currentCheckpoint = nil
local checkpointData = {}
local respawnProtection = false
local checkpointSound = nil
local respawnSound = nil

-- Função para criar sons
local function createSounds()
    checkpointSound = Instance.new("Sound")
    checkpointSound.SoundId = CONFIG.CHECKPOINT_SOUND_ID
    checkpointSound.Volume = 0.7
    checkpointSound.Parent = SoundService
    
    respawnSound = Instance.new("Sound")
    respawnSound.SoundId = CONFIG.RESPAWN_SOUND_ID
    respawnSound.Volume = 0.5
    respawnSound.Parent = SoundService
end

-- Função para criar GUI de checkpoint
local function createCheckpointGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "CheckpointGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- Frame de notificação
    local notificationFrame = Instance.new("Frame")
    notificationFrame.Name = "NotificationFrame"
    notificationFrame.Size = UDim2.new(0, 300, 0, 60)
    notificationFrame.Position = UDim2.new(0.5, -150, 0, -70)
    notificationFrame.BackgroundColor3 = Color3.new(0, 0.5, 0)
    notificationFrame.BorderSizePixel = 0
    notificationFrame.Parent = screenGui
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = notificationFrame
    
    -- Texto da notificação
    local notificationText = Instance.new("TextLabel")
    notificationText.Name = "NotificationText"
    notificationText.Size = UDim2.new(1, 0, 1, 0)
    notificationText.BackgroundTransparency = 1
    notificationText.Text = "✅ Checkpoint Ativado!"
    notificationText.TextColor3 = Color3.new(1, 1, 1)
    notificationText.TextScaled = true
    notificationText.Font = Enum.Font.GothamBold
    notificationText.Parent = notificationFrame
    
    -- Inicialmente oculto
    notificationFrame.Visible = false
    
    return notificationFrame
end

-- Função para mostrar notificação
local function showNotification(text, color)
    local screenGui = playerGui:FindFirstChild("CheckpointGUI")
    if not screenGui then return end
    
    local notificationFrame = screenGui:FindFirstChild("NotificationFrame")
    if not notificationFrame then return end
    
    local notificationText = notificationFrame:FindFirstChild("NotificationText")
    if not notificationText then return end
    
    -- Atualizar texto e cor
    notificationText.Text = text
    notificationFrame.BackgroundColor3 = color
    
    -- Mostrar notificação
    notificationFrame.Visible = true
    notificationFrame.Position = UDim2.new(0.5, -150, 0, -70)
    
    -- Animação de entrada
    local slideIn = TweenService:Create(
        notificationFrame,
        TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Position = UDim2.new(0.5, -150, 0, 20)}
    )
    
    slideIn:Play()
    
    -- Ocultar após 3 segundos
    wait(3)
    
    -- Animação de saída
    local slideOut = TweenService:Create(
        notificationFrame,
        TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In),
        {Position = UDim2.new(0.5, -150, 0, -70)}
    )
    
    slideOut:Play()
    
    slideOut.Completed:Connect(function()
        notificationFrame.Visible = false
    end)
end

-- Função para criar checkpoint visual
local function createCheckpointVisual(position)
    local checkpoint = Instance.new("Model")
    checkpoint.Name = "Checkpoint"
    checkpoint.Parent = workspace
    
    -- Base do checkpoint
    local base = Instance.new("Part")
    base.Name = "Base"
    base.Size = Vector3.new(4, 1, 4)
    base.Position = position
    base.Material = Enum.Material.Neon
    base.Color = Color3.new(0, 1, 0)
    base.Anchored = true
    base.CanCollide = false
    base.Parent = checkpoint
    
    -- Pilar do checkpoint
    local pillar = Instance.new("Part")
    pillar.Name = "Pillar"
    pillar.Size = Vector3.new(1, 6, 1)
    pillar.Position = position + Vector3.new(0, 3.5, 0)
    pillar.Material = Enum.Material.Neon
    pillar.Color = Color3.new(0, 1, 0)
    pillar.Anchored = true
    pillar.CanCollide = false
    pillar.Parent = checkpoint
    
    -- Luz
    local pointLight = Instance.new("PointLight")
    pointLight.Color = Color3.new(0, 1, 0)
    pointLight.Brightness = 2
    pointLight.Range = 15
    pointLight.Parent = pillar
    
    -- Efeito de partículas
    local attachment = Instance.new("Attachment")
    attachment.Parent = pillar
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Lifetime = NumberRange.new(2, 4)
    particles.Rate = 20
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(2, 5)
    particles.Color = ColorSequence.new(Color3.new(0, 1, 0))
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    -- Animação de rotação
    local rotationConnection
    rotationConnection = RunService.Heartbeat:Connect(function()
        pillar.CFrame = pillar.CFrame * CFrame.Angles(0, math.rad(1), 0)
    end)
    
    -- Detectar ativação
    local function onTouched(hit)
        local humanoid = hit.Parent:FindFirstChild("Humanoid")
        if humanoid and hit.Parent:FindFirstChild("HumanoidRootPart") then
            local distance = (hit.Position - position).Magnitude
            if distance <= CONFIG.CHECKPOINT_ACTIVATION_DISTANCE then
                activateCheckpoint(position)
            end
        end
    end
    
    base.Touched:Connect(onTouched)
    
    return checkpoint
end

-- Função para ativar checkpoint
local function activateCheckpoint(position)
    if currentCheckpoint and (currentCheckpoint - position).Magnitude < 5 then
        return -- Já é o checkpoint atual
    end
    
    currentCheckpoint = position
    checkpointData[player.UserId] = {
        position = position,
        timestamp = tick()
    }
    
    -- Tocar som
    if checkpointSound then
        checkpointSound:Play()
    end
    
    -- Mostrar notificação
    showNotification("✅ Checkpoint Ativado!", Color3.new(0, 0.5, 0))
    
    print("Checkpoint ativado em:", position)
end

-- Função para respawnar no checkpoint
local function respawnAtCheckpoint()
    if not currentCheckpoint then
        -- Respawnar no spawn padrão
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CFrame = CFrame.new(0, 10, 0)
        end
        return
    end
    
    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        -- Tocar som de respawn
        if respawnSound then
            respawnSound:Play()
        end
        
        -- Mostrar notificação
        showNotification("🔄 Respawnando no Checkpoint...", Color3.new(0, 0.5, 1))
        
        -- Teleportar para o checkpoint
        player.Character.HumanoidRootPart.CFrame = CFrame.new(currentCheckpoint + Vector3.new(0, 5, 0))
        
        -- Ativar proteção
        respawnProtection = true
        wait(CONFIG.RESPAWN_PROTECTION_TIME)
        respawnProtection = false
        
        print("Respawn realizado no checkpoint:", currentCheckpoint)
    end
end

-- Função para detectar queda ou morte
local function checkPlayerStatus()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then return end
    
    -- Verificar se caiu muito (Y < -50)
    if rootPart.Position.Y < -50 then
        print("Jogador caiu! Iniciando respawn...")
        respawnAtCheckpoint()
        return
    end
    
    -- Verificar se morreu
    if humanoid.Health <= 0 then
        print("Jogador morreu! Iniciando respawn...")
        wait(CONFIG.RESPAWN_TIME)
        respawnAtCheckpoint()
        return
    end
end

-- Função para criar obstáculo que reinicia o jogador
local function createObstacle(position, size)
    local obstacle = Instance.new("Part")
    obstacle.Name = "Obstacle"
    obstacle.Size = size
    obstacle.Position = position
    obstacle.Material = Enum.Material.Neon
    obstacle.Color = Color3.new(1, 0, 0)
    obstacle.Anchored = true
    obstacle.Parent = workspace
    
    -- Efeito de brilho
    local pointLight = Instance.new("PointLight")
    pointLight.Color = Color3.new(1, 0, 0)
    pointLight.Brightness = 1
    pointLight.Range = 10
    pointLight.Parent = obstacle
    
    -- Detectar toque
    local function onTouched(hit)
        local humanoid = hit.Parent:FindFirstChild("Humanoid")
        if humanoid and hit.Parent:FindFirstChild("HumanoidRootPart") and not respawnProtection then
            print("Jogador tocou no obstáculo! Reiniciando...")
            respawnAtCheckpoint()
        end
    end
    
    obstacle.Touched:Connect(onTouched)
    
    return obstacle
end

-- Função para criar plataforma de checkpoint
local function createCheckpointPlatform(position)
    local platform = Instance.new("Part")
    platform.Name = "CheckpointPlatform"
    platform.Size = Vector3.new(8, 1, 8)
    platform.Position = position
    platform.Material = Enum.Material.Neon
    platform.Color = Color3.new(0, 1, 0)
    platform.Anchored = true
    platform.Parent = workspace
    
    -- Efeito de brilho
    local pointLight = Instance.new("PointLight")
    pointLight.Color = Color3.new(0, 1, 0)
    pointLight.Brightness = 1
    pointLight.Range = 15
    pointLight.Parent = platform
    
    -- Detectar ativação
    local function onTouched(hit)
        local humanoid = hit.Parent:FindFirstChild("Humanoid")
        if humanoid and hit.Parent:FindFirstChild("HumanoidRootPart") then
            activateCheckpoint(position)
        end
    end
    
    platform.Touched:Connect(onTouched)
    
    return platform
end

-- Função para criar obby de exemplo
local function createExampleObby()
    -- Plataforma inicial
    createCheckpointPlatform(Vector3.new(0, 0, 0))
    
    -- Checkpoints
    createCheckpointVisual(Vector3.new(20, 5, 0))
    createCheckpointVisual(Vector3.new(40, 10, 0))
    createCheckpointVisual(Vector3.new(60, 15, 0))
    
    -- Obstáculos
    createObstacle(Vector3.new(10, 2, 0), Vector3.new(2, 4, 2))
    createObstacle(Vector3.new(30, 7, 0), Vector3.new(2, 4, 2))
    createObstacle(Vector3.new(50, 12, 0), Vector3.new(2, 4, 2))
    
    -- Plataformas
    local platform1 = Instance.new("Part")
    platform1.Size = Vector3.new(4, 1, 4)
    platform1.Position = Vector3.new(15, 3, 0)
    platform1.Material = Enum.Material.Wood
    platform1.Anchored = true
    platform1.Parent = workspace
    
    local platform2 = Instance.new("Part")
    platform2.Size = Vector3.new(4, 1, 4)
    platform2.Position = Vector3.new(35, 8, 0)
    platform2.Material = Enum.Material.Wood
    platform2.Anchored = true
    platform2.Parent = workspace
    
    local platform3 = Instance.new("Part")
    platform3.Size = Vector3.new(4, 1, 4)
    platform3.Position = Vector3.new(55, 13, 0)
    platform3.Material = Enum.Material.Wood
    platform3.Anchored = true
    platform3.Parent = workspace
end

-- Inicialização
local function initialize()
    -- Criar sons
    createSounds()
    
    -- Criar GUI
    createCheckpointGUI()
    
    -- Criar obby de exemplo
    createExampleObby()
    
    print("✅ Sistema de Checkpoints carregado com sucesso!")
end

-- Loop principal
RunService.Heartbeat:Connect(function()
    checkPlayerStatus()
end)

-- Eventos
player.CharacterAdded:Connect(function(character)
    wait(2) -- Aguardar carregar
    if currentCheckpoint then
        respawnAtCheckpoint()
    end
end)

-- Expor funções para uso externo
_G.CheckpointSystem = {
    activateCheckpoint = activateCheckpoint,
    respawnAtCheckpoint = respawnAtCheckpoint,
    createCheckpointVisual = createCheckpointVisual,
    createObstacle = createObstacle,
    createCheckpointPlatform = createCheckpointPlatform,
    getCurrentCheckpoint = function()
        return currentCheckpoint
    end,
    setCheckpoint = function(position)
        currentCheckpoint = position
    end
}

-- Inicializar
initialize()









