--[[
    SISTEMA COMPLETO INTEGRADO
    =========================
    
    Este script integra todos os sistemas:
    - Sistema de Quest/Missões
    - Sistema de Teleporte
    - Sistema de Boss Fight
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Para TELEPORTE:
       - Crie "TeleporterPart" (origem)
       - Crie "DestinationPart" (destino)
    3. Para BOSS FIGHT:
       - Crie "BossArena" (pasta)
       - Dentro dela, crie "BossSpawn" e "ArenaEntrance"
    4. Para QUESTS:
       - Sistema automático baseado em movimento e pulos
    
    CARACTERÍSTICAS:
    - Sistema de missões progressivo
    - Teleporte funcional
    - Boss fight completo
    - Integração entre sistemas
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

-- ========================================
-- CONFIGURAÇÕES GERAIS
-- ========================================
local TELEPORT_COOLDOWN = 2
local TELEPORT_SOUND_ID = "rbxasset://sounds/electronicpingshort.wav"
local TELEPORT_EFFECT_COLOR = Color3.fromRGB(0, 255, 255)

local BOSS_HEALTH = 1000
local BOSS_DAMAGE = 50
local BOSS_SPEED = 16
local ATTACK_COOLDOWN = 3
local REWARD_MONEY = 1000

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local teleportCooldowns = {}
local bossActive = false
local bossHealth = BOSS_HEALTH
local playersInArena = {}
local lastAttackTime = 0

-- Variáveis do sistema de quest
local currentMission = 1
local missionCompleted = false
local distanceWalked = 0
local jumpCount = 0
local lastPosition = Vector3.new(0, 0, 0)
local jumpConnection = nil
local isJumping = false
local lastJumpTime = 0

-- ========================================
-- SISTEMA DE MISSÕES
-- ========================================
local missions = {
    {
        title = "Aprenda a Andar",
        description = "Ande 20 blocos de distancia",
        target = 20,
        type = "walk"
    },
    {
        title = "Aprenda a Pular",
        description = "Pule 5 vezes",
        target = 5,
        type = "jump"
    },
    {
        title = "Missao Final",
        description = "Ande 30 blocos e pule 3 vezes",
        target = {walk = 30, jump = 3},
        type = "both"
    }
}

-- Função para criar GUI das missões
local function createQuestGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "QuestSystem"
    screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 200)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 30)
    title.Position = UDim2.new(0, 10, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "📋 MISSÕES"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local missionTitle = Instance.new("TextLabel")
    missionTitle.Size = UDim2.new(1, -20, 0, 30)
    missionTitle.Position = UDim2.new(0, 10, 0, 50)
    missionTitle.BackgroundTransparency = 1
    missionTitle.Text = "Carregando..."
    missionTitle.TextColor3 = Color3.fromRGB(255, 255, 0)
    missionTitle.TextScaled = true
    missionTitle.Font = Enum.Font.SourceSansBold
    missionTitle.Parent = frame
    
    local missionDesc = Instance.new("TextLabel")
    missionDesc.Size = UDim2.new(1, -20, 0, 50)
    missionDesc.Position = UDim2.new(0, 10, 0, 90)
    missionDesc.BackgroundTransparency = 1
    missionDesc.Text = "Carregando..."
    missionDesc.TextColor3 = Color3.fromRGB(200, 200, 200)
    missionDesc.TextScaled = true
    missionDesc.Font = Enum.Font.SourceSans
    missionDesc.Parent = frame
    
    local progressLabel = Instance.new("TextLabel")
    progressLabel.Size = UDim2.new(1, -20, 0, 30)
    progressLabel.Position = UDim2.new(0, 10, 0, 150)
    progressLabel.BackgroundTransparency = 1
    progressLabel.Text = "Progresso: 0/0"
    progressLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    progressLabel.TextScaled = true
    progressLabel.Font = Enum.Font.SourceSans
    progressLabel.Parent = frame
    
    return missionTitle, missionDesc, progressLabel
end

-- Função para atualizar GUI das missões
local function updateQuestGUI(missionTitle, missionDesc, progressLabel)
    local mission = missions[currentMission]
    missionTitle.Text = mission.title
    missionDesc.Text = mission.description
    
    if mission.type == "walk" then
        progressLabel.Text = "Distancia: " .. math.floor(distanceWalked) .. "/" .. mission.target .. " blocos"
    elseif mission.type == "jump" then
        progressLabel.Text = "Pulos: " .. jumpCount .. "/" .. mission.target
    elseif mission.type == "both" then
        progressLabel.Text = "Andar: " .. math.floor(distanceWalked) .. "/" .. mission.target.walk .. " | Pular: " .. jumpCount .. "/" .. mission.target.jump
    end
end

-- Função para verificar se missão foi completada
local function checkQuestComplete()
    local mission = missions[currentMission]
    
    if mission.type == "walk" then
        return distanceWalked >= mission.target
    elseif mission.type == "jump" then
        return jumpCount >= mission.target
    elseif mission.type == "both" then
        return distanceWalked >= mission.target.walk and jumpCount >= mission.target.jump
    end
    
    return false
end

-- Função para avançar para próxima missão
local function nextQuest()
    if currentMission < #missions then
        currentMission = currentMission + 1
        missionCompleted = false
        distanceWalked = 0
        jumpCount = 0
        print("Nova missão: " .. missions[currentMission].title)
    else
        print("Todas as missões concluídas!")
        missionCompleted = true
    end
end

-- ========================================
-- SISTEMA DE TELEPORTE
-- ========================================

-- Função para criar efeito visual no teleporte
local function createTeleportEffect(part, isDestination)
    local attachment = Instance.new("Attachment")
    attachment.Parent = part
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/fire_main.dds"
    particles.Lifetime = NumberRange.new(0.5, 1)
    particles.Rate = 100
    particles.SpreadAngle = Vector2.new(45, 45)
    particles.Speed = NumberRange.new(5, 15)
    particles.Color = ColorSequence.new(TELEPORT_EFFECT_COLOR)
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(0.5, 1),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    -- Remove o efeito após 2 segundos
    Debris:AddItem(attachment, 2)
end

-- Função para verificar cooldown do teleporte
local function canPlayerTeleport(player)
    local currentTime = tick()
    if teleportCooldowns[player.UserId] and currentTime - teleportCooldowns[player.UserId] < TELEPORT_COOLDOWN then
        return false
    end
    return true
end

-- Função principal do teleporte
local function setupTeleportSystem()
    local teleporterPart = workspace:FindFirstChild("TeleporterPart")
    local destinationPart = workspace:FindFirstChild("DestinationPart")
    
    if not teleporterPart or not destinationPart then
        warn("TeleporterPart ou DestinationPart não encontradas!")
        return
    end
    
    -- Remove ProximityPrompt existente
    local existingPrompt = teleporterPart:FindFirstChild("ProximityPrompt")
    if existingPrompt then
        existingPrompt:Destroy()
    end
    
    -- Cria novo ProximityPrompt
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TeleportPrompt"
    prompt.Parent = teleporterPart
    prompt.ActionText = "Teleportar"
    prompt.ObjectText = "Pressione E para teleportar"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.MaxActivationDistance = 10
    prompt.HoldDuration = 0
    
    prompt.Triggered:Connect(function(player)
        if not canPlayerTeleport(player) then
            print(player.Name .. " está em cooldown!")
            return
        end
        
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            -- Efeito visual na origem
            createTeleportEffect(teleporterPart, false)
            
            -- Teleporta o jogador
            player.Character.HumanoidRootPart.CFrame = destinationPart.CFrame + Vector3.new(0, 5, 0)
            
            -- Efeito visual no destino
            createTeleportEffect(destinationPart, true)
            
            -- Som do teleporte
            local sound = Instance.new("Sound")
            sound.SoundId = TELEPORT_SOUND_ID
            sound.Parent = destinationPart
            sound:Play()
            
            -- Define cooldown
            teleportCooldowns[player.UserId] = tick()
            
            print(player.Name .. " foi teleportado!")
        end
    end)
    
    print("Sistema de teleporte configurado!")
end

-- ========================================
-- SISTEMA DE BOSS FIGHT
-- ========================================

-- Função para criar o boss
local function createBoss()
    local bossSpawn = workspace:FindFirstChild("BossArena"):FindFirstChild("BossSpawn")
    if not bossSpawn then
        warn("BossSpawn não encontrado!")
        return nil
    end
    
    print("Criando boss na posição: " .. tostring(bossSpawn.Position))
    
    -- Cria o modelo do boss
    local boss = Instance.new("Model")
    boss.Name = "EpicBoss"
    boss.Parent = workspace
    
    -- Cria o RootPart primeiro
    local rootPart = Instance.new("Part")
    rootPart.Name = "HumanoidRootPart"
    rootPart.Size = Vector3.new(2, 2, 1)
    rootPart.Position = bossSpawn.Position + Vector3.new(0, 3, 0)
    rootPart.Transparency = 1
    rootPart.Anchored = false
    rootPart.CanCollide = false
    rootPart.Parent = boss
    
    -- Cria o corpo do boss
    local torso = Instance.new("Part")
    torso.Name = "Torso"
    torso.Size = Vector3.new(4, 6, 2)
    torso.Position = rootPart.Position
    torso.Material = Enum.Material.Neon
    torso.Color = Color3.fromRGB(255, 0, 0)
    torso.Shape = Enum.PartType.Block
    torso.Anchored = false
    torso.CanCollide = true
    torso.Parent = boss
    
    -- Cria a cabeça
    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(2, 2, 2)
    head.Position = torso.Position + Vector3.new(0, 4, 0)
    head.Material = Enum.Material.Neon
    head.Color = Color3.fromRGB(255, 100, 100)
    head.Shape = Enum.PartType.Ball
    head.Anchored = false
    head.CanCollide = true
    head.Parent = boss
    
    -- Cria o Humanoid
    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = BOSS_HEALTH
    humanoid.Health = BOSS_HEALTH
    humanoid.WalkSpeed = BOSS_SPEED
    humanoid.Parent = boss
    humanoid.RootPart = rootPart
    
    -- Cria efeito de partículas
    local attachment = Instance.new("Attachment")
    attachment.Parent = torso
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/fire_main.dds"
    particles.Lifetime = NumberRange.new(1, 2)
    particles.Rate = 50
    particles.SpreadAngle = Vector2.new(45, 45)
    particles.Speed = NumberRange.new(5, 10)
    particles.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0))
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(0.5, 1),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    print("Boss criado com sucesso!")
    return boss
