--[[
    Obby Completo com Checkpoints e Obstáculos
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema completo de obby com checkpoints, pontuação e obstáculos
    Dependências: Players, TweenService, RunService
--]]

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

-- Configurações
local CONFIG = {
    OBSTACLE_COLORS = {
        RED = Color3.new(1, 0, 0),
        BLUE = Color3.new(0, 0, 1),
        GREEN = Color3.new(0, 1, 0),
        YELLOW = Color3.new(1, 1, 0),
        PURPLE = Color3.new(0.5, 0, 0.5)
    },
    CHECKPOINT_DISTANCE = 20, -- Distância entre checkpoints
    OBSTACLE_DISTANCE = 10, -- Distância entre obstáculos
    RESPAWN_TIME = 3, -- Tempo para respawn
    POINTS_PER_CHECKPOINT = 100, -- Pontos por checkpoint
    POINTS_PER_OBSTACLE = 50, -- Pontos por obstáculo evitado
    SOUND_IDS = {
        CHECKPOINT = "rbxasset://sounds/button.wav",
        OBSTACLE = "rbxasset://sounds/error.wav",
        RESPAWN = "rbxasset://sounds/impact_water.wav"
    }
}

-- Variáveis globais
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local obbyGUI = nil
local playerScore = 0
local currentCheckpoint = 1
local obbySounds = {}
local obbyObstacles = {}
local obbyCheckpoints = {}

-- Função para criar sons
local function createSounds()
    obbySounds.checkpoint = Instance.new("Sound")
    obbySounds.checkpoint.SoundId = CONFIG.SOUND_IDS.CHECKPOINT
    obbySounds.checkpoint.Volume = 0.7
    obbySounds.checkpoint.Parent = SoundService
    
    obbySounds.obstacle = Instance.new("Sound")
    obbySounds.obstacle.SoundId = CONFIG.SOUND_IDS.OBSTACLE
    obbySounds.obstacle.Volume = 0.5
    obbySounds.obstacle.Parent = SoundService
    
    obbySounds.respawn = Instance.new("Sound")
    obbySounds.respawn.SoundId = CONFIG.SOUND_IDS.RESPAWN
    obbySounds.respawn.Volume = 0.6
    obbySounds.respawn.Parent = SoundService
end

-- Função para criar GUI do obby
local function createObbyGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ObbyGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 300, 0, 200)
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
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    title.Text = "🏃 OBBY"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Cantos arredondados para título
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = title
    
    -- Pontuação
    local scoreLabel = Instance.new("TextLabel")
    scoreLabel.Name = "ScoreLabel"
    scoreLabel.Size = UDim2.new(1, -20, 0, 30)
    scoreLabel.Position = UDim2.new(0, 10, 0, 50)
    scoreLabel.BackgroundTransparency = 1
    scoreLabel.Text = "⭐ Pontuação: 0"
    scoreLabel.TextColor3 = Color3.new(1, 1, 0)
    scoreLabel.TextScaled = true
    scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
    scoreLabel.Font = Enum.Font.GothamBold
    scoreLabel.Parent = mainFrame
    
    -- Checkpoint atual
    local checkpointLabel = Instance.new("TextLabel")
    checkpointLabel.Name = "CheckpointLabel"
    checkpointLabel.Size = UDim2.new(1, -20, 0, 30)
    checkpointLabel.Position = UDim2.new(0, 10, 0, 85)
    checkpointLabel.BackgroundTransparency = 1
    checkpointLabel.Text = "🏁 Checkpoint: 1"
    checkpointLabel.TextColor3 = Color3.new(0, 1, 0)
    checkpointLabel.TextScaled = true
    checkpointLabel.TextXAlignment = Enum.TextXAlignment.Left
    checkpointLabel.Font = Enum.Font.GothamBold
    checkpointLabel.Parent = mainFrame
    
    -- Tempo
    local timeLabel = Instance.new("TextLabel")
    timeLabel.Name = "TimeLabel"
    timeLabel.Size = UDim2.new(1, -20, 0, 30)
    timeLabel.Position = UDim2.new(0, 10, 0, 120)
    timeLabel.BackgroundTransparency = 1
    timeLabel.Text = "⏱️ Tempo: 0s"
    timeLabel.TextColor3 = Color3.new(0, 1, 1)
    timeLabel.TextScaled = true
    timeLabel.TextXAlignment = Enum.TextXAlignment.Left
    timeLabel.Font = Enum.Font.GothamBold
    timeLabel.Parent = mainFrame
    
    -- Botão para reiniciar
    local restartButton = Instance.new("TextButton")
    restartButton.Name = "RestartButton"
    restartButton.Size = UDim2.new(0, 120, 0, 30)
    restartButton.Position = UDim2.new(0, 10, 0, 160)
    restartButton.BackgroundColor3 = Color3.new(1, 0, 0)
    restartButton.Text = "🔄 Reiniciar"
    restartButton.TextColor3 = Color3.new(1, 1, 1)
    restartButton.TextScaled = true
    restartButton.Font = Enum.Font.GothamBold
    restartButton.Parent = mainFrame
    
    -- Cantos arredondados para botão
    local restartCorner = Instance.new("UICorner")
    restartCorner.CornerRadius = UDim.new(0, 5)
    restartCorner.Parent = restartButton
    
    -- Conectar evento do botão
    restartButton.MouseButton1Click:Connect(function()
        restartObby()
    end)
    
    return mainFrame
