--[[
    SCRIPT DE TELEPORTE COM GUI BUTTON
    ==================================
    
    Este script cria um sistema de teleporte usando um botão na interface do usuário.
    O jogador pode clicar no botão para se teleportar para um local específico.
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em StarterGui
    2. Crie uma parte no workspace chamada "DestinationPart" (destino do teleporte)
    3. O botão aparecerá automaticamente na tela de todos os jogadores
    
    CARACTERÍSTICAS:
    - Interface gráfica com botão
    - Funciona em modo solo e multiplayer
    - Inclui efeitos visuais e sonoros
    - Sistema de cooldown para evitar spam
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

-- Variáveis de configuração
local COOLDOWN_TIME = 3 -- Tempo de cooldown em segundos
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

-- Função para criar a interface GUI
local function createTeleportGUI(player)
    local playerGui = player:WaitForChild("PlayerGui")
    
    -- Cria o ScreenGui principal
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "TeleportGUI"
    screenGui.Parent = playerGui
    
    -- Cria o Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 200, 0, 60)
    mainFrame.Position = UDim2.new(0, 20, 0, 20) -- Canto superior esquerdo
    mainFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    -- Adiciona cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    -- Cria o botão de teleporte
    local teleportButton = Instance.new("TextButton")
    teleportButton.Name = "TeleportButton"
    teleportButton.Size = UDim2.new(1, -10, 1, -10)
    teleportButton.Position = UDim2.new(0, 5, 0, 5)
    teleportButton.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    teleportButton.BorderSizePixel = 0
    teleportButton.Text = "🚀 TELEPORTAR"
    teleportButton.TextColor3 = Color3.new(1, 1, 1)
    teleportButton.TextScaled = true
    teleportButton.Font = Enum.Font.SourceSansBold
    teleportButton.Parent = mainFrame
    
    -- Adiciona cantos arredondados ao botão
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 8)
    buttonCorner.Parent = teleportButton
    
    -- Efeito hover no botão
    teleportButton.MouseEnter:Connect(function()
        local tween = TweenService:Create(teleportButton, 
            TweenInfo.new(0.2, Enum.EasingStyle.Quad), 
            {BackgroundColor3 = Color3.fromRGB(0, 180, 255)}
        )
        tween:Play()
    end)
    
    teleportButton.MouseLeave:Connect(function()
        local tween = TweenService:Create(teleportButton, 
            TweenInfo.new(0.2, Enum.EasingStyle.Quad), 
            {BackgroundColor3 = Color3.fromRGB(0, 150, 255)}
        )
        tween:Play()
    end)
    
    -- Conecta o evento de clique
    teleportButton.MouseButton1Click:Connect(function()
        -- Verifica cooldown
        if not canPlayerTeleport(player) then
            -- Mostra mensagem de cooldown
            local cooldownFrame = Instance.new("Frame")
            cooldownFrame.Size = UDim2.new(0, 180, 0, 40)
            cooldownFrame.Position = UDim2.new(0, 10, 0, -50)
            cooldownFrame.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
            cooldownFrame.BorderSizePixel = 0
            cooldownFrame.Parent = mainFrame
            
            local cooldownCorner = Instance.new("UICorner")
            cooldownCorner.CornerRadius = UDim.new(0, 8)
            cooldownCorner.Parent = cooldownFrame
            
            local cooldownLabel = Instance.new("TextLabel")
            cooldownLabel.Size = UDim2.new(1, 0, 1, 0)
            cooldownLabel.BackgroundTransparency = 1
            cooldownLabel.Text = "⏰ Aguarde " .. COOLDOWN_TIME .. "s!"
            cooldownLabel.TextColor3 = Color3.new(1, 1, 1)
            cooldownLabel.TextScaled = true
            cooldownLabel.Font = Enum.Font.SourceSansBold
            cooldownLabel.Parent = cooldownFrame
            
            -- Remove a mensagem após 2 segundos
            game:GetService("Debris"):AddItem(cooldownFrame, 2)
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
        
        -- Efeito visual no botão
        local originalColor = teleportButton.BackgroundColor3
        local tween = TweenService:Create(teleportButton, 
            TweenInfo.new(0.1, Enum.EasingStyle.Quad), 
            {BackgroundColor3 = Color3.fromRGB(255, 255, 0)}
        )
        tween:Play()
        
        tween.Completed:Connect(function()
            local returnTween = TweenService:Create(teleportButton, 
                TweenInfo.new(0.1, Enum.EasingStyle.Quad), 
                {BackgroundColor3 = originalColor}
            )
            returnTween:Play()
        end)
    end)
    
    print("GUI de teleporte criada para o jogador: " .. player.Name)
end

-- Função principal
local function initializeTeleportSystem()
    print("Inicializando sistema de teleporte com GUI...")
    
    -- Verifica se a parte de destino existe
    local destinationPart = workspace:FindFirstChild("DestinationPart")
    if not destinationPart then
        warn("AVISO: Parte 'DestinationPart' não encontrada! Crie uma parte com esse nome no workspace.")
    end
    
    -- Cria GUI para jogadores existentes
    for _, player in pairs(Players:GetPlayers()) do
        createTeleportGUI(player)
    end
    
    -- Cria GUI para novos jogadores
    Players.PlayerAdded:Connect(function(player)
        createTeleportGUI(player)
    end)
    
    print("Sistema de teleporte com GUI inicializado com sucesso!")
end

-- Inicializa o sistema
initializeTeleportSystem()

-- Limpa cooldowns quando jogadores saem
Players.PlayerRemoving:Connect(function(player)
    playerCooldowns[player.UserId] = nil
end)

print("Script de teleporte com GUI carregado com sucesso!")