end

-- Função para atacar jogadores
local function attackPlayers(boss)
    local currentTime = tick()
    if currentTime - lastAttackTime < ATTACK_COOLDOWN then
        return
    end
    
    lastAttackTime = currentTime
    
    local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
    
    for _, player in pairs(playersInArena) do
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local playerPosition = player.Character.HumanoidRootPart.Position
            local distance = (bossPosition - playerPosition).Magnitude
            
            if distance <= 20 then
                local humanoid = player.Character:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.Health = humanoid.Health - BOSS_DAMAGE
                    
                    -- Efeito visual de dano
                    local damageEffect = Instance.new("Explosion")
                    damageEffect.Position = playerPosition
                    damageEffect.BlastRadius = 5
                    damageEffect.BlastPressure = 0
                    damageEffect.Parent = workspace
                    
                    print(player.Name .. " recebeu " .. BOSS_DAMAGE .. " de dano!")
                end
            end
        end
    end
end

-- Função para mover o boss
local function moveBossToPlayers(boss)
    if #playersInArena == 0 then return end
    
    local closestPlayer = nil
    local closestDistance = math.huge
    
    for _, player in pairs(playersInArena) do
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local distance = (boss:FindFirstChild("HumanoidRootPart").Position - player.Character.HumanoidRootPart.Position).Magnitude
            if distance < closestDistance then
                closestDistance = distance
                closestPlayer = player
            end
        end
    end
    
    if closestPlayer and closestPlayer.Character and closestPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local humanoid = boss:FindFirstChild("Humanoid")
        if humanoid then
            humanoid:MoveTo(closestPlayer.Character.HumanoidRootPart.Position)
        end
    end