end

-- Função para atualizar GUI
local function updateObbyGUI()
    if not obbyGUI then return end
    
    local scoreLabel = obbyGUI:FindFirstChild("ScoreLabel")
    if scoreLabel then
        scoreLabel.Text = "⭐ Pontuação: " .. playerScore
    end
    
    local checkpointLabel = obbyGUI:FindFirstChild("CheckpointLabel")
    if checkpointLabel then
        checkpointLabel.Text = "🏁 Checkpoint: " .. currentCheckpoint
    end
end

-- Função para criar checkpoint
local function createCheckpoint(position, checkpointNumber)
    local checkpoint = Instance.new("Model")
    checkpoint.Name = "Checkpoint" .. checkpointNumber
    checkpoint.Parent = workspace
    
    -- Base do checkpoint
    local base = Instance.new("Part")
    base.Name = "Base"
    base.Size = Vector3.new(6, 1, 6)
    base.Position = position
    base.Material = Enum.Material.Neon
    base.Color = Color3.new(0, 1, 0)
    base.Anchored = true
    base.CanCollide = true
    base.Parent = checkpoint
    
    -- Pilar do checkpoint
    local pillar = Instance.new("Part")
    pillar.Name = "Pillar"
    pillar.Size = Vector3.new(1, 8, 1)
    pillar.Position = position + Vector3.new(0, 4.5, 0)
    pillar.Material = Enum.Material.Neon
    pillar.Color = Color3.new(0, 1, 0)
    pillar.Anchored = true
    pillar.CanCollide = false
    pillar.Parent = checkpoint
    
    -- Número do checkpoint
    local numberLabel = Instance.new("TextLabel")
    numberLabel.Name = "NumberLabel"
    numberLabel.Size = UDim2.new(1, 0, 1, 0)
    numberLabel.Position = UDim2.new(0, 0, 0, 0)
    numberLabel.BackgroundTransparency = 1
    numberLabel.Text = tostring(checkpointNumber)
    numberLabel.TextColor3 = Color3.new(1, 1, 1)
    numberLabel.TextScaled = true
    numberLabel.Font = Enum.Font.GothamBold
    numberLabel.Parent = pillar
    
    -- Efeito de brilho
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
    particles.Rate = 30
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(2, 5)
    particles.Color = ColorSequence.new(Color3.new(0, 1, 0))
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    -- Detectar ativação
    local function onTouched(hit)
        local humanoid = hit.Parent:FindFirstChild("Humanoid")
        if humanoid and hit.Parent:FindFirstChild("HumanoidRootPart") then
            if checkpointNumber > currentCheckpoint then
                currentCheckpoint = checkpointNumber
                playerScore = playerScore + CONFIG.POINTS_PER_CHECKPOINT
                
                -- Tocar som
                if obbySounds.checkpoint then
                    obbySounds.checkpoint:Play()
                end
                
                -- Atualizar GUI
                updateObbyGUI()
                
                print("✅ Checkpoint", checkpointNumber, "ativado! +" .. CONFIG.POINTS_PER_CHECKPOINT .. " pontos")
            end
        end
    end
    
    base.Touched:Connect(onTouched)
    
    table.insert(obbyCheckpoints, checkpoint)
    return checkpoint
end

-- Função para criar obstáculo
local function createObstacle(position, obstacleType, color)
    local obstacle = Instance.new("Part")
    obstacle.Name = "Obstacle" .. obstacleType
    obstacle.Size = Vector3.new(4, 4, 4)
    obstacle.Position = position
    obstacle.Material = Enum.Material.Neon
    obstacle.Color = color
    obstacle.Anchored = true
    obstacle.CanCollide = true
    obstacle.Parent = workspace
    
    -- Efeito de brilho
    local pointLight = Instance.new("PointLight")
    pointLight.Color = color
    pointLight.Brightness = 1
    pointLight.Range = 10
    pointLight.Parent = obstacle
    
    -- Efeito de rotação
    local rotationConnection
    rotationConnection = RunService.Heartbeat:Connect(function()
        obstacle.CFrame = obstacle.CFrame * CFrame.Angles(0, math.rad(2), 0)
    end)
    
    -- Detectar toque
    local function onTouched(hit)
        local humanoid = hit.Parent:FindFirstChild("Humanoid")
        if humanoid and hit.Parent:FindFirstChild("HumanoidRootPart") then
            -- Tocar som
            if obbySounds.obstacle then
                obbySounds.obstacle:Play()
            end
            
            -- Respawnar jogador
            respawnPlayer()
        end
    end
    
    obstacle.Touched:Connect(onTouched)
    
    table.insert(obbyObstacles, obstacle)
    return obstacle
