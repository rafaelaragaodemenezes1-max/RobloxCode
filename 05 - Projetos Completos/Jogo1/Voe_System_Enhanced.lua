--[[
    SISTEMA DE VOO APRIMORADO - VOE
    ===============================
    
    Este script implementa um sistema de voo completo e aprimorado
    com integração perfeita ao painel admin existente.
    
    CARACTERÍSTICAS:
    - Controles suaves e responsivos
    - Interface visual moderna
    - Efeitos visuais durante o voo
    - Sistema de permissões robusto
    - Integração automática com painel admin
    - Sistema de debug integrado
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Configure o ADMIN_GROUP_ID
    3. O sistema funcionará automaticamente
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

-- ========================================
-- CONFIGURAÇÕES AVANÇADAS
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar voo

-- Configurações de voo
local FLY_SPEED = 50 -- Velocidade base
local FLY_ACCELERATION = 100 -- Aceleração
local FLY_DECELERATION = 0.85 -- Desaceleração
local FLY_UP_SPEED = 30 -- Velocidade para cima
local FLY_DOWN_SPEED = 20 -- Velocidade para baixo
local FLY_BOOST_SPEED = 100 -- Velocidade com boost

-- Configurações visuais
local FLY_EFFECTS_ENABLED = true -- Efeitos visuais
local FLY_SOUND_ENABLED = true -- Sons
local FLY_GUI_ENABLED = true -- Interface

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local flyEnabled = {}
local flyVelocity = {}
local flyConnections = {}
local flyGUIs = {}
local flyEffects = {}
local lastInputTime = {}

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================

-- Função para verificar se jogador é admin
local function isPlayerAdmin(player)
    if not player then return false end
    
    local success, result = pcall(function()
        return player:GetRankInGroup(ADMIN_GROUP_ID)
    end)
    
    if not success then return false end
    
    for _, rank in pairs(ADMIN_RANKS) do
        if result >= rank then
            return true
        end
    end
    
    return false
end

-- Função para debug
local function debugPrint(message)
    print("🔧 [Voe System] " .. message)
end

-- ========================================
-- SISTEMA DE VOO APRIMORADO
-- ========================================

-- Função para ativar voo
local function enableFly(player)
    if not isPlayerAdmin(player) then
        debugPrint(player.Name .. " tentou ativar voo mas não é admin!")
        return false
    end
    
    if not player.Character or not player.Character:FindFirstChild("Humanoid") then
        debugPrint("Character ou Humanoid não encontrado para " .. player.Name)
        return false
    end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    
    if not rootPart then 
        debugPrint("HumanoidRootPart não encontrado para " .. player.Name)
        return false 
    end
    
    -- Ativa voo
    flyEnabled[player.UserId] = true
    flyVelocity[player.UserId] = Vector3.new(0, 0, 0)
    lastInputTime[player.UserId] = 0
    humanoid.PlatformStand = true
    
    -- Cria BodyVelocity para voo
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Name = "FlyBodyVelocity"
    bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.Parent = rootPart
    
    -- Cria BodyAngularVelocity para rotação
    local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
    bodyAngularVelocity.Name = "FlyBodyAngularVelocity"
    bodyAngularVelocity.MaxTorque = Vector3.new(4000, 4000, 4000)
    bodyAngularVelocity.AngularVelocity = Vector3.new(0, 0, 0)
    bodyAngularVelocity.Parent = rootPart
    
    -- Cria efeitos visuais
    if FLY_EFFECTS_ENABLED then
        createFlyEffects(player)
    end
    
    -- Cria interface
    if FLY_GUI_ENABLED then
        createFlyGUI(player)
    end
    
    -- Toca som
    if FLY_SOUND_ENABLED then
        playFlySound(player, "activate")
    end
    
    debugPrint(player.Name .. " ativou o voo!")
    return true
end

-- Função para desativar voo
local function disableFly(player)
    if not flyEnabled[player.UserId] then return end
    
    flyEnabled[player.UserId] = false
    flyVelocity[player.UserId] = nil
    lastInputTime[player.UserId] = nil
    
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        local humanoid = player.Character:FindFirstChild("Humanoid")
        humanoid.PlatformStand = false
        
        -- Remove BodyVelocity e BodyAngularVelocity
        local bodyVelocity = player.Character:FindFirstChild("FlyBodyVelocity")
        if bodyVelocity then bodyVelocity:Destroy() end
        
        local bodyAngularVelocity = player.Character:FindFirstChild("FlyBodyAngularVelocity")
        if bodyAngularVelocity then bodyAngularVelocity:Destroy() end
    end
    
    -- Remove efeitos
    removeFlyEffects(player)
    
    -- Remove interface
    removeFlyGUI(player)
    
    -- Toca som
    if FLY_SOUND_ENABLED then
        playFlySound(player, "deactivate")
    end
    
    debugPrint(player.Name .. " desativou o voo!")
end

-- Função para alternar voo
local function toggleFly(player)
    if flyEnabled[player.UserId] then
        disableFly(player)
    else
        enableFly(player)
    end
end

-- ========================================
-- SISTEMA DE CONTROLES AVANÇADOS
-- ========================================

-- Função para calcular direção de voo aprimorada
local function calculateFlyDirection(player)
    if not player.Character or not player.Character:FindFirstChild("Humanoid") then
        return Vector3.new(0, 0, 0)
    end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local camera = workspace.CurrentCamera
    
    -- Direção baseada no movimento do humanoid
    local moveDirection = humanoid.MoveDirection
    
    -- Aplica rotação da câmera
    local cameraCFrame = camera.CFrame
    local lookDirection = cameraCFrame.LookVector
    local rightDirection = cameraCFrame.RightVector
    local upDirection = cameraCFrame.UpVector
    
    -- Calcula direção final
    local finalDirection = Vector3.new(0, 0, 0)
    
    -- Movimento para frente/trás
    if moveDirection.Z ~= 0 then
        finalDirection = finalDirection + lookDirection * moveDirection.Z
    end
    
    -- Movimento para esquerda/direita
    if moveDirection.X ~= 0 then
        finalDirection = finalDirection + rightDirection * moveDirection.X
    end
    
    -- Movimento para cima/baixo
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        finalDirection = finalDirection + upDirection
    elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        finalDirection = finalDirection - upDirection
    end
    
    -- Boost com Shift + W
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and moveDirection.Z > 0 then
        finalDirection = finalDirection * 1.5 -- Multiplicador de boost
    end
    
    return finalDirection
end

-- Função para atualizar voo com melhorias
local function updateFly(player)
    if not flyEnabled[player.UserId] or not player.Character then
        return
    end
    
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local bodyVelocity = rootPart:FindFirstChild("FlyBodyVelocity")
    if not bodyVelocity then return end
    
    -- Calcula direção de voo
    local flyDirection = calculateFlyDirection(player)
    
    -- Aplica aceleração/desaceleração suave
    if flyDirection.Magnitude > 0 then
        -- Acelera na direção do movimento
        local acceleration = FLY_ACCELERATION * 0.016
        flyVelocity[player.UserId] = flyVelocity[player.UserId] + flyDirection * acceleration
        
        -- Atualiza tempo do último input
        lastInputTime[player.UserId] = tick()
    else
        -- Desacelera gradualmente apenas se não houve input recente
        local timeSinceInput = tick() - (lastInputTime[player.UserId] or 0)
        if timeSinceInput > 0.1 then -- Delay antes de desacelerar
            flyVelocity[player.UserId] = flyVelocity[player.UserId] * FLY_DECELERATION
        end
    end
    
    -- Limita velocidade máxima
    local maxSpeed = FLY_SPEED
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and UserInputService:IsKeyDown(Enum.KeyCode.W) then
        maxSpeed = FLY_BOOST_SPEED
    end
    
    if flyVelocity[player.UserId].Magnitude > maxSpeed then
        flyVelocity[player.UserId] = flyVelocity[player.UserId].Unit * maxSpeed
    end
    
    -- Aplica velocidade
    bodyVelocity.Velocity = flyVelocity[player.UserId]
    
    -- Atualiza efeitos visuais
    if FLY_EFFECTS_ENABLED then
        updateFlyEffects(player, flyVelocity[player.UserId])
    end
end

-- ========================================
-- SISTEMA DE EFEITOS VISUAIS
-- ========================================

-- Função para criar efeitos de voo
local function createFlyEffects(player)
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
        return
    end
    
    local rootPart = player.Character.HumanoidRootPart
    
    -- Remove efeitos existentes
    removeFlyEffects(player)
    
    -- Cria attachment para partículas
    local attachment = Instance.new("Attachment")
    attachment.Name = "FlyAttachment"
    attachment.Parent = rootPart
    
    -- Cria partículas de voo
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/fire_main.dds"
    particles.Lifetime = NumberRange.new(0.5, 1.5)
    particles.Rate = 30
    particles.SpreadAngle = Vector2.new(45, 45)
    particles.Speed = NumberRange.new(2, 8)
    particles.Color = ColorSequence.new(Color3.fromRGB(0, 150, 255))
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.2),
        NumberSequenceKeypoint.new(0.5, 0.5),
        NumberSequenceKeypoint.new(1, 0)
    }
    particles.Enabled = true
    
    -- Armazena referência
    flyEffects[player.UserId] = {
        attachment = attachment,
        particles = particles
    }
