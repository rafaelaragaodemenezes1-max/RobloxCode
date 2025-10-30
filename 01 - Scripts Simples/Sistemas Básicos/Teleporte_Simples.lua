--[[
    SCRIPT DE TELEPORTE SIMPLES
    ===========================
    
    Versão simplificada sem efeitos visuais desnecessários.
    Apenas teleporte básico e funcional.
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Crie duas partes no workspace:
       - "TeleporterPart" (onde o jogador vai)
       - "DestinationPart" (para onde vai teleportar)
    3. Aproxime-se da TeleporterPart e pressione E
]]--

-- Serviços necessários
local Players = game:GetService("Players")

-- Variáveis de configuração
local COOLDOWN_TIME = 1 -- Tempo de cooldown em segundos

-- Tabela para controlar cooldown dos jogadores
local playerCooldowns = {}

-- Função principal de teleporte (SEM efeitos visuais)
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
    
    -- Teleporta o jogador (SEM efeitos)
    humanoidRootPart.CFrame = destinationPart.CFrame + Vector3.new(0, 5, 0)
    
    print("Jogador " .. player.Name .. " foi teleportado!")
end

-- Função para verificar cooldown (SEM mensagens na tela)
local function canPlayerTeleport(player)
    local currentTime = tick()
    local lastTeleport = playerCooldowns[player.UserId]
    
    if not lastTeleport or (currentTime - lastTeleport) >= COOLDOWN_TIME then
        playerCooldowns[player.UserId] = currentTime
        return true
    end
    
    return false
end

-- Função para configurar o ProximityPrompt (SEM efeitos)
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
        -- Verifica cooldown (SEM mostrar mensagem na tela)
        if not canPlayerTeleport(player) then
            print("Jogador " .. player.Name .. " está em cooldown")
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
    print("Inicializando sistema de teleporte simples...")
    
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
    
    print("Sistema de teleporte inicializado!")
    print("- Bloco de origem: " .. teleporterPart.Name)
    print("- Bloco de destino: " .. destinationPart.Name)
    print("- Tecla: E")
end

-- Inicializa o sistema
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

print("Script de teleporte simples carregado!")