end

-- Função para criar plataforma
local function createPlatform(position, size, color)
    local platform = Instance.new("Part")
    platform.Name = "Platform"
    platform.Size = size
    platform.Position = position
    platform.Material = Enum.Material.Wood
    platform.Color = color
    platform.Anchored = true
    platform.CanCollide = true
    platform.Parent = workspace
    
    return platform
end

-- Função para respawnar jogador
local function respawnPlayer()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then return end
    
    -- Tocar som de respawn
    if obbySounds.respawn then
        obbySounds.respawn:Play()
    end
    
    -- Calcular posição do checkpoint
    local checkpointPosition = Vector3.new((currentCheckpoint - 1) * CONFIG.CHECKPOINT_DISTANCE, 10, 0)
    
    -- Teleportar para o checkpoint
    rootPart.CFrame = CFrame.new(checkpointPosition)
    
    print("🔄 Respawn no checkpoint", currentCheckpoint)
end

-- Função para reiniciar obby
local function restartObby()
    -- Resetar variáveis
    playerScore = 0
    currentCheckpoint = 1
    
    -- Limpar obstáculos existentes
    for _, obstacle in pairs(obbyObstacles) do
        if obstacle.Parent then
            obstacle:Destroy()
        end
    end
    obbyObstacles = {}
    
    -- Limpar checkpoints existentes
    for _, checkpoint in pairs(obbyCheckpoints) do
        if checkpoint.Parent then
            checkpoint:Destroy()
        end
    end
    obbyCheckpoints = {}
    
    -- Recriar obby
    createObby()
    
    -- Atualizar GUI
    updateObbyGUI()
    
    print("🔄 Obby reiniciado!")
end

-- Função para criar obby
local function createObby()
    local startPosition = Vector3.new(0, 0, 0)
    local currentPosition = startPosition
    
    -- Criar plataforma inicial
    createPlatform(startPosition, Vector3.new(10, 2, 10), Color3.new(0.5, 0.5, 0.5))
    
    -- Criar checkpoints e obstáculos
    for i = 1, 10 do
        currentPosition = currentPosition + Vector3.new(CONFIG.CHECKPOINT_DISTANCE, 0, 0)
        
        -- Criar checkpoint
        createCheckpoint(currentPosition, i)
        
        -- Criar plataforma para o checkpoint
        createPlatform(currentPosition, Vector3.new(8, 2, 8), Color3.new(0.3, 0.3, 0.3))
        
        -- Criar obstáculos entre checkpoints
        for j = 1, 3 do
            local obstaclePosition = currentPosition + Vector3.new(-CONFIG.OBSTACLE_DISTANCE + j * CONFIG.OBSTACLE_DISTANCE, 2, 0)
            local obstacleColor = CONFIG.OBSTACLE_COLORS.RED
            
            if j == 2 then
                obstacleColor = CONFIG.OBSTACLE_COLORS.BLUE
            elseif j == 3 then
                obstacleColor = CONFIG.OBSTACLE_COLORS.GREEN
            end
            
            createObstacle(obstaclePosition, j, obstacleColor)
        end
        
        -- Criar plataformas adicionais
        for k = 1, 2 do
            local platformPosition = currentPosition + Vector3.new(-CONFIG.OBSTACLE_DISTANCE + k * CONFIG.OBSTACLE_DISTANCE, 0, 0)
            createPlatform(platformPosition, Vector3.new(4, 1, 4), Color3.new(0.4, 0.4, 0.4))
        end
    end
    
    -- Criar plataforma final
    local finalPosition = currentPosition + Vector3.new(CONFIG.CHECKPOINT_DISTANCE, 0, 0)
    createPlatform(finalPosition, Vector3.new(15, 3, 15), Color3.new(0.8, 0.8, 0.2))
    
    -- Criar checkpoint final
    createCheckpoint(finalPosition, 11)
    
    print("✅ Obby criado com sucesso!")
end

-- Função para obter pontuação
local function getScore()
    return playerScore
end

-- Função para obter checkpoint atual
local function getCurrentCheckpoint()
    return currentCheckpoint
end

-- Inicialização
local function initialize()
    -- Criar sons
    createSounds()
    
    -- Criar GUI
    obbyGUI = createObbyGUI()
    
    -- Criar obby
    createObby()
    
    -- Atualizar GUI
    updateObbyGUI()
    
    print("✅ Sistema de Obby carregado com sucesso!")
end

-- Expor funções para uso externo
_G.ObbySystem = {
    createCheckpoint = createCheckpoint,
    createObstacle = createObstacle,
    createPlatform = createPlatform,
    respawnPlayer = respawnPlayer,
    restartObby = restartObby,
    getScore = getScore,
    getCurrentCheckpoint = getCurrentCheckpoint
}

-- Inicializar
initialize()