end

-- Função para dar recompensas
local function giveRewards()
    for _, player in pairs(playersInArena) do
        local gui = Instance.new("ScreenGui")
        gui.Parent = player:WaitForChild("PlayerGui")
        
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 300, 0, 80)
        frame.Position = UDim2.new(0.5, -150, 0.5, -40)
        frame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        frame.BorderSizePixel = 0
        frame.Parent = gui
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = frame
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = "🎉 BOSS DERROTADO! 🎉\nRecompensa: $" .. REWARD_MONEY
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextScaled = true
        label.Font = Enum.Font.SourceSansBold
        label.Parent = frame
        
        Debris:AddItem(gui, 5)
        print(player.Name .. " recebeu $" .. REWARD_MONEY .. " por derrotar o boss!")
    end
end

-- Função para fechar a arena
local function closeArena(bossPosition)
    print("Criando barreira na posição: " .. tostring(bossPosition))
    
    local walls = {}
    local arenaSize = 20
    
    -- Paredes laterais
    for i = -1, 1, 2 do
        local wall = Instance.new("Part")
        wall.Name = "ArenaWall"
        wall.Size = Vector3.new(1, 15, arenaSize)
        wall.Position = bossPosition + Vector3.new(i * (arenaSize/2 + 2), 7, 0)
        wall.Material = Enum.Material.ForceField
        wall.Color = Color3.fromRGB(255, 255, 255)
        wall.Transparency = 0.2
        wall.Anchored = true
        wall.CanCollide = true
        wall.Parent = workspace
        table.insert(walls, wall)
    end
    
    -- Paredes frontais
    for i = -1, 1, 2 do
        local wall = Instance.new("Part")
        wall.Name = "ArenaWall"
        wall.Size = Vector3.new(arenaSize + 4, 15, 1)
        wall.Position = bossPosition + Vector3.new(0, 7, i * (arenaSize/2 + 2))
        wall.Material = Enum.Material.ForceField
        wall.Color = Color3.fromRGB(255, 255, 255)
        wall.Transparency = 0.2
        wall.Anchored = true
        wall.CanCollide = true
        wall.Parent = workspace
        table.insert(walls, wall)
    end
    
    print("Arena fechada ao redor do boss!")
