--[[
    SISTEMA COMPLETO: TELEPORTE + BOSS FIGHT
    =======================================
    
    Este script combina:
    - Sistema de teleporte com ProximityPrompt
    - Sistema de boss fight completo
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Para TELEPORTE:
       - Crie "TeleporterPart" (origem)
       - Crie "DestinationPart" (destino)
    3. Para BOSS FIGHT:
       - Crie "BossArena" (pasta)
       - Dentro dela, crie "BossSpawn" e "ArenaEntrance"
    
    CARACTERÍSTICAS:
    - Teleporte funcional
    - Boss fight completo
    - Sem conflitos entre sistemas
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

-- ========================================
-- CONFIGURAÇÕES DO TELEPORTE
-- ========================================
local TELEPORT_COOLDOWN = 2
local TELEPORT_SOUND_ID = "rbxasset://sounds/electronicpingshort.wav"
local TELEPORT_EFFECT_COLOR = Color3.fromRGB(0, 255, 255)

-- ========================================
-- CONFIGURAÇÕES DO BOSS FIGHT
-- ========================================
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

-- ========================================
-- SISTEMA DE TELEPORTE
-- ========================================

-- Função para criar efeito visual no teleporte
local function createTeleportEffect(part, isDestination)
    local attachment = Instance.new("Attachment")
    attachment.Name = "TeleportEffect"
    attachment.Parent = part
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Lifetime = NumberRange.new(0.5, 1.0)
    particles.Rate = 100
    particles.SpreadAngle = Vector2.new(45, 45)
    particles.Speed = NumberRange.new(5, 10)
    particles.Color = ColorSequence.new(TELEPORT_EFFECT_COLOR)
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 1),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    -- Efeito de brilho na parte
    local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, true)
    local tween = TweenService:Create(part, tweenInfo, {
        Color = TELEPORT_EFFECT_COLOR,
        Material = Enum.Material.Neon
    })
    
    if isDestination then
        tween:Play()
    end
    
    -- Remove o efeito após 2 segundos
    Debris:AddItem(attachment, 2)
    if not isDestination then
        tween:Play()
    end
end

-- Função para tocar som de teleporte
local function playTeleportSound()
    local sound = Instance.new("Sound")
    sound.SoundId = TELEPORT_SOUND_ID
    sound.Volume = 0.5
    sound.Parent = SoundService
    sound:Play()
    
    sound.Ended:Connect(function()
        sound:Destroy()
    end)
end

-- Função principal de teleporte
local function teleportPlayer(player, destinationPart)
    if not player or not player.Character or not destinationPart then
        warn("Erro: Jogador ou parte de destino inválida")
        return
    end
    
    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then
        warn("Erro: HumanoidRootPart não encontrado no jogador " .. player.Name)
        return
    end
    
    -- Efeito visual na origem
    createTeleportEffect(workspace:FindFirstChild("TeleporterPart"), false)
    
    -- Toca o som
    playTeleportSound()
    
    -- Teleporta o jogador
    humanoidRootPart.CFrame = destinationPart.CFrame + Vector3.new(0, 5, 0)
    
    -- Efeito visual no destino
    createTeleportEffect(destinationPart, true)
    
    print("Jogador " .. player.Name .. " foi teleportado com sucesso!")
end

-- Função para verificar se o jogador pode usar o teleporte (cooldown)
local function canPlayerTeleport(player)
    local currentTime = tick()
    local lastTeleport = teleportCooldowns[player.UserId]
    
    if not lastTeleport or (currentTime - lastTeleport) >= TELEPORT_COOLDOWN then
        teleportCooldowns[player.UserId] = currentTime
        return true
    end
    
    return false
end

