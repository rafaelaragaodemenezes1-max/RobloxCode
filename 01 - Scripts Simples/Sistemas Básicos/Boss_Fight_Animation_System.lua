--[[
    BOSS FIGHT COM SISTEMA DE ANIMAÇÕES
    ===================================
    
    Sistema de boss fight com animações do Roblox:
    - Animações de ataque por fase
    - Animações de movimento
    - Animações de transição de fase
    - Efeitos visuais sincronizados
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Crie as partes necessárias (BossArena, BossSpawn, ArenaEntrance)
    3. Crie animações no Roblox Studio
    4. Teste!
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimationService = game:GetService("AnimationService")

-- Variáveis de configuração
local CONFIG = {
    -- Configurações do Boss
    BOSS_HEALTH = 1000,
    BOSS_DAMAGE = 50,
    BOSS_SPEED = 16,
    ATTACK_COOLDOWN = 3,
    REWARD_MONEY = 1000,
    
    -- Configurações da Câmera
    CAMERA_DISTANCE = 25,
    CAMERA_HEIGHT = 12,
    CAMERA_SMOOTHNESS = 0.08,
    
    -- Configurações de Debug
    DEBUG_MODE = true,
    SHOW_ANIMATIONS = true
}

-- Variáveis do sistema
local bossActive = false
local bossHealth = CONFIG.BOSS_HEALTH
local playersInArena = {}
local lastAttackTime = 0
local currentPhase = 1
local boss = nil
local cameraConnection = nil
local lastUIUpdate = 0

-- Configurações de fase com animações
local PHASE_CONFIGS = {
    [1] = {
        name = "Normal Attack",
        color = Color3.fromRGB(255, 0, 0),
        speed = 16,
        damage = 50,
        attackRange = 15,
        specialAttack = false,
        specialAttackChance = 0,
        bossScale = 1.0,
        animations = {
            idle = "rbxassetid://0", -- Substitua pelo ID da animação
            attack = "rbxassetid://0",
            walk = "rbxassetid://0",
            special = "rbxassetid://0"
        }
    },
    [2] = {
        name = "Rage Mode!",
        color = Color3.fromRGB(255, 100, 0),
        speed = 20,
        damage = 75,
        attackRange = 20,
        specialAttack = true,
        specialAttackChance = 0.3,
        bossScale = 1.2,
        animations = {
            idle = "rbxassetid://0",
            attack = "rbxassetid://0",
            walk = "rbxassetid://0",
            special = "rbxassetid://0"
        }
    },
    [3] = {
        name = "FINAL BOSS!",
        color = Color3.fromRGB(255, 0, 255),
        speed = 25,
        damage = 100,
        attackRange = 25,
        specialAttack = true,
        specialAttackChance = 0.5,
        bossScale = 1.5,
        animations = {
            idle = "rbxassetid://0",
            attack = "rbxassetid://0",
            walk = "rbxassetid://0",
            special = "rbxassetid://0"
        }
    }
}

-- ===== SISTEMA DE ANIMAÇÕES =====
local AnimationManager = {}

-- Função para carregar animação
function AnimationManager.loadAnimation(boss, animationId, animationName)
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return nil end
    
    local animation = Instance.new("Animation")
    animation.AnimationId = animationId
    animation.Name = animationName
    
    local animationTrack = humanoid:LoadAnimation(animation)
    return animationTrack
end

-- Função para tocar animação
function AnimationManager.playAnimation(boss, animationName, phase)
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local phaseConfig = PHASE_CONFIGS[phase]
    if not phaseConfig then return end
    
    local animationId = phaseConfig.animations[animationName]
    if not animationId or animationId == "rbxassetid://0" then
        Debug.log("Animation not found: " .. animationName, "WARNING")
        return
    end
    
    -- Para animações anteriores
    for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
        if track.Animation.Name == animationName then
            track:Stop()
        end
    end
    
    -- Carrega e toca a nova animação
    local animationTrack = AnimationManager.loadAnimation(boss, animationId, animationName)
    if animationTrack then
        animationTrack:Play()
        Debug.log("Playing animation: " .. animationName .. " (Phase " .. phase .. ")", "INFO")
    end
end

-- Função para parar todas as animações
function AnimationManager.stopAllAnimations(boss)
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
        track:Stop()
    end
end

-- Função para criar animações básicas (se não tiver animações customizadas)
function AnimationManager.createBasicAnimations(boss)
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Animação de idle básica
    local idleAnimation = Instance.new("Animation")
    idleAnimation.AnimationId = "rbxassetid://507766388" -- Animação de idle padrão
    idleAnimation.Name = "Idle"
    
    local idleTrack = humanoid:LoadAnimation(idleAnimation)
    idleTrack:Play()
    
    -- Animação de walk básica
    local walkAnimation = Instance.new("Animation")
    walkAnimation.AnimationId = "rbxassetid://507777826" -- Animação de walk padrão
    walkAnimation.Name = "Walk"
    
    local walkTrack = humanoid:LoadAnimation(walkAnimation)
    walkTrack:Play()
    
    Debug.log("Basic animations loaded", "INFO")
end

-- ===== SISTEMA DE DEBUG =====
local Debug = {}
function Debug.log(message, level)
    if not CONFIG.DEBUG_MODE then return end
    
    local prefix = ""
    if level == "ERROR" then
        prefix = "❌ [ERROR] "
    elseif level == "WARNING" then
        prefix = "⚠️ [WARNING] "
    elseif level == "INFO" then
        prefix = "ℹ️ [INFO] "
    else
        prefix = "🔍 [DEBUG] "
    end
    
    print(prefix .. message)
end

-- ===== SISTEMA DE RIGS COM ANIMAÇÕES =====
local RigManager = {}

-- Função para criar boss com Rig e animações
function RigManager.createBossRig()
    local bossSpawn = workspace:FindFirstChild("BossArena"):FindFirstChild("BossSpawn")
    if not bossSpawn then
        Debug.log("BossSpawn not found!", "ERROR")
        return nil
    end
    
    Debug.log("Creating boss with Roblox Rig and Animations...", "INFO")
    
    -- Cria o modelo do boss
    local boss = Instance.new("Model")
    boss.Name = "EpicBoss"
    boss.Parent = workspace
    
    -- Cria o Humanoid primeiro
    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = CONFIG.BOSS_HEALTH
    humanoid.Health = CONFIG.BOSS_HEALTH
    humanoid.WalkSpeed = CONFIG.BOSS_SPEED
    humanoid.JumpPower = 50
    humanoid.HipHeight = 0
    humanoid.Parent = boss
    
    -- Cria as partes do Rig R15
    local parts = {
        {Name = "Head", Size = Vector3.new(2, 1, 1), Position = Vector3.new(0, 1.5, 0)},
        {Name = "Torso", Size = Vector3.new(2, 2, 1), Position = Vector3.new(0, 0, 0)},
        {Name = "Left Arm", Size = Vector3.new(1, 2, 1), Position = Vector3.new(-1.5, 0, 0)},
        {Name = "Right Arm", Size = Vector3.new(1, 2, 1), Position = Vector3.new(1.5, 0, 0)},
        {Name = "Left Leg", Size = Vector3.new(1, 2, 1), Position = Vector3.new(-0.5, -2, 0)},
        {Name = "Right Leg", Size = Vector3.new(1, 2, 1), Position = Vector3.new(0.5, -2, 0)}
    }
    
    local rootPart = nil
    
    for _, partData in pairs(parts) do
        local part = Instance.new("Part")
        part.Name = partData.Name
        part.Size = partData.Size
        part.Position = bossSpawn.Position + partData.Position
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(255, 0, 0)
        part.Shape = Enum.PartType.Block
        part.Anchored = false
        part.CanCollide = true
        part.Parent = boss
        
        -- Define o RootPart
        if partData.Name == "Torso" then
            rootPart = part
        end
        
        -- Cria attachments para joints
        local attachment = Instance.new("Attachment")
        attachment.Name = partData.Name .. "Attachment"
        attachment.Parent = part
    end
    
    -- Define o RootPart
    if rootPart then
        humanoid.RootPart = rootPart
        rootPart.Name = "HumanoidRootPart"
    end
    
    -- Cria joints para conectar as partes
    RigManager.createJoints(boss)
    
    -- Adiciona efeitos visuais
    RigManager.addBossEffects(boss)
    
    -- Carrega animações básicas
    AnimationManager.createBasicAnimations(boss)
    
    Debug.log("Boss Rig with Animations created successfully!", "INFO")
    return boss
end

-- Função para criar joints entre as partes
function RigManager.createJoints(boss)
    local torso = boss:FindFirstChild("Torso")
    local head = boss:FindFirstChild("Head")
    local leftArm = boss:FindFirstChild("Left Arm")
    local rightArm = boss:FindFirstChild("Right Arm")
    local leftLeg = boss:FindFirstChild("Left Leg")
    local rightLeg = boss:FindFirstChild("Right Leg")
    
    if not torso then return end
    
    -- Conecta a cabeça ao torso
    if head then
        local neckJoint = Instance.new("BallSocketConstraint")
        neckJoint.Name = "Neck"
        neckJoint.Attachment0 = torso:FindFirstChild("TorsoAttachment")
        neckJoint.Attachment1 = head:FindFirstChild("HeadAttachment")
        neckJoint.Parent = torso
    end
    
    -- Conecta os braços ao torso
    if leftArm then
        local leftShoulder = Instance.new("BallSocketConstraint")
        leftShoulder.Name = "Left Shoulder"
        leftShoulder.Attachment0 = torso:FindFirstChild("TorsoAttachment")
        leftShoulder.Attachment1 = leftArm:FindFirstChild("Left ArmAttachment")
        leftShoulder.Parent = torso
    end
    
    if rightArm then
        local rightShoulder = Instance.new("BallSocketConstraint")
        rightShoulder.Name = "Right Shoulder"
        rightShoulder.Attachment0 = torso:FindFirstChild("TorsoAttachment")
        rightShoulder.Attachment1 = rightArm:FindFirstChild("Right ArmAttachment")
        rightShoulder.Parent = torso
    end
    
    -- Conecta as pernas ao torso
    if leftLeg then
        local leftHip = Instance.new("BallSocketConstraint")
        leftHip.Name = "Left Hip"
        leftHip.Attachment0 = torso:FindFirstChild("TorsoAttachment")
        leftHip.Attachment1 = leftLeg:FindFirstChild("Left LegAttachment")
        leftHip.Parent = torso
    end
    
    if rightLeg then
        local rightHip = Instance.new("BallSocketConstraint")
        rightHip.Name = "Right Hip"
        rightHip.Attachment0 = torso:FindFirstChild("TorsoAttachment")
        rightHip.Attachment1 = rightLeg:FindFirstChild("Right LegAttachment")
        rightHip.Parent = torso
    end
end

-- Função para adicionar efeitos visuais ao boss
function RigManager.addBossEffects(boss)
    local torso = boss:FindFirstChild("Torso")
    if not torso then return end
    
    -- Efeito de partículas
    local attachment = Instance.new("Attachment")
    attachment.Name = "BossParticles"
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
    
    -- Efeito de brilho
    local pointLight = Instance.new("PointLight")
    pointLight.Color = Color3.fromRGB(255, 0, 0)
    pointLight.Brightness = 2
    pointLight.Range = 20
    pointLight.Parent = torso
end

-- Função para escalar o boss baseado na fase
function RigManager.scaleBoss(boss, scale)
    for _, part in pairs(boss:GetChildren()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            part.Size = part.Size * scale
        end
    end
end

-- ===== SISTEMA DE ATAQUES COM ANIMAÇÕES =====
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
    
    -- Toca animação de ataque
    AnimationManager.playAnimation(boss, "attack", currentPhase)
    
    -- Ataque especial ocasional
    if phaseConfig.specialAttack and math.random() < phaseConfig.specialAttackChance then
        AnimationManager.playAnimation(boss, "special", currentPhase)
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
                    
                    Debug.log(player.Name .. " received " .. damage .. " damage!", "INFO")
                end
            end
        end
    end
end

-- ===== SISTEMA DE FASES COM ANIMAÇÕES =====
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

local function updateBossPhase(newPhase)
    if newPhase ~= currentPhase then
        currentPhase = newPhase
        Debug.log("Boss entered Phase " .. newPhase, "INFO")
        
        -- Escala o boss baseado na fase
        if boss then
            local phaseConfig = PHASE_CONFIGS[newPhase]
            if phaseConfig then
                RigManager.scaleBoss(boss, phaseConfig.bossScale)
                
                -- Toca animação de transição de fase
                AnimationManager.playAnimation(boss, "special", newPhase)
            end
        end
        
        if CONFIG.SHOW_ANIMATIONS then
            -- Efeito visual de mudança de fase
            for _, player in pairs(playersInArena) do
                local gui = player.PlayerGui:FindFirstChild("BossFightUI")
                if gui then
                    local phaseLabel = gui.MainFrame.PhaseLabel
                    phaseLabel.TextColor3 = PHASE_CONFIGS[newPhase].color
                    
                    -- Animação de piscar
                    local tween = TweenService:Create(phaseLabel,
                        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true),
                        {TextTransparency = 0.5}
                    )
                    tween:Play()
                    
                    wait(2)
                    tween:Cancel()
                    phaseLabel.TextTransparency = 0
                end
            end
        end
    end
end

-- ===== SISTEMA DE ATAQUES ESPECIAIS =====
local function specialAttack(boss, phase)
    local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
    local phaseConfig = PHASE_CONFIGS[phase]
    
    Debug.log("Special attack triggered in phase " .. phase, "INFO")
    
    if phase == 2 then
        -- Ataque de raio múltiplo
        for i = 1, 3 do
            local angle = (i - 1) * 120
            local direction = Vector3.new(math.cos(math.rad(angle)), 0, math.sin(math.rad(angle)))
            local targetPosition = bossPosition + direction * 30
            
            local lightning = Instance.new("Part")
            lightning.Name = "BossParticle"
            lightning.Size = Vector3.new(0.2, 20, 0.2)
            lightning.Position = targetPosition + Vector3.new(0, 10, 0)
            lightning.Material = Enum.Material.Neon
            lightning.Color = Color3.fromRGB(255, 255, 0)
            lightning.Transparency = 0.3
            lightning.Anchored = true
            lightning.CanCollide = false
            lightning:SetAttribute("CreatedTime", tick())
            lightning.Parent = workspace
            
            local explosion = Instance.new("Explosion")
            explosion.Position = targetPosition
            explosion.BlastRadius = 10
            explosion.BlastPressure = 0
            explosion.Parent = workspace
            
            Debris:AddItem(lightning, 2)
        end
        
    elseif phase == 3 then
        -- Ataque de área devastador
        local explosion = Instance.new("Explosion")
        explosion.Position = bossPosition
        explosion.BlastRadius = 30
        explosion.BlastPressure = 0
        explosion.Parent = workspace
        
        -- Efeito de partículas massivo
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

-- ===== SISTEMA DE INTERFACE =====
local function createBossUI(player)
    local gui = Instance.new("ScreenGui")
    gui.Name = "BossFightUI"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 450, 0, 300)
    mainFrame.Position = UDim2.new(0, 20, 0, 20)
    mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    mainFrame.BackgroundTransparency = 0.2
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = gui
    
    -- Corner radius
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = mainFrame
    
    -- Borda brilhante
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 100, 100)
    stroke.Thickness = 3
    stroke.Parent = mainFrame
    
    -- Título do boss
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(1, 0, 0, 50)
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
    healthBarBG.Size = UDim2.new(1, -20, 0, 25)
    healthBarBG.Position = UDim2.new(0, 10, 0, 60)
    healthBarBG.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    healthBarBG.BorderSizePixel = 0
    healthBarBG.Parent = mainFrame
    
    local healthBarCorner = Instance.new("UICorner")
    healthBarCorner.CornerRadius = UDim.new(0, 8)
    healthBarCorner.Parent = healthBarBG
    
    local healthBar = Instance.new("Frame")
    healthBar.Name = "HealthBar"
    healthBar.Size = UDim2.new(1, 0, 1, 0)
    healthBar.Position = UDim2.new(0, 0, 0, 0)
    healthBar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    healthBar.BorderSizePixel = 0
    healthBar.Parent = healthBarBG
    
    local healthBarInnerCorner = Instance.new("UICorner")
    healthBarInnerCorner.CornerRadius = UDim.new(0, 8)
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
    phaseLabel.Size = UDim2.new(1, -20, 0, 35)
    phaseLabel.Position = UDim2.new(0, 10, 0, 95)
    phaseLabel.BackgroundTransparency = 1
    phaseLabel.Text = "Phase 1 - Normal Attack"
    phaseLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
    phaseLabel.TextScaled = true
    phaseLabel.Font = Enum.Font.SourceSansBold
    phaseLabel.Parent = mainFrame
    
    -- Texto de instruções
    local instructionLabel = Instance.new("TextLabel")
    instructionLabel.Name = "InstructionLabel"
    instructionLabel.Size = UDim2.new(1, -20, 0, 120)
    instructionLabel.Position = UDim2.new(0, 10, 0, 140)
    instructionLabel.BackgroundTransparency = 1
    instructionLabel.Text = "Attack the boss with your sword!\nStay close to deal damage.\nBoss will get stronger each phase!\nWatch for special attacks!\nAnimations make the fight epic!"
    instructionLabel.TextColor3 = Color3.new(1, 1, 1)
    instructionLabel.TextScaled = true
    instructionLabel.Font = Enum.Font.SourceSans
    instructionLabel.TextWrapped = true
    instructionLabel.Parent = mainFrame
    
    -- Texto de status
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "StatusLabel"
    statusLabel.Size = UDim2.new(1, -20, 0, 35)
    statusLabel.Position = UDim2.new(0, 10, 0, 270)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Status: Ready to fight!"
    statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    statusLabel.TextScaled = true
    statusLabel.Font = Enum.Font.SourceSansBold
    statusLabel.Parent = mainFrame
    
    Debug.log("Boss UI created for " .. player.Name, "INFO")
    return gui