end

-- Função para abrir a arena
local function openArena()
    for _, wall in pairs(workspace:GetChildren()) do
        if wall.Name == "ArenaWall" then
            wall:Destroy()
        end
    end
    print("Arena aberta!")
end

-- Função principal da boss fight
local function startBossFight()
    if bossActive then return end
    
    bossActive = true
    print("BOSS FIGHT INICIADA!")
    
    local boss = createBoss()
    if not boss then return end
    
    local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
    closeArena(bossPosition)
    
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if not boss or not boss.Parent then
            connection:Disconnect()
            return
        end
        
        if humanoid.Health <= 0 then
            connection:Disconnect()
            bossActive = false
            
            local explosion = Instance.new("Explosion")
            explosion.Position = boss:FindFirstChild("HumanoidRootPart").Position
            explosion.BlastRadius = 20
            explosion.BlastPressure = 0
            explosion.Parent = workspace
            
            boss:Destroy()
            giveRewards()
            openArena()
            playersInArena = {}
            
            print("BOSS DERROTADO! Boss fight finalizada!")
            return
        end
        
        moveBossToPlayers(boss)
        attackPlayers(boss)
    end)
end

-- Função para dar arma ao jogador
local function giveWeaponToPlayer(player)
    if not player.Character then return end
    
    local existingSword = player.Backpack:FindFirstChild("BossSword")
    if existingSword then
        print(player.Name .. " já tem a espada!")
        return
    end
    
    local tool = Instance.new("Tool")
    tool.Name = "BossSword"
    tool.RequiresHandle = true
    tool.Parent = player.Backpack
    
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.2, 4, 0.2)
    handle.Material = Enum.Material.Neon
    handle.Color = Color3.fromRGB(0, 255, 255)
    handle.Parent = tool
    
    local blade = Instance.new("Part")
    blade.Name = "Blade"
    blade.Size = Vector3.new(0.1, 2, 0.1)
    blade.Position = handle.Position + Vector3.new(0, 3, 0)
    blade.Material = Enum.Material.Neon
    blade.Color = Color3.fromRGB(255, 255, 255)
    blade.Parent = tool
    
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = handle
    weld.Part1 = blade
    weld.Parent = handle
    
    tool.Activated:Connect(function()
        local character = tool.Parent.Parent
        local humanoid = character:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        local boss = workspace:FindFirstChild("EpicBoss")
        if not boss then return end
        
        local bossHumanoid = boss:FindFirstChild("Humanoid")
        if not bossHumanoid then return end
        
        local distance = (character.HumanoidRootPart.Position - boss.HumanoidRootPart.Position).Magnitude
        
        if distance <= 10 then
            bossHumanoid.Health = bossHumanoid.Health - 25
            print("Boss recebeu 25 de dano! Vida restante: " .. bossHumanoid.Health)
            
            local explosion = Instance.new("Explosion")
            explosion.Position = boss.HumanoidRootPart.Position
            explosion.BlastRadius = 5
            explosion.BlastPressure = 0
            explosion.Parent = workspace
        else
            print("Muito longe do boss! Distância: " .. math.floor(distance))
        end
    end)
    
    print("Arma dada para " .. player.Name)