-- Função para configurar o ProximityPrompt do teleporte
local function setupTeleportPrompt(part)
    local existingPrompt = part:FindFirstChild("ProximityPrompt")
    if existingPrompt then
        existingPrompt:Destroy()
    end
    
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TeleportPrompt"
    prompt.Parent = part
    prompt.ActionText = "Teleportar"
    prompt.ObjectText = "Pressione E para teleportar"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.MaxActivationDistance = 10
    prompt.HoldDuration = 0
    
    prompt.Triggered:Connect(function(player)
        if not canPlayerTeleport(player) then
            local gui = Instance.new("ScreenGui")
            gui.Parent = player:WaitForChild("PlayerGui")
            
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(0, 200, 0, 50)
            frame.Position = UDim2.new(0.5, -100, 0.1, 0)
            frame.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
            frame.BorderSizePixel = 0
            frame.Parent = gui
            
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.Text = "Aguarde " .. TELEPORT_COOLDOWN .. " segundos!"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextScaled = true
            label.Font = Enum.Font.SourceSansBold
            label.Parent = frame
            
            Debris:AddItem(gui, 2)
            return
        end
        
        local destinationPart = workspace:FindFirstChild("DestinationPart")
        if not destinationPart then
            warn("Erro: Parte de destino 'DestinationPart' não encontrada!")
            return
        end
        
        teleportPlayer(player, destinationPart)
    end)
    
    print("ProximityPrompt de teleporte configurado na parte: " .. part.Name)
end

-- ========================================
-- SISTEMA DE BOSS FIGHT
-- ========================================

-- Função para criar o boss (versão melhorada)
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
    
    -- Cria o corpo do boss (simplificado e estável)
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
    
    print("Boss criado com sucesso na posição: " .. tostring(rootPart.Position))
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
            
            if distance <= 20 then -- Raio de ataque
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
        label.Text = "🎉 BOSS DERROTADO! 🎉\nRecompensa: $" .. REWARD_MONEY
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextScaled = true
        label.Font = Enum.Font.SourceSansBold
        label.Parent = frame
        
        Debris:AddItem(gui, 5)
        print(player.Name .. " recebeu $" .. REWARD_MONEY .. " por derrotar o boss!")
    end
end

