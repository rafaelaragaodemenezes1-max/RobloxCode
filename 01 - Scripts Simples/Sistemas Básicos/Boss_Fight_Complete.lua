--[[
    BOSS FIGHT COMPLETO - SISTEMA FINAL
    ==================================
    
    Sistema completo de boss fight com todas as funcionalidades:
    - Câmera dinâmica focada no boss (estilo Dark Souls)
    - Interface de texto em inglês no lado esquerdo
    - Sistema de fases do boss com comportamentos únicos
    - Efeitos visuais avançados e partículas
    - Ataques elaborados do boss
    - Música e sons
    - Sistema de recompensas
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Crie uma parte chamada "BossArena" no workspace
    3. Crie uma parte chamada "BossSpawn" dentro da BossArena
    4. Crie uma parte chamada "ArenaEntrance" no workspace
    5. Teste!
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Variáveis de configuração
local BOSS_HEALTH = 1000
local BOSS_DAMAGE = 50
local BOSS_SPEED = 16
local ATTACK_COOLDOWN = 3
local REWARD_MONEY = 1000
local CAMERA_DISTANCE = 20
local CAMERA_HEIGHT = 10

-- Variáveis do sistema
local bossActive = false
local bossHealth = BOSS_HEALTH
local playersInArena = {}
local lastAttackTime = 0
local currentPhase = 1
local boss = nil
local cameraConnection = nil
local musicConnection = nil

-- Configurações de fase
local PHASE_CONFIGS = {
    [1] = {
        name = "Normal Attack",
        color = Color3.fromRGB(255, 0, 0),
        speed = 16,
        damage = 50,
        attackRange = 15,
        specialAttack = false
    },
    [2] = {
        name = "Rage Mode!",
        color = Color3.fromRGB(255, 100, 0),
        speed = 20,
        damage = 75,
        attackRange = 20,
        specialAttack = true
    },
    [3] = {
        name = "FINAL BOSS!",
        color = Color3.fromRGB(255, 0, 255),
        speed = 25,
        damage = 100,
        attackRange = 25,
        specialAttack = true
    }
}

-- Função para criar interface de texto em inglês
local function createBossUI(player)
    local gui = Instance.new("ScreenGui")
    gui.Name = "BossFightUI"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 400, 0, 250)
    mainFrame.Position = UDim2.new(0, 20, 0, 20)
    mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    mainFrame.BackgroundTransparency = 0.3
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = gui
    
    -- Corner radius
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    -- Título do boss
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(1, 0, 0, 40)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "🔥 EPIC BOSS BATTLE 🔥"
    titleLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    titleLabel.TextScaled = true
    titleLabel.Font = Enum.Font.SourceSansBold
    titleLabel.Parent = mainFrame
    
    -- Barra de vida do boss
    local healthBarBG = Instance.new("Frame")
    healthBarBG.Name = "HealthBarBG"
    healthBarBG.Size = UDim2.new(1, -20, 0, 20)
    healthBarBG.Position = UDim2.new(0, 10, 0, 50)
    healthBarBG.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    healthBarBG.BorderSizePixel = 0
    healthBarBG.Parent = mainFrame
    
    local healthBarCorner = Instance.new("UICorner")
    healthBarCorner.CornerRadius = UDim.new(0, 5)
    healthBarCorner.Parent = healthBarBG
    
    local healthBar = Instance.new("Frame")
    healthBar.Name = "HealthBar"
    healthBar.Size = UDim2.new(1, 0, 1, 0)
    healthBar.Position = UDim2.new(0, 0, 0, 0)
    healthBar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    healthBar.BorderSizePixel = 0
    healthBar.Parent = healthBarBG
    
    local healthBarInnerCorner = Instance.new("UICorner")
    healthBarInnerCorner.CornerRadius = UDim.new(0, 5)
    healthBarInnerCorner.Parent = healthBar
    
    -- Texto de vida
    local healthText = Instance.new("TextLabel")
    healthText.Name = "HealthText"
    healthText.Size = UDim2.new(1, 0, 1, 0)
    healthText.Position = UDim2.new(0, 0, 0, 0)
    healthText.BackgroundTransparency = 1
    healthText.Text = "1000 / 1000 HP"
    healthText.TextColor3 = Color3.new(1, 1, 1)
    healthText.TextScaled = true
    healthText.Font = Enum.Font.SourceSansBold
    healthText.Parent = healthBarBG
    
    -- Texto de fase
    local phaseLabel = Instance.new("TextLabel")
    phaseLabel.Name = "PhaseLabel"
    phaseLabel.Size = UDim2.new(1, -20, 0, 30)
    phaseLabel.Position = UDim2.new(0, 10, 0, 80)
    phaseLabel.BackgroundTransparency = 1
    phaseLabel.Text = "Phase 1 - Normal Attack"
    phaseLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
    phaseLabel.TextScaled = true
    phaseLabel.Font = Enum.Font.SourceSansBold
    phaseLabel.Parent = mainFrame
    
    -- Texto de instruções
    local instructionLabel = Instance.new("TextLabel")
    instructionLabel.Name = "InstructionLabel"
    instructionLabel.Size = UDim2.new(1, -20, 0, 80)
    instructionLabel.Position = UDim2.new(0, 10, 0, 120)
    instructionLabel.BackgroundTransparency = 1
    instructionLabel.Text = "Attack the boss with your sword!\nStay close to deal damage.\nBoss will get stronger each phase!\nWatch for special attacks!"
    instructionLabel.TextColor3 = Color3.new(1, 1, 1)
    instructionLabel.TextScaled = true
    instructionLabel.Font = Enum.Font.SourceSans
    instructionLabel.TextWrapped = true
    instructionLabel.Parent = mainFrame
    
    -- Texto de status
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "StatusLabel"
    statusLabel.Size = UDim2.new(1, -20, 0, 30)
    statusLabel.Position = UDim2.new(0, 10, 0, 210)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Status: Ready to fight!"
    statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    statusLabel.TextScaled = true
    statusLabel.Font = Enum.Font.SourceSansBold
    statusLabel.Parent = mainFrame
    
    return gui
end

-- Função para atualizar a UI do boss
local function updateBossUI(player, health, maxHealth, phase)
    local gui = player.PlayerGui:FindFirstChild("BossFightUI")
    if not gui then return end
    
    local healthBar = gui.MainFrame.HealthBarBG.HealthBar
    local healthText = gui.MainFrame.HealthBarBG.HealthText
    local phaseLabel = gui.MainFrame.PhaseLabel
    local statusLabel = gui.MainFrame.StatusLabel
    
    -- Atualiza barra de vida
    local healthPercent = health / maxHealth
    healthBar.Size = UDim2.new(healthPercent, 0, 1, 0)
    healthText.Text = math.floor(health) .. " / " .. maxHealth .. " HP"
    
    -- Atualiza cor da barra baseada na vida
    if healthPercent > 0.6 then
        healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    elseif healthPercent > 0.3 then
        healthBar.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
    else
        healthBar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    end
    
    -- Atualiza fase
    local phaseConfig = PHASE_CONFIGS[phase]
    if phaseConfig then
        phaseLabel.Text = "Phase " .. phase .. " - " .. phaseConfig.name
        phaseLabel.TextColor3 = phaseConfig.color
    end
    
    -- Atualiza status
    if healthPercent > 0.8 then
        statusLabel.Text = "Status: Boss is healthy!"
        statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    elseif healthPercent > 0.5 then
        statusLabel.Text = "Status: Boss is getting angry!"
        statusLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
    elseif healthPercent > 0.2 then
        statusLabel.Text = "Status: Boss is enraged!"
        statusLabel.TextColor3 = Color3.fromRGB(255, 100, 0)
    else
        statusLabel.Text = "Status: FINAL PHASE! BOSS IS DESPERATE!"
        statusLabel.TextColor3 = Color3.fromRGB(255, 0, 255)
    end
end

-- Função para remover UI do boss
local function removeBossUI(player)
    local gui = player.PlayerGui:FindFirstChild("BossFightUI")
    if gui then
        gui:Destroy()
    end
end

-- Função para configurar câmera dinâmica
local function setupDynamicCamera(player)
    local camera = workspace.CurrentCamera
    if not camera then return end
    
    -- Função para mover a câmera ao redor do boss
    local function updateCamera()
        if not boss or not boss.Parent then return end
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
        
        local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
        local playerPosition = player.Character.HumanoidRootPart.Position
        
        -- Calcula posição da câmera ao redor do boss
        local direction = (playerPosition - bossPosition).Unit
        local cameraOffset = direction * CAMERA_DISTANCE
        local cameraPosition = bossPosition + cameraOffset + Vector3.new(0, CAMERA_HEIGHT, 0)
        
        -- Suaviza o movimento da câmera
        local targetCFrame = CFrame.lookAt(cameraPosition, bossPosition)
        camera.CFrame = camera.CFrame:Lerp(targetCFrame, 0.1)
    end
    
    -- Conecta a atualização da câmera
    cameraConnection = RunService.Heartbeat:Connect(updateCamera)
    
    print("Dynamic camera configured for " .. player.Name)
end

-- Função para parar câmera dinâmica
local function stopDynamicCamera()
    if cameraConnection then
        cameraConnection:Disconnect()
        cameraConnection = nil
    end
end

-- Função para tocar música de boss
local function playBossMusic()
    local music = Instance.new("Sound")
    music.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- Som de exemplo
    music.Volume = 0.5
    music.Looped = true
    music.Parent = SoundService
    
    music:Play()
    musicConnection = music
end

-- Função para parar música de boss
local function stopBossMusic()
    if musicConnection then
        musicConnection:Stop()
        musicConnection:Destroy()
        musicConnection = nil
    end
end

-- Função para criar o boss
local function createBoss()
    local bossSpawn = workspace:FindFirstChild("BossArena"):FindFirstChild("BossSpawn")
    if not bossSpawn then
        warn("BossSpawn not found!")
        return nil
    end
    
    print("Creating boss at position: " .. tostring(bossSpawn.Position))
    
    -- Cria o modelo do boss
    local boss = Instance.new("Model")
    boss.Name = "EpicBoss"
    boss.Parent = workspace
    
    -- Cria o RootPart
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
    
    print("Boss created successfully at position: " .. tostring(rootPart.Position))
    return boss
end

-- Função para determinar a fase do boss
local function getBossPhase(health, maxHealth)
    local healthPercent = health / maxHealth
    if healthPercent > 0.6 then
        return 1
    elseif healthPercent > 0.3 then
        return 2
    else
        return 3
    end
end

-- Função para ataque especial do boss
local function specialAttack(boss, phase)
    local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
    local phaseConfig = PHASE_CONFIGS[phase]
    
    if phase == 2 then
        -- Ataque de raio
        for i = 1, 3 do
            local angle = (i - 1) * 120
            local direction = Vector3.new(math.cos(math.rad(angle)), 0, math.sin(math.rad(angle)))
            local targetPosition = bossPosition + direction * 30
            
            -- Cria raio
            local lightning = Instance.new("Part")
            lightning.Name = "Lightning"
            lightning.Size = Vector3.new(0.2, 20, 0.2)
            lightning.Position = targetPosition + Vector3.new(0, 10, 0)
            lightning.Material = Enum.Material.Neon
            lightning.Color = Color3.fromRGB(255, 255, 0)
            lightning.Transparency = 0.3
            lightning.Anchored = true
            lightning.CanCollide = false
            lightning.Parent = workspace
            
            -- Efeito de explosão
            local explosion = Instance.new("Explosion")
            explosion.Position = targetPosition
            explosion.BlastRadius = 10
            explosion.BlastPressure = 0
            explosion.Parent = workspace
            
            Debris:AddItem(lightning, 2)
        end
        
    elseif phase == 3 then
        -- Ataque de área
        local explosion = Instance.new("Explosion")
        explosion.Position = bossPosition
        explosion.BlastRadius = 30
        explosion.BlastPressure = 0
        explosion.Parent = workspace
        
        -- Efeito de partículas
        local attachment = Instance.new("Attachment")
        attachment.Parent = boss:FindFirstChild("Torso")
        
        local particles = Instance.new("ParticleEmitter")
        particles.Parent = attachment
        particles.Texture = "rbxasset://textures/particles/fire_main.dds"
        particles.Lifetime = NumberRange.new(2, 4)
        particles.Rate = 500
        particles.SpreadAngle = Vector2.new(360, 360)
        particles.Speed = NumberRange.new(10, 30)
        particles.Color = ColorSequence.new(Color3.fromRGB(255, 0, 255))
        particles.Size = NumberSequence.new{
            NumberSequenceKeypoint.new(0, 2),
            NumberSequenceKeypoint.new(0.5, 1),
            NumberSequenceKeypoint.new(1, 0)
        }
        
        Debris:AddItem(attachment, 3)
    end
end

-- Função para atacar jogadores (com fases e ataques especiais)
local function attackPlayers(boss)
    local currentTime = tick()
    if currentTime - lastAttackTime < ATTACK_COOLDOWN then
        return
    end
    
    lastAttackTime = currentTime
    
    local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local currentPhase = getBossPhase(humanoid.Health, humanoid.MaxHealth)
    local phaseConfig = PHASE_CONFIGS[currentPhase]
    
    -- Ataque especial ocasional
    if phaseConfig.specialAttack and math.random() < 0.3 then
        specialAttack(boss, currentPhase)
    end
    
    local damage = phaseConfig.damage
    local attackRange = phaseConfig.attackRange
    
    for _, player in pairs(playersInArena) do
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local playerPosition = player.Character.HumanoidRootPart.Position
            local distance = (bossPosition - playerPosition).Magnitude
            
            if distance <= attackRange then
                local playerHumanoid = player.Character:FindFirstChild("Humanoid")
                if playerHumanoid then
                    playerHumanoid.Health = playerHumanoid.Health - damage
                    
                    -- Efeito visual de dano
                    local damageEffect = Instance.new("Explosion")
                    damageEffect.Position = playerPosition
                    damageEffect.BlastRadius = 5
                    damageEffect.BlastPressure = 0
                    damageEffect.Parent = workspace
                    
                    print(player.Name .. " received " .. damage .. " damage!")
                end
            end
        end
    end
end

-- Função para mover o boss em direção aos jogadores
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
        label.Text = "🎉 BOSS DEFEATED! 🎉\nReward: $" .. REWARD_MONEY
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextScaled = true
        label.Font = Enum.Font.SourceSansBold
        label.Parent = frame
        
        Debris:AddItem(gui, 5)
        print(player.Name .. " received $" .. REWARD_MONEY .. " for defeating the boss!")
    end
end

-- Função para fechar a arena
local function closeArena(bossPosition)
    print("Creating arena barrier at position: " .. tostring(bossPosition))
    
    local walls = {}
    local arenaSize = 25
    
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
    
    print("Arena closed around boss! Total walls: " .. #walls)
end

-- Função para abrir a arena
local function openArena()
    for _, wall in pairs(workspace:GetChildren()) do
        if wall.Name == "ArenaWall" then
            wall:Destroy()
        end
    end
    print("Arena opened!")
end

-- Função principal da boss fight
local function startBossFight()
    if bossActive then return end
    
    bossActive = true
    print("BOSS FIGHT STARTED!")
    
    -- Toca música de boss
    playBossMusic()
    
    -- Cria o boss
    boss = createBoss()
    if not boss then return end
    
    -- Fecha a arena
    local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
    closeArena(bossPosition)
    
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Cria UI para todos os jogadores na arena
    for _, player in pairs(playersInArena) do
        createBossUI(player)
        setupDynamicCamera(player)
    end
    
    -- Loop principal da boss fight
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if not boss or not boss.Parent then
            connection:Disconnect()
            return
        end
        
        -- Verifica se o boss morreu
        if humanoid.Health <= 0 then
            connection:Disconnect()
            bossActive = false
            
            -- Para câmera dinâmica e música
            stopDynamicCamera()
            stopBossMusic()
            
            -- Remove UI do boss
            for _, player in pairs(playersInArena) do
                removeBossUI(player)
            end
            
            -- Efeito de morte
            local explosion = Instance.new("Explosion")
            explosion.Position = boss:FindFirstChild("HumanoidRootPart").Position
            explosion.BlastRadius = 20
            explosion.BlastPressure = 0
            explosion.Parent = workspace
            
            -- Remove o boss
            boss:Destroy()
            
            -- Dá recompensas
            giveRewards()
            
            -- Abre a arena
            openArena()
            
            -- Limpa a lista de jogadores
            playersInArena = {}
            
            print("BOSS DEFEATED! Boss fight finished!")
            return
        end
        
        -- Move o boss
        moveBossToPlayers(boss)
        
        -- Ataca jogadores
        attackPlayers(boss)
        
        -- Atualiza UI para todos os jogadores
        for _, player in pairs(playersInArena) do
            local currentPhase = getBossPhase(humanoid.Health, humanoid.MaxHealth)
            updateBossUI(player, humanoid.Health, humanoid.MaxHealth, currentPhase)
        end
    end)
end

-- Função para dar arma ao jogador
local function giveWeaponToPlayer(player)
    if not player.Character then return end
    
    local existingSword = player.Backpack:FindFirstChild("BossSword")
    if existingSword then
        print(player.Name .. " already has the sword!")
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
        if not boss then 
            print("Boss not found!")
            return 
        end
        
        local bossHumanoid = boss:FindFirstChild("Humanoid")
        if not bossHumanoid then 
            print("Boss Humanoid not found!")
            return 
        end
        
        local distance = (character.HumanoidRootPart.Position - boss.HumanoidRootPart.Position).Magnitude
        
        if distance <= 10 then
            bossHumanoid.Health = bossHumanoid.Health - 25
            print("Boss received 25 damage! Remaining health: " .. bossHumanoid.Health)
            
            -- Efeito visual
            local explosion = Instance.new("Explosion")
            explosion.Position = boss.HumanoidRootPart.Position
            explosion.BlastRadius = 5
            explosion.BlastPressure = 0
            explosion.Parent = workspace
        else
            print("Too far from boss! Distance: " .. math.floor(distance))
        end
    end)
    
    print("Weapon given to " .. player.Name)