end

-- Função para configurar entrada da arena
local function setupArenaEntrance()
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if not entrance then
        warn("ArenaEntrance não encontrada!")
        return
    end
    
    local existingPrompt = entrance:FindFirstChild("ProximityPrompt")
    if existingPrompt then
        existingPrompt:Destroy()
    end
    
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "BossFightPrompt"
    prompt.Parent = entrance
    prompt.ActionText = "Iniciar Boss Fight"
    prompt.ObjectText = "Pressione E para entrar na arena"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.MaxActivationDistance = 10
    prompt.HoldDuration = 0
    
    prompt.Triggered:Connect(function(player)
        if bossActive then
            local gui = Instance.new("ScreenGui")
            gui.Parent = player:WaitForChild("PlayerGui")
            
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(0, 250, 0, 60)
            frame.Position = UDim2.new(0.5, -125, 0.1, 0)
            frame.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
            frame.BorderSizePixel = 0
            frame.Parent = gui
            
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.Text = "⚠️ BOSS FIGHT EM ANDAMENTO! ⚠️"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextScaled = true
            label.Font = Enum.Font.SourceSansBold
            label.Parent = frame
            
            Debris:AddItem(gui, 3)
            return
        end
        
        local arena = workspace:FindFirstChild("BossArena")
        if arena then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart then
                humanoidRootPart.CFrame = arena.CFrame + Vector3.new(0, 5, 0)
                
                table.insert(playersInArena, player)
                giveWeaponToPlayer(player)
                
                if #playersInArena == 1 then
                    startBossFight()
                end
                
                print(player.Name .. " entrou na arena!")
            end
        end
    end)
    
    print("Entrada da arena configurada!")