-- Função para fechar a arena (ao redor do boss)
local function closeArena(bossPosition)
    print("Criando barreira na posição: " .. tostring(bossPosition))
    
    local walls = {}
    local arenaSize = 20
    
    -- Paredes laterais (esquerda e direita)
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
        print("Parede lateral criada em: " .. tostring(wall.Position))
    end
    
    -- Paredes frontais (frente e trás)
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
        print("Parede frontal criada em: " .. tostring(wall.Position))
    end
    
    print("Arena fechada ao redor do boss! Total de paredes: " .. #walls)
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

-- Função para dar arma ao jogador (sem duplicar)
local function giveWeaponToPlayer(player)
    if not player.Character then return end
    
    -- Verifica se já tem a espada
    local existingSword = player.Backpack:FindFirstChild("BossSword")
    if existingSword then
        print(player.Name .. " já tem a espada!")
        return
    end
    
    -- Cria uma espada
    local tool = Instance.new("Tool")
    tool.Name = "BossSword"
    tool.RequiresHandle = true
    tool.Parent = player.Backpack
    
    -- Cria o handle da espada
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.2, 4, 0.2)
    handle.Material = Enum.Material.Neon
    handle.Color = Color3.fromRGB(0, 255, 255)
    handle.Parent = tool
    
    -- Cria a lâmina
    local blade = Instance.new("Part")
    blade.Name = "Blade"
    blade.Size = Vector3.new(0.1, 2, 0.1)
    blade.Position = handle.Position + Vector3.new(0, 3, 0)
    blade.Material = Enum.Material.Neon
    blade.Color = Color3.fromRGB(255, 255, 255)
    blade.Parent = tool
    
    -- Conecta a lâmina ao handle
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = handle
    weld.Part1 = blade
    weld.Parent = handle
    
    -- Conecta o evento de ataque diretamente
    tool.Activated:Connect(function()
        local character = tool.Parent.Parent
        local humanoid = character:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        -- Encontra o boss
        local boss = workspace:FindFirstChild("EpicBoss")
        if not boss then 
            print("Boss não encontrado!")
            return 
        end
        
        local bossHumanoid = boss:FindFirstChild("Humanoid")
        if not bossHumanoid then 
            print("Boss Humanoid não encontrado!")
            return 
        end
        
        -- Calcula distância
        local distance = (character.HumanoidRootPart.Position - boss.HumanoidRootPart.Position).Magnitude
        
        if distance <= 10 then -- Raio de ataque
            -- Causa dano ao boss
            bossHumanoid.Health = bossHumanoid.Health - 25
            print("Boss recebeu 25 de dano! Vida restante: " .. bossHumanoid.Health)
            
            -- Efeito visual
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

-- Função principal da boss fight
local function startBossFight()
    if bossActive then return end
    
    bossActive = true
    print("BOSS FIGHT INICIADA!")
    
    -- Cria o boss
    local boss = createBoss()
    if not boss then return end
    
    -- Fecha a arena ao redor do boss
    local bossPosition = boss:FindFirstChild("HumanoidRootPart").Position
    closeArena(bossPosition)
    
    local humanoid = boss:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Loop principal da boss fight
    local connection
    connection = game:GetService("RunService").Heartbeat:Connect(function()
        if not boss or not boss.Parent then
            connection:Disconnect()
            return
        end
        
        -- Verifica se o boss morreu
        if humanoid.Health <= 0 then
            connection:Disconnect()
            bossActive = false
            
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
            
            print("BOSS DERROTADO! Boss fight finalizada!")
            return
        end
        
        -- Move o boss
        moveBossToPlayers(boss)
        
        -- Ataca jogadores
        attackPlayers(boss)
    end)
end

-- Função para configurar a entrada da arena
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
-- INICIALIZAÇÃO DOS SISTEMAS
-- ========================================

-- Função principal de inicialização
local function initializeSystems()
    print("Inicializando sistema completo...")
    
    -- Inicializa sistema de teleporte
    local teleporterPart = workspace:WaitForChild("TeleporterPart", 10)
    if teleporterPart then
        setupTeleportPrompt(teleporterPart)
        print("Sistema de teleporte configurado!")
    else
        warn("AVISO: 'TeleporterPart' não encontrada! Sistema de teleporte desabilitado.")
    end
    
    -- Inicializa sistema de boss fight
    local arena = workspace:FindFirstChild("BossArena")
    if arena then
        local bossSpawn = arena:FindFirstChild("BossSpawn")
        local entrance = arena:FindFirstChild("ArenaEntrance")
        
        if bossSpawn and entrance then
            setupArenaEntrance()
            print("Sistema de boss fight configurado!")
        else
            warn("AVISO: 'BossSpawn' ou 'ArenaEntrance' não encontrados! Sistema de boss fight desabilitado.")
        end
    else
        warn("AVISO: 'BossArena' não encontrada! Sistema de boss fight desabilitado.")
    end
    
    print("Sistema completo inicializado com sucesso!")
end

-- Inicializa os sistemas
initializeSystems()

-- Monitora se as partes são adicionadas posteriormente
workspace.ChildAdded:Connect(function(child)
    if child.Name == "TeleporterPart" and child:IsA("BasePart") then
        print("Parte do teleporte detectada! Configurando...")
        setupTeleportPrompt(child)
    elseif child.Name == "BossArena" and child:IsA("Model") then
        print("Arena detectada! Configurando...")
        initializeSystems()
    end
end)

-- Limpa cooldowns quando jogadores saem
Players.PlayerRemoving:Connect(function(player)
    teleportCooldowns[player.UserId] = nil
    for i, p in pairs(playersInArena) do
        if p == player then
            table.remove(playersInArena, i)
            break
        end
    end
end)

print("Sistema completo carregado com sucesso!")