end

-- Função para atualizar efeitos
local function updateFlyEffects(player, velocity)
    if not flyEffects[player.UserId] then return end
    
    local particles = flyEffects[player.UserId].particles
    if not particles then return end
    
    -- Ajusta intensidade baseada na velocidade
    local speed = velocity.Magnitude
    particles.Rate = math.min(50, speed * 2)
    particles.Speed = NumberRange.new(speed * 0.1, speed * 0.3)
end

-- Função para remover efeitos
local function removeFlyEffects(player)
    if flyEffects[player.UserId] then
        if flyEffects[player.UserId].attachment then
            flyEffects[player.UserId].attachment:Destroy()
        end
        flyEffects[player.UserId] = nil
    end
end

-- ========================================
-- SISTEMA DE INTERFACE MODERNA
-- ========================================

-- Função para criar GUI de voo moderna
local function createFlyGUI(player)
    if not isPlayerAdmin(player) then return end
    
    -- Remove GUI existente
    removeFlyGUI(player)
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "FlyGUI"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    -- Frame principal
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 250, 0, 120)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    -- Corner radius
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -10, 0, 30)
    title.Position = UDim2.new(0, 5, 0, 5)
    title.BackgroundTransparency = 1
    title.Text = "✈️ VOO ATIVO"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    -- Instruções
    local instructions = Instance.new("TextLabel")
    instructions.Size = UDim2.new(1, -10, 0, 60)
    instructions.Position = UDim2.new(0, 5, 0, 35)
    instructions.BackgroundTransparency = 1
    instructions.Text = "WASD: Mover\nSpace: Subir | Shift: Descer\nShift+W: Boost | E: Desativar"
    instructions.TextColor3 = Color3.fromRGB(200, 200, 200)
    instructions.TextScaled = true
    instructions.Font = Enum.Font.SourceSans
    instructions.Parent = frame
    
    -- Barra de velocidade
    local speedBar = Instance.new("Frame")
    speedBar.Size = UDim2.new(1, -10, 0, 15)
    speedBar.Position = UDim2.new(0, 5, 0, 100)
    speedBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    speedBar.BorderSizePixel = 0
    speedBar.Parent = frame
    
    local speedBarCorner = Instance.new("UICorner")
    speedBarCorner.CornerRadius = UDim.new(0, 5)
    speedBarCorner.Parent = speedBar
    
    local speedFill = Instance.new("Frame")
    speedFill.Size = UDim2.new(0, 0, 1, 0)
    speedFill.Position = UDim2.new(0, 0, 0, 0)
    speedFill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    speedFill.BorderSizePixel = 0
    speedFill.Parent = speedBar
    
    local speedFillCorner = Instance.new("UICorner")
    speedFillCorner.CornerRadius = UDim.new(0, 5)
    speedFillCorner.Parent = speedFill
    
    -- Armazena referência
    flyGUIs[player.UserId] = {
        gui = gui,
        speedFill = speedFill
    }