end

-- ===== SISTEMA DE CÂMERA DINÂMICA =====
local function setupDynamicCamera(player)
    local camera = workspace.CurrentCamera
    if not camera then 
        Debug.log("Camera not found for " .. player.Name, "ERROR")
        return 
    end
    
    local function updateCamera()
        if not boss or not boss.Parent then return end
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
        
        local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
        local playerPosition = player.Character.HumanoidRootPart.Position
        
        -- Calcula posição da câmera ao redor do boss
        local direction = (playerPosition - bossPosition).Unit
        local cameraOffset = direction * CONFIG.CAMERA_DISTANCE
        local cameraPosition = bossPosition + cameraOffset + Vector3.new(0, CONFIG.CAMERA_HEIGHT, 0)
        
        -- Suaviza o movimento da câmera
        local targetCFrame = CFrame.lookAt(cameraPosition, bossPosition)
        camera.CFrame = camera.CFrame:Lerp(targetCFrame, CONFIG.CAMERA_SMOOTHNESS)
    end
    
    cameraConnection = RunService.Heartbeat:Connect(updateCamera)
    Debug.log("Dynamic camera configured for " .. player.Name, "INFO")
end

-- ===== SISTEMA PRINCIPAL =====
local function startBossFight()
    if bossActive then return end
    
    bossActive = true
    Debug.log("BOSS FIGHT WITH ANIMATIONS STARTED!", "INFO")
    
    -- Cria o boss com Rig e animações
    boss = RigManager.createBossRig()
    if not boss then return end
    
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Cria UI para todos os jogadores
    for _, player in pairs(playersInArena) do
        createBossUI(player)
        setupDynamicCamera(player)
    end
    
    -- Loop principal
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
            
            stopDynamicCamera()
            
            for _, player in pairs(playersInArena) do
                local gui = player.PlayerGui:FindFirstChild("BossFightUI")
                if gui then gui:Destroy() end
            end
            
            boss:Destroy()
            playersInArena = {}
            
            Debug.log("BOSS DEFEATED!", "INFO")
            return
        end
        
        -- Atualiza fase do boss
        local newPhase = getBossPhase(humanoid.Health, humanoid.MaxHealth)
        updateBossPhase(newPhase)
        
        -- Atualiza UI
        if tick() - lastUIUpdate > 0.1 then
            for _, player in pairs(playersInArena) do
                updateBossUI(player, humanoid.Health, humanoid.MaxHealth, newPhase)
            end
            lastUIUpdate = tick()
        end
        
        -- Ataca jogadores
        attackPlayers(boss)
    end)
