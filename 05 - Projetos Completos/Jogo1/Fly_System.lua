--[[
    SISTEMA DE VOO COMPLETO
    ======================
    
    Este script implementa o sistema de voo para admins
    com controles suaves e responsivos.
    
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

-- ========================================
-- CONFIGURAÇÕES
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar
local FLY_SPEED = 50 -- Velocidade base do voo
local FLY_ACCELERATION = 100 -- Aceleração do voo
local FLY_DECELERATION = 0.8 -- Desaceleração do voo
local FLY_UP_SPEED = 30 -- Velocidade para voar para cima
local FLY_DOWN_SPEED = 20 -- Velocidade para voar para baixo

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local flyEnabled = {}
local flyVelocity = {}
local flyConnections = {}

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

-- ========================================
-- SISTEMA DE VOO
-- ========================================

-- Função para ativar voo
local function enableFly(player)
    if not isPlayerAdmin(player) then
        warn(player.Name .. " tentou ativar voo mas não é admin!")
        return false
    end
    
    if not player.Character or not player.Character:FindFirstChild("Humanoid") then
        return false
    end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    
    if not rootPart then return false end
    
    -- Ativa voo
    flyEnabled[player.UserId] = true
    flyVelocity[player.UserId] = Vector3.new(0, 0, 0)
    humanoid.PlatformStand = true
    
    -- Cria BodyVelocity para voo
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.Parent = rootPart
    
    -- Cria BodyAngularVelocity para rotação
    local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
    bodyAngularVelocity.MaxTorque = Vector3.new(4000, 4000, 4000)
    bodyAngularVelocity.AngularVelocity = Vector3.new(0, 0, 0)
    bodyAngularVelocity.Parent = rootPart
    
    print(player.Name .. " ativou o voo!")
    return true
end

-- Função para desativar voo
local function disableFly(player)
    if not flyEnabled[player.UserId] then return end
    
    flyEnabled[player.UserId] = false
    flyVelocity[player.UserId] = nil
    
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        local humanoid = player.Character:FindFirstChild("Humanoid")
        humanoid.PlatformStand = false
        
        -- Remove BodyVelocity e BodyAngularVelocity
        local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
        if bodyVelocity then bodyVelocity:Destroy() end
        
        local bodyAngularVelocity = player.Character:FindFirstChild("BodyAngularVelocity")
        if bodyAngularVelocity then bodyAngularVelocity:Destroy() end
    end
    
    print(player.Name .. " desativou o voo!")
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
-- SISTEMA DE CONTROLES DE VOO
-- ========================================

-- Função para calcular direção de voo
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
    
    -- Movimento para cima/baixo (usando teclas específicas)
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        finalDirection = finalDirection + upDirection
    elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        finalDirection = finalDirection - upDirection
    end
    
    return finalDirection
end

-- Função para atualizar voo
local function updateFly(player)
    if not flyEnabled[player.UserId] or not player.Character then
        return
    end
    
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local bodyVelocity = rootPart:FindFirstChild("BodyVelocity")
    if not bodyVelocity then return end
    
    -- Calcula direção de voo
    local flyDirection = calculateFlyDirection(player)
    
    -- Aplica aceleração/desaceleração
    if flyDirection.Magnitude > 0 then
        -- Acelera na direção do movimento
        flyVelocity[player.UserId] = flyVelocity[player.UserId] + flyDirection * FLY_ACCELERATION * 0.016
    else
        -- Desacelera gradualmente
        flyVelocity[player.UserId] = flyVelocity[player.UserId] * FLY_DECELERATION
    end
    
    -- Limita velocidade máxima
    if flyVelocity[player.UserId].Magnitude > FLY_SPEED then
        flyVelocity[player.UserId] = flyVelocity[player.UserId].Unit * FLY_SPEED
    end
    
    -- Aplica velocidade
    bodyVelocity.Velocity = flyVelocity[player.UserId]
end

-- ========================================
-- SISTEMA DE INTERFACE
-- ========================================

-- Função para criar GUI de voo
local function createFlyGUI(player)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "FlyGUI"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 200, 0, 100)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -10, 0, 30)
    title.Position = UDim2.new(0, 5, 0, 5)
    title.BackgroundTransparency = 1
    title.Text = "✈️ VOO ATIVO"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local instructions = Instance.new("TextLabel")
    instructions.Size = UDim2.new(1, -10, 0, 60)
    instructions.Position = UDim2.new(0, 5, 0, 35)
    instructions.BackgroundTransparency = 1
    instructions.Text = "WASD: Mover\nSpace: Subir\nShift: Descer\nE: Desativar"
    instructions.TextColor3 = Color3.new(1, 1, 1)
    instructions.TextScaled = true
    instructions.Font = Enum.Font.SourceSans
    instructions.Parent = frame
    
    return gui
end

-- Função para remover GUI de voo
local function removeFlyGUI(player)
    local playerGui = player:FindFirstChild("PlayerGui")
    if playerGui then
        local flyGUI = playerGui:FindFirstChild("FlyGUI")
        if flyGUI then
            flyGUI:Destroy()
        end
    end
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
-- SISTEMA DE ATUALIZAÇÃO CONTÍNUA
-- ========================================

-- Função para atualizar voo de todos os jogadores
local function updateAllFlyingPlayers()
    for _, player in pairs(Players:GetPlayers()) do
        if flyEnabled[player.UserId] then
            updateFly(player)
        end
    end
end

-- ========================================
-- SISTEMA DE INTEGRAÇÃO COM PAINEL ADMIN
-- ========================================

-- Função para conectar com botão do painel admin
local function connectToAdminPanel()
    -- Procura pelo painel admin
    local adminPanel = workspace:FindFirstChild("AdminPanel") or 
                      workspace:FindFirstChild("AdminPanel") or
                      workspace:FindFirstChild("AdminGui")
    
    if adminPanel then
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
            print("Botão Fly conectado ao painel admin!")
        else
            warn("Botão Fly não encontrado no painel admin!")
        end
    else
        warn("Painel admin não encontrado!")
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
        removeFlyGUI(player)
        
        if flyConnections[player.UserId] then
            flyConnections[player.UserId]:Disconnect()
            flyConnections[player.UserId] = nil
        end
    end)
end)

-- Quando jogador sai
Players.PlayerRemoving:Connect(function(player)
    disableFly(player)
    removeFlyGUI(player)
    
    if flyConnections[player.UserId] then
        flyConnections[player.UserId]:Disconnect()
        flyConnections[player.UserId] = nil
    end
    
    flyEnabled[player.UserId] = nil
    flyVelocity[player.UserId] = nil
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
_G.FlySystem = {
    enable = enableFly,
    disable = disableFly,
    toggle = toggleFly,
    isEnabled = function(player) return flyEnabled[player.UserId] or false end
}

print("✈️ Sistema de Voo carregado com sucesso!")