end

-- Função para atualizar GUI
local function updateFlyGUI(player, velocity)
    if not flyGUIs[player.UserId] then return end
    
    local speedFill = flyGUIs[player.UserId].speedFill
    if not speedFill then return end
    
    -- Calcula porcentagem da velocidade
    local speed = velocity.Magnitude
    local maxSpeed = FLY_BOOST_SPEED
    local percentage = math.min(speed / maxSpeed, 1)
    
    -- Atualiza barra de velocidade
    speedFill.Size = UDim2.new(percentage, 0, 1, 0)
    
    -- Muda cor baseada na velocidade
    if percentage > 0.8 then
        speedFill.BackgroundColor3 = Color3.fromRGB(255, 100, 100) -- Vermelho para alta velocidade
    elseif percentage > 0.5 then
        speedFill.BackgroundColor3 = Color3.fromRGB(255, 200, 0) -- Amarelo para velocidade média
    else
        speedFill.BackgroundColor3 = Color3.fromRGB(0, 255, 100) -- Verde para baixa velocidade
    end
end

-- Função para remover GUI
local function removeFlyGUI(player)
    if flyGUIs[player.UserId] then
        if flyGUIs[player.UserId].gui then
            flyGUIs[player.UserId].gui:Destroy()
        end
        flyGUIs[player.UserId] = nil
    end
end

-- ========================================
-- SISTEMA DE SONS
-- ========================================