end

-- ========================================
-- SISTEMA DE QUEST INTEGRADO
-- ========================================

-- Função para detectar pulos
local function onJump()
    local currentTime = tick()
    
    if missionCompleted then return end
    
    local mission = missions[currentMission]
    if mission.type == "both" and jumpCount >= mission.target.jump then
        return
    end
    
    if currentTime - lastJumpTime < 0.5 then
        return
    end
    
    jumpCount = jumpCount + 1
    lastJumpTime = currentTime
    isJumping = true
    
    print("Pulo detectado! Total: " .. jumpCount .. " | Missão: " .. currentMission)
    
    spawn(function()
        wait(1)
        isJumping = false
    end)
end

-- Função para atualizar distância
local function updateDistance(character)
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local currentPosition = character.HumanoidRootPart.Position
    local distance = (currentPosition - lastPosition).Magnitude
    
    if distance > 0.1 then
        distanceWalked = distanceWalked + distance
        lastPosition = currentPosition
    end
end

-- Função para inicializar sistema de quest
local function initQuestSystem(character)
    if not character then return end
    
    print("Sistema de missões iniciado!")
    
    if jumpConnection then
        jumpConnection:Disconnect()
        jumpConnection = nil
    end
    
    isJumping = false
    lastJumpTime = 0
    
    local missionTitle, missionDesc, progressLabel = createQuestGUI()
    
    local humanoid = character:WaitForChild("Humanoid")
    
    if not jumpConnection then
        jumpConnection = humanoid.Jumping:Connect(onJump)
        print("Conexão de pulo criada!")
    end
    
    if character and character:FindFirstChild("HumanoidRootPart") then
        lastPosition = character.HumanoidRootPart.Position
    end
    
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if character and character.Parent then
            updateDistance(character)
            updateQuestGUI(missionTitle, missionDesc, progressLabel)
            
            if checkQuestComplete() and not missionCompleted then
                missionCompleted = true
                print("Missão " .. currentMission .. " concluída!")
                
                spawn(function()
                    wait(2)
                    nextQuest()
                end)
            end
        end
    end)
    
    print("Missão atual: " .. missions[currentMission].title)
end

-- ========================================
-- INICIALIZAÇÃO DO SISTEMA COMPLETO
-- ========================================

local function initializeCompleteSystem()
    print("Inicializando Sistema Completo Integrado...")
    
    -- Verifica partes necessárias
    local arena = workspace:FindFirstChild("BossArena")
    local bossSpawn = arena and arena:FindFirstChild("BossSpawn")
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    local teleporter = workspace:FindFirstChild("TeleporterPart")
    local destination = workspace:FindFirstChild("DestinationPart")
    
    -- Configura sistemas
    if teleporter and destination then
        setupTeleportSystem()
        print("✅ Sistema de Teleporte configurado")
    else
        warn("⚠️ Sistema de Teleporte não configurado (TeleporterPart/DestinationPart não encontradas)")
    end
    
    if arena and bossSpawn and entrance then
        setupArenaEntrance()
        print("✅ Sistema de Boss Fight configurado")
    else
        warn("⚠️ Sistema de Boss Fight não configurado (BossArena/BossSpawn/ArenaEntrance não encontradas)")
    end
    
    -- Sistema de Quest sempre funciona
    print("✅ Sistema de Quest configurado")
    
    print("🎮 Sistema Completo Integrado inicializado com sucesso!")
end

-- Inicializa o sistema
initializeCompleteSystem()

-- Monitora jogadores para sistema de quest
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        initQuestSystem(character)
    end)
end)

-- Limpa jogadores quando saem
Players.PlayerRemoving:Connect(function(player)
    for i, p in pairs(playersInArena) do
        if p == player then
            table.remove(playersInArena, i)
            break
        end
    end
end)

print("🎮 Sistema Completo Integrado carregado com sucesso!")