end

-- Função para configurar a entrada da arena
local function setupArenaEntrance()
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if not entrance then
        warn("ArenaEntrance not found!")
        return
    end
    
    local existingPrompt = entrance:FindFirstChild("ProximityPrompt")
    if existingPrompt then
        existingPrompt:Destroy()
    end
    
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "BossFightPrompt"
    prompt.Parent = entrance
    prompt.ActionText = "Start Boss Fight"
    prompt.ObjectText = "Press E to enter the arena"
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
            label.Text = "⚠️ BOSS FIGHT IN PROGRESS! ⚠️"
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
                
                print(player.Name .. " entered the arena!")
            end
        end
    end)
    
    print("Arena entrance configured!")
end

-- Função principal de inicialização
local function initializeBossFightSystem()
    print("Initializing Complete Boss Fight System...")
    
    local arena = workspace:FindFirstChild("BossArena")
    if not arena then
        warn("WARNING: 'BossArena' not found! Create a part with this name in workspace.")
        return
    end
    
    local bossSpawn = arena:FindFirstChild("BossSpawn")
    if not bossSpawn then
        warn("WARNING: 'BossSpawn' not found inside BossArena!")
        return
    end
    
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if not entrance then
        warn("WARNING: 'ArenaEntrance' not found! Create a part with this name in workspace.")
        return
    end
    
    setupArenaEntrance()
    
    print("Complete Boss Fight System initialized successfully!")
    print("- Arena: " .. arena.Name)
    print("- Boss Spawn: " .. bossSpawn.Name)
    print("- Entrance: " .. entrance.Name)
    print("- Boss Health: " .. BOSS_HEALTH)
    print("- Boss Damage: " .. BOSS_DAMAGE)
    print("- Reward: $" .. REWARD_MONEY)
    print("- Features: Dynamic Camera, Phase System, Special Attacks, Visual Effects")
end

-- Inicializa o sistema
initializeBossFightSystem()

-- Monitora se as partes são adicionadas posteriormente
workspace.ChildAdded:Connect(function(child)
    if child.Name == "BossArena" and child:IsA("Model") then
        print("Arena detected! Configuring...")
        initializeBossFightSystem()
    end
end)

-- Limpa jogadores quando saem
Players.PlayerRemoving:Connect(function(player)
    for i, p in pairs(playersInArena) do
        if p == player then
            table.remove(playersInArena, i)
            removeBossUI(player)
            break
        end
    end
end)

print("Complete Boss Fight System loaded successfully!")