-- Função para tocar sons de voo
local function playFlySound(player, soundType)
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
        return
    end
    
    local rootPart = player.Character.HumanoidRootPart
    
    local sound = Instance.new("Sound")
    sound.Parent = rootPart
    sound.Volume = 0.3
    
    if soundType == "activate" then
        sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
    elseif soundType == "deactivate" then
        sound.SoundId = "rbxasset://sounds/button.wav"
    end
    
    sound:Play()
    
    -- Remove o som após tocar
    Debris:AddItem(sound, 2)
end

-- ========================================
-- SISTEMA DE CONTROLES POR TECLADO
-- ========================================

-- Função para configurar controles de teclado
local function setupKeyboardControls(player)
    if not isPlayerAdmin(player) then return end
    
    local connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.E then
            toggleFly(player)
        end
    end)
    
    flyConnections[player.UserId] = connection
end

-- ========================================
-- SISTEMA DE INTEGRAÇÃO COM PAINEL ADMIN
-- ========================================

-- Função para conectar com botão do painel admin
local function connectToAdminPanel()
    -- Procura pelo painel admin em diferentes locais
    local adminPanel = workspace:FindFirstChild("AdminPanel") or 
                      workspace:FindFirstChild("AdminGui") or
                      workspace:FindFirstChild("AdminGUI")
    
    if not adminPanel then
        -- Procura em PlayerGui dos jogadores
        for _, player in pairs(Players:GetPlayers()) do
            local playerGui = player:FindFirstChild("PlayerGui")
            if playerGui then
                adminPanel = playerGui:FindFirstChild("AdminPanel") or
                            playerGui:FindFirstChild("AdminGui") or
                            playerGui:FindFirstChild("AdminGUI")
                if adminPanel then break end
            end
        end
    end
    
    if adminPanel then
        debugPrint("Painel admin encontrado: " .. adminPanel.Name)
        
        -- Procura pelo botão Fly/Voe
        local flyButton = adminPanel:FindFirstChild("Voe") or 
                         adminPanel:FindFirstChild("Fly") or
                         adminPanel:FindFirstChild("FlyButton")
        
        if flyButton and flyButton:IsA("GuiButton") then
            flyButton.MouseButton1Click:Connect(function()
                for _, player in pairs(Players:GetPlayers()) do
                    if isPlayerAdmin(player) then
                        toggleFly(player)
                        break
                    end
                end
            end)
            debugPrint("Botão Fly conectado ao painel admin!")
        else
            warn("Botão Fly não encontrado no painel admin!")
        end
    else
        warn("Painel admin não encontrado!")
    end
end

-- ========================================
-- SISTEMA DE ATUALIZAÇÃO CONTÍNUA
-- ========================================

-- Função para atualizar voo de todos os jogadores
local function updateAllFlyingPlayers()
    for _, player in pairs(Players:GetPlayers()) do
        if flyEnabled[player.UserId] then
            updateFly(player)
            
            -- Atualiza GUI se existir
            if flyGUIs[player.UserId] and flyVelocity[player.UserId] then
                updateFlyGUI(player, flyVelocity[player.UserId])
            end
        end
    end
end

-- ========================================
-- EVENTOS
-- ========================================

-- Quando jogador entra
Players.PlayerAdded:Connect(function(player)
    -- Configura controles quando character spawna
    player.CharacterAdded:Connect(function(character)
        if isPlayerAdmin(player) then
            setupKeyboardControls(player)
        end
    end)
    
    -- Limpa quando character é removido
    player.CharacterRemoving:Connect(function()
        disableFly(player)
        
        if flyConnections[player.UserId] then
            flyConnections[player.UserId]:Disconnect()
            flyConnections[player.UserId] = nil
        end
    end)
end)

-- Quando jogador sai
Players.PlayerRemoving:Connect(function(player)
    disableFly(player)
    
    if flyConnections[player.UserId] then
        flyConnections[player.UserId]:Disconnect()
        flyConnections[player.UserId] = nil
    end
    
    flyEnabled[player.UserId] = nil
    flyVelocity[player.UserId] = nil
    lastInputTime[player.UserId] = nil
end)

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

-- Inicia loop de atualização
RunService.Heartbeat:Connect(updateAllFlyingPlayers)

-- Conecta com painel admin
connectToAdminPanel()

-- ========================================
-- EXPOSIÇÃO DE FUNÇÕES
-- ========================================

-- Torna funções disponíveis globalmente
_G.VoeSystem = {
    enable = enableFly,
    disable = disableFly,
    toggle = toggleFly,
    isEnabled = function(player) return flyEnabled[player.UserId] or false end,
    getVelocity = function(player) return flyVelocity[player.UserId] or Vector3.new(0, 0, 0) end
}

debugPrint("Sistema de Voo Aprimorado carregado com sucesso! ✈️")


