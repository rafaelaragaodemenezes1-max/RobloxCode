--[[
    SCRIPT DE TELEPORTE COM CLICKDETECTOR
    =====================================
    
    Este script permite que o jogador clique diretamente em uma parte para se teleportar.
    Usa ClickDetector para detectar cliques do mouse na parte.
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Crie duas partes no workspace:
       - Uma parte chamada "TeleporterPart" (clique para teleportar)
       - Uma parte chamada "DestinationPart" (destino do teleporte)
    3. O script funcionará automaticamente
    
    CARACTERÍSTICAS:
    - Clique direto na parte para teleportar
    - Funciona em modo solo e multiplayer
    - Inclui efeitos visuais e sonoros
    - Sistema de cooldown
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

-- Variáveis de configuração
local COOLDOWN_TIME = 2 -- Tempo de cooldown em segundos
local TELEPORT_SOUND_ID = "rbxasset://sounds/electronicpingshort.wav"
local EFFECT_COLOR = Color3.fromRGB(0, 255, 255)

-- Tabela para controlar cooldown dos jogadores
local playerCooldowns = {}

-- Função para criar efeito visual
local function createTeleportEffect(part)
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
    particles.Color = ColorSequence.new(EFFECT_COLOR)
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 1),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    -- Efeito de brilho na parte
    local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, true)
    local tween = TweenService:Create(part, tweenInfo, {
        Color = EFFECT_COLOR,
        Material = Enum.Material.Neon
    })
    tween:Play()
    
    -- Remove o efeito após 2 segundos
    game:GetService("Debris"):AddItem(attachment, 2)
end

-- Função para tocar som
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
    
    -- Efeito visual e som
    createTeleportEffect(destinationPart)
    playTeleportSound()
    
    -- Teleporta o jogador
    humanoidRootPart.CFrame = destinationPart.CFrame + Vector3.new(0, 5, 0)
    
    print("Jogador " .. player.Name .. " foi teleportado com sucesso!")
end

-- Função para verificar cooldown
local function canPlayerTeleport(player)
    local currentTime = tick()
    local lastTeleport = playerCooldowns[player.UserId]
    
    if not lastTeleport or (currentTime - lastTeleport) >= COOLDOWN_TIME then
        playerCooldowns[player.UserId] = currentTime
        return true
    end
    
    return false
end

-- Função para mostrar mensagem de cooldown
local function showCooldownMessage(player)
    local playerGui = player:WaitForChild("PlayerGui")
    
    local gui = Instance.new("ScreenGui")
    gui.Parent = playerGui
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 250, 0, 60)
    frame.Position = UDim2.new(0.5, -125, 0.1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "⏰ Aguarde " .. COOLDOWN_TIME .. " segundos para teleportar novamente!"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Font = Enum.Font.SourceSansBold
    label.Parent = frame
    
    -- Remove a mensagem após 3 segundos
    game:GetService("Debris"):AddItem(gui, 3)
end

-- Função para configurar o ClickDetector
local function setupClickDetector(part)
    -- Remove ClickDetector existente se houver
    local existingDetector = part:FindFirstChild("ClickDetector")
    if existingDetector then
        existingDetector:Destroy()
    end
    
    -- Cria novo ClickDetector
    local clickDetector = Instance.new("ClickDetector")
    clickDetector.Name = "TeleportClickDetector"
    clickDetector.MaxActivationDistance = 50
    clickDetector.Parent = part
    
    -- Conecta o evento de clique
    clickDetector.MouseClick:Connect(function(player)
        -- Verifica se o jogador pode usar o teleporte
        if not canPlayerTeleport(player) then
            showCooldownMessage(player)
            return
        end
        
        -- Encontra a parte de destino
        local destinationPart = workspace:FindFirstChild("DestinationPart")
        if not destinationPart then
            warn("Erro: Parte de destino 'DestinationPart' não encontrada!")
            return
        end
        
        -- Executa o teleporte
        teleportPlayer(player, destinationPart)
    end)
    
    -- Efeito visual quando o mouse passa sobre a parte
    clickDetector.MouseHoverEnter:Connect(function(player)
        local tween = TweenService:Create(part, 
            TweenInfo.new(0.2, Enum.EasingStyle.Quad), 
            {Color = Color3.fromRGB(255, 255, 0)}
        )
        tween:Play()
    end)
    
    clickDetector.MouseHoverLeave:Connect(function(player)
        local tween = TweenService:Create(part, 
            TweenInfo.new(0.2, Enum.EasingStyle.Quad), 
            {Color = Color3.fromRGB(255, 255, 255)}
        )
        tween:Play()
    end)
    
    print("ClickDetector configurado na parte: " .. part.Name)
end

-- Função principal que inicializa o sistema
local function initializeTeleportSystem()
    print("Inicializando sistema de teleporte com ClickDetector...")
    
    -- Procura pela parte do teleporte
    local teleporterPart = workspace:WaitForChild("TeleporterPart", 10)
    if not teleporterPart then
        warn("AVISO: Parte 'TeleporterPart' não encontrada! Crie uma parte com esse nome no workspace.")
        return
    end
    
    -- Procura pela parte de destino
    local destinationPart = workspace:WaitForChild("DestinationPart", 10)
    if not destinationPart then
        warn("AVISO: Parte 'DestinationPart' não encontrada! Crie uma parte com esse nome no workspace.")
        return
    end
    
    -- Configura o ClickDetector
    setupClickDetector(teleporterPart)
    
    print("Sistema de teleporte inicializado com sucesso!")
    print("- Bloco de origem: " .. teleporterPart.Name)
    print("- Bloco de destino: " .. destinationPart.Name)
    print("- Interação: Clique com o mouse")
    print("- Cooldown: " .. COOLDOWN_TIME .. " segundos")
end

-- Inicializa o sistema quando o script carrega
initializeTeleportSystem()

-- Monitora se as partes são adicionadas posteriormente
workspace.ChildAdded:Connect(function(child)
    if child.Name == "TeleporterPart" and child:IsA("BasePart") then
        print("Parte do teleporte detectada! Configurando...")
        setupClickDetector(child)
    end
end)

-- Limpa cooldowns quando jogadores saem
Players.PlayerRemoving:Connect(function(player)
    playerCooldowns[player.UserId] = nil
end)

print("Script de teleporte com ClickDetector carregado com sucesso!")

