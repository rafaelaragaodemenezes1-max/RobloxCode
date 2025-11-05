--[[
    SCRIPT DE TELEPORTE COM PROXIMITYPROMPT
    =====================================
    
    Este script cria um sistema de teleporte que permite ao jogador se teletransportar
    de um bloco para outro usando ProximityPrompt (interação com tecla E).
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Crie duas partes no jogo:
       - Uma parte chamada "TeleporterPart" (bloco de origem)
       - Uma parte chamada "DestinationPart" (bloco de destino)
    3. O script funcionará automaticamente em modo solo e multiplayer
    
    CARACTERÍSTICAS:
    - Usa ProximityPrompt para interação (tecla E)
    - Funciona em modo solo e multiplayer
    - Inclui efeitos visuais e sonoros
    - Sistema de segurança contra spam
]]

-- Serviços necessários
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

-- Variáveis de configuração
local COOLDOWN_TIME = 2 -- Tempo de cooldown em segundos para evitar spam
local TELEPORT_SOUND_ID = "rbxasset://sounds/electronicpingshort.wav" -- Som do teleporte
local EFFECT_COLOR = Color3.fromRGB(0, 255, 255) -- Cor do efeito visual

-- Tabela para controlar cooldown dos jogadores
local playerCooldowns = {}

-- Função para criar efeito visual no teleporte
local function createTeleportEffect(part, isDestination)
    -- Cria um efeito de partículas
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
    local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, true)
    local tween = TweenService:Create(part, tweenInfo, {
        Color = EFFECT_COLOR,
        Material = Enum.Material.Neon
    })
    
    if isDestination then
        tween:Play()
    end
    
    -- Remove o efeito após 2 segundos
    game:GetService("Debris"):AddItem(attachment, 2)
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
    
    -- Remove o som após tocar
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
    local lastTeleport = playerCooldowns[player.UserId]
    
    if not lastTeleport or (currentTime - lastTeleport) >= COOLDOWN_TIME then
        playerCooldowns[player.UserId] = currentTime
        return true
    end
    
    return false
end

-- Função para configurar o ProximityPrompt
local function setupProximityPrompt(part)
    -- Remove ProximityPrompt existente se houver
    local existingPrompt = part:FindFirstChild("ProximityPrompt")
    if existingPrompt then
        existingPrompt:Destroy()
    end
    
    -- Cria novo ProximityPrompt
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TeleportPrompt"
    prompt.Parent = part
    prompt.ActionText = "Teleportar"
    prompt.ObjectText = "Pressione E para teleportar"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.MaxActivationDistance = 10
    prompt.HoldDuration = 0
    
    -- Conecta o evento de ativação
    prompt.Triggered:Connect(function(player)
        -- Verifica se o jogador pode usar o teleporte
        if not canPlayerTeleport(player) then
            -- Mostra mensagem de cooldown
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
            label.Text = "Aguarde " .. COOLDOWN_TIME .. " segundos!"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextScaled = true
            label.Font = Enum.Font.SourceSansBold
            label.Parent = frame
            
            -- Remove a mensagem após 2 segundos
            game:GetService("Debris"):AddItem(gui, 2)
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
    
    print("ProximityPrompt configurado na parte: " .. part.Name)
end

-- Função principal que inicializa o sistema
local function initializeTeleportSystem()
    print("Inicializando sistema de teleporte...")
    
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
    
    -- Configura o ProximityPrompt
    setupProximityPrompt(teleporterPart)
    
    print("Sistema de teleporte inicializado com sucesso!")
    print("- Bloco de origem: " .. teleporterPart.Name)
    print("- Bloco de destino: " .. destinationPart.Name)
    print("- Tecla de interação: E")
    print("- Cooldown: " .. COOLDOWN_TIME .. " segundos")
end

-- Inicializa o sistema quando o script carrega
initializeTeleportSystem()

-- Monitora se as partes são adicionadas posteriormente
workspace.ChildAdded:Connect(function(child)
    if child.Name == "TeleporterPart" and child:IsA("BasePart") then
        print("Parte do teleporte detectada! Configurando...")
        setupProximityPrompt(child)
    end
end)

-- Limpa cooldowns quando jogadores saem
Players.PlayerRemoving:Connect(function(player)
    playerCooldowns[player.UserId] = nil
end)

print("Script de teleporte carregado com sucesso!")