end

-- ===== FUNÇÕES AUXILIARES =====
local function stopDynamicCamera()
    if cameraConnection then
        cameraConnection:Disconnect()
        cameraConnection = nil
    end
end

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
    
    -- Atualiza cor da barra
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

-- ===== SISTEMA DE ARMA =====
local function giveWeaponToPlayer(player)
    if not player.Character then return end
    
    local existingSword = player.Backpack:FindFirstChild("BossSword")
    if existingSword then
        Debug.log(player.Name .. " already has the sword!", "INFO")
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
            Debug.log("Boss not found!", "ERROR")
            return 
        end
        
        local bossHumanoid = boss:FindFirstChild("Humanoid")
        if not bossHumanoid then 
            Debug.log("Boss Humanoid not found!", "ERROR")
            return 
        end
        
        local distance = (character.HumanoidRootPart.Position - boss.HumanoidRootPart.Position).Magnitude
        
        if distance <= 10 then
            bossHumanoid.Health = bossHumanoid.Health - 25
            Debug.log("Boss received 25 damage! Remaining health: " .. bossHumanoid.Health, "INFO")
            
            -- Efeito visual
            local explosion = Instance.new("Explosion")
            explosion.Position = boss.HumanoidRootPart.Position
            explosion.BlastRadius = 5
            explosion.BlastPressure = 0
            explosion.Parent = workspace
        else
            Debug.log("Too far from boss! Distance: " .. math.floor(distance), "DEBUG")
        end
    end)
    
    Debug.log("Weapon given to " .. player.Name, "INFO")
end

-- ===== SISTEMA DE ENTRADA =====
local function setupArenaEntrance()
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if not entrance then
        Debug.log("ArenaEntrance not found!", "ERROR")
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
            Debug.log("Boss fight already active!", "WARNING")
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
                
                Debug.log(player.Name .. " entered the arena!", "INFO")
            end
        end
    end)
    
    Debug.log("Arena entrance configured!", "INFO")
end

-- ===== INICIALIZAÇÃO =====
local function initializeBossFightSystem()
    Debug.log("Initializing Boss Fight with Animation System...", "INFO")
    
    local arena = workspace:FindFirstChild("BossArena")
    if not arena then
        Debug.log("BossArena not found! Create a part with this name in workspace.", "ERROR")
        return
    end
    
    local bossSpawn = arena:FindFirstChild("BossSpawn")
    if not bossSpawn then
        Debug.log("BossSpawn not found inside BossArena!", "ERROR")
        return
    end
    
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if not entrance then
        Debug.log("ArenaEntrance not found! Create a part with this name in workspace.", "ERROR")
        return
    end
    
    setupArenaEntrance()
    
    Debug.log("Boss Fight with Animation System initialized successfully!", "INFO")
    Debug.log("Features: Dynamic Camera, English UI, Phase System, Roblox Rig Boss, Animations", "INFO")
end

-- ===== INICIALIZAÇÃO =====
initializeBossFightSystem()

workspace.ChildAdded:Connect(function(child)
    if child.Name == "BossArena" and child:IsA("Model") then
        Debug.log("Arena detected! Configuring...", "INFO")
        initializeBossFightSystem()
    end
end)

Players.PlayerRemoving:Connect(function(player)
    for i, p in pairs(playersInArena) do
        if p == player then
            table.remove(playersInArena, i)
            local gui = player.PlayerGui:FindFirstChild("BossFightUI")
            if gui then gui:Destroy() end
            break
        end
    end
end)

Debug.log("Boss Fight with Animation System loaded successfully!", "INFO")




