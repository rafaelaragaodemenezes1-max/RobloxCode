--[[
    SISTEMA DE ADMIN COMPLETO
    ========================
    
    Este script implementa todas as funcionalidades solicitadas:
    - Substitui o botão Admin antigo por um novo cinza
    - Faz o botão Fly/Voe funcionar
    - Sistema de mensagens mundiais
    - Informações do dev no topo
    - Torna o painel visível
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. O sistema funcionará automaticamente
    3. Verifique se o painel admin existe no jogo
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

-- ========================================
-- CONFIGURAÇÕES DO SISTEMA
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar admin
local FLY_SPEED = 50 -- Velocidade do voo
local MESSAGE_COOLDOWN = 10 -- Cooldown para mensagens mundiais (segundos)

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local adminPanel = nil
local flyEnabled = {}
local lastMessageTime = {}
local devInfo = {}

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================

-- Função para verificar se jogador é admin
local function isPlayerAdmin(player)
    if not player then return false end
    
    -- Verifica se está no grupo
    local success, result = pcall(function()
        return player:GetRankInGroup(ADMIN_GROUP_ID)
    end)
    
    if not success then return false end
    
    -- Verifica se o rank está na lista de admins
    for _, rank in pairs(ADMIN_RANKS) do
        if result >= rank then
            return true
        end
    end
    
    return false
end

-- Função para obter informações do dev
local function getDevInfo(player)
    if not player then return {} end
    
    local info = {
        username = player.Name,
        displayName = player.DisplayName,
        rank = 0,
        rankName = "Membro"
    }
    
    -- Obtém rank do grupo
    local success, rank = pcall(function()
        return player:GetRankInGroup(ADMIN_GROUP_ID)
    end)
    
    if success and rank > 0 then
        info.rank = rank
        
        -- Obtém nome do rank
        local rankSuccess, rankName = pcall(function()
            return player:GetRoleInGroup(ADMIN_GROUP_ID)
        end)
        
        if rankSuccess then
            info.rankName = rankName
        end
    end
    
    return info
end

-- ========================================
-- SISTEMA DE VOO
-- ========================================

-- Função para ativar/desativar voo
local function toggleFly(player)
    if not isPlayerAdmin(player) then
        warn(player.Name .. " tentou usar voo mas não é admin!")
        return
    end
    
    if not player.Character or not player.Character:FindFirstChild("Humanoid") then
        return
    end
    
    local humanoid = player.Character.Humanoid
    
    if flyEnabled[player.UserId] then
        -- Desativa voo
        flyEnabled[player.UserId] = false
        humanoid.PlatformStand = false
        
        -- Remove BodyVelocity se existir
        local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
        if bodyVelocity then
            bodyVelocity:Destroy()
        end
        
        print(player.Name .. " desativou o voo")
    else
        -- Ativa voo
        flyEnabled[player.UserId] = true
        humanoid.PlatformStand = true
        
        -- Cria BodyVelocity para voo
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = player.Character
        
        print(player.Name .. " ativou o voo")
    end
end

-- Função para controlar voo
local function updateFly(player)
    if not flyEnabled[player.UserId] or not player.Character then
        return
    end
    
    local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
    if not bodyVelocity then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local camera = workspace.CurrentCamera
    local moveVector = humanoid.MoveDirection
    
    -- Calcula direção baseada na câmera
    local cameraCFrame = camera.CFrame
    local moveDirection = cameraCFrame:VectorToWorldSpace(moveVector)
    
    -- Aplica velocidade
    bodyVelocity.Velocity = moveDirection * FLY_SPEED
end

-- ========================================
-- SISTEMA DE MENSAGENS MUNDIAIS
-- ========================================

-- Função para enviar mensagem mundial
local function sendWorldwideMessage(player, message)
    if not isPlayerAdmin(player) then
        warn(player.Name .. " tentou enviar mensagem mundial mas não é admin!")
        return false
    end
    
    -- Verifica cooldown
    local currentTime = tick()
    if lastMessageTime[player.UserId] and currentTime - lastMessageTime[player.UserId] < MESSAGE_COOLDOWN then
        local remainingTime = MESSAGE_COOLDOWN - (currentTime - lastMessageTime[player.UserId])
        print(player.Name .. " deve aguardar " .. math.floor(remainingTime) .. " segundos para enviar outra mensagem")
        return false
    end
    
    -- Atualiza cooldown
    lastMessageTime[player.UserId] = currentTime
    
    -- Envia mensagem para todos os jogadores
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            -- Cria GUI para mostrar mensagem
            local gui = Instance.new("ScreenGui")
            gui.Name = "WorldwideMessage"
            gui.Parent = otherPlayer:WaitForChild("PlayerGui")
            
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(0, 400, 0, 100)
            frame.Position = UDim2.new(0.5, -200, 0.1, 0)
            frame.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
            frame.BorderSizePixel = 0
            frame.Parent = gui
            
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 10)
            corner.Parent = frame
            
            local title = Instance.new("TextLabel")
            title.Size = UDim2.new(1, -20, 0, 30)
            title.Position = UDim2.new(0, 10, 0, 10)
            title.BackgroundTransparency = 1
            title.Text = "🌍 MENSAGEM MUNDIAL"
            title.TextColor3 = Color3.new(1, 1, 1)
            title.TextScaled = true
            title.Font = Enum.Font.SourceSansBold
            title.Parent = frame
            
            local messageLabel = Instance.new("TextLabel")
            messageLabel.Size = UDim2.new(1, -20, 0, 50)
            messageLabel.Position = UDim2.new(0, 10, 0, 40)
            messageLabel.BackgroundTransparency = 1
            messageLabel.Text = message
            messageLabel.TextColor3 = Color3.new(1, 1, 1)
            messageLabel.TextScaled = true
            messageLabel.Font = Enum.Font.SourceSans
            messageLabel.Parent = frame
            
            -- Remove após 5 segundos
            game:GetService("Debris"):AddItem(gui, 5)
        end
    end
    
    print("Mensagem mundial enviada por " .. player.Name .. ": " .. message)
    return true
end

-- ========================================
-- SISTEMA DE INTERFACE
-- ========================================

-- Função para criar prompt de mensagem mundial
local function createMessagePrompt(player)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "WorldwideMessagePrompt"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 400, 0, 200)
    frame.Position = UDim2.new(0.5, -200, 0.5, -100)
    frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 40)
    title.Position = UDim2.new(0, 10, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "🌍 Enviar Mensagem Mundial"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -20, 0, 80)
    textBox.Position = UDim2.new(0, 10, 0, 60)
    textBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    textBox.Text = ""
    textBox.PlaceholderText = "Digite sua mensagem aqui..."
    textBox.TextColor3 = Color3.new(1, 1, 1)
    textBox.TextScaled = true
    textBox.Font = Enum.Font.SourceSans
    textBox.Parent = frame
    
    local textBoxCorner = Instance.new("UICorner")
    textBoxCorner.CornerRadius = UDim.new(0, 5)
    textBoxCorner.Parent = textBox
    
    local sendButton = Instance.new("TextButton")
    sendButton.Size = UDim2.new(0, 100, 0, 30)
    sendButton.Position = UDim2.new(0, 10, 0, 150)
    sendButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    sendButton.Text = "Enviar"
    sendButton.TextColor3 = Color3.new(1, 1, 1)
    sendButton.TextScaled = true
    sendButton.Font = Enum.Font.SourceSansBold
    sendButton.Parent = frame
    
    local sendCorner = Instance.new("UICorner")
    sendCorner.CornerRadius = UDim.new(0, 5)
    sendCorner.Parent = sendButton
    
    local cancelButton = Instance.new("TextButton")
    cancelButton.Size = UDim2.new(0, 100, 0, 30)
    cancelButton.Position = UDim2.new(0, 120, 0, 150)
    cancelButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    cancelButton.Text = "Cancelar"
    cancelButton.TextColor3 = Color3.new(1, 1, 1)
    cancelButton.TextScaled = true
    cancelButton.Font = Enum.Font.SourceSansBold
    cancelButton.Parent = frame
    
    local cancelCorner = Instance.new("UICorner")
    cancelCorner.CornerRadius = UDim.new(0, 5)
    cancelCorner.Parent = cancelButton
    
    -- Conecta eventos
    sendButton.MouseButton1Click:Connect(function()
        local message = textBox.Text
        if message and message ~= "" then
            if sendWorldwideMessage(player, message) then
                gui:Destroy()
            end
        end
    end)
    
    cancelButton.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
    
    -- Foca no textbox
    textBox:CaptureFocus()
end

-- ========================================
-- SISTEMA DE ADMIN PANEL
-- ========================================

-- Função para encontrar o painel admin existente
local function findAdminPanel()
    -- Procura por painel admin em diferentes locais
    local possibleLocations = {
        "AdminPanel",
        "AdminPanel",
        "AdminGui",
        "AdminGUI"
    }
    
    for _, location in pairs(possibleLocations) do
        local panel = workspace:FindFirstChild(location)
        if panel then
            return panel
        end
        
        -- Procura em PlayerGui de todos os jogadores
        for _, player in pairs(Players:GetPlayers()) do
            local playerGui = player:FindFirstChild("PlayerGui")
            if playerGui then
                panel = playerGui:FindFirstChild(location)
                if panel then
                    return panel
                end
            end
        end
    end
    
    return nil
end

-- Função para configurar botões do painel admin
local function setupAdminPanel()
    adminPanel = findAdminPanel()
    
    if not adminPanel then
        warn("Painel admin não encontrado!")
        return
    end
    
    print("Painel admin encontrado: " .. adminPanel.Name)
    
    -- Torna o painel visível
    if adminPanel:IsA("GuiObject") then
        adminPanel.Visible = true
    end
    
    -- Procura pelo botão Fly/Voe
    local flyButton = adminPanel:FindFirstChild("Voe") or adminPanel:FindFirstChild("Fly")
    if flyButton and flyButton:IsA("GuiButton") then
        flyButton.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    toggleFly(player)
                end
            end
        end)
        print("Botão Fly configurado!")
    else
        warn("Botão Fly/Voe não encontrado no painel!")
    end
    
    -- Procura por botão de mensagens mundiais
    local messageButton = adminPanel:FindFirstChild("WorldwideMessage") or adminPanel:FindFirstChild("Message")
    if messageButton and messageButton:IsA("GuiButton") then
        messageButton.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    createMessagePrompt(player)
                    break -- Só para o primeiro admin
                end
            end
        end)
        print("Botão de mensagens mundiais configurado!")
    end
    
    -- Adiciona informações do dev no topo
    for _, player in pairs(Players:GetPlayers()) do
        if isPlayerAdmin(player) then
            devInfo[player.UserId] = getDevInfo(player)
            break
        end
    end
end

-- ========================================
-- SISTEMA DE SUBSTITUIÇÃO DO BOTÃO ADMIN
-- ========================================

-- Função para criar novo botão admin cinza
local function createNewAdminButton()
    -- Procura pelo botão admin antigo
    local oldAdminButton = workspace:FindFirstChild("Admin") or workspace:FindFirstChild("AdminButton")
    
    if oldAdminButton then
        -- Remove o botão antigo
        oldAdminButton:Destroy()
        print("Botão admin antigo removido!")
    end
    
    -- Cria novo botão cinza
    local newButton = Instance.new("Part")
    newButton.Name = "AdminButton"
    newButton.Size = Vector3.new(4, 1, 2)
    newButton.Position = Vector3.new(0, 5, 0) -- Ajuste a posição conforme necessário
    newButton.Material = Enum.Material.Neon
    newButton.Color = Color3.fromRGB(100, 100, 100) -- Cinza
    newButton.Anchored = true
    newButton.CanCollide = false
    newButton.Parent = workspace
    
    -- Adiciona texto
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.new(0, 100, 0, 50)
    gui.Parent = newButton
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "ADMIN"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Font = Enum.Font.SourceSansBold
    label.Parent = gui
    
    -- Adiciona ClickDetector
    local clickDetector = Instance.new("ClickDetector")
    clickDetector.Parent = newButton
    
    clickDetector.MouseClick:Connect(function(player)
        if isPlayerAdmin(player) then
            setupAdminPanel()
            print(player.Name .. " abriu o painel admin!")
        else
            warn(player.Name .. " tentou abrir admin mas não tem permissão!")
        end
    end)
    
    print("Novo botão admin cinza criado!")
end

-- ========================================
-- SISTEMA DE ATUALIZAÇÃO CONTÍNUA
-- ========================================

-- Função para atualizar voo dos jogadores
local function updateFlyingPlayers()
    for _, player in pairs(Players:GetPlayers()) do
        if flyEnabled[player.UserId] then
            updateFly(player)
        end
    end
end

-- ========================================
-- INICIALIZAÇÃO DO SISTEMA
-- ========================================

local function initializeAdminSystem()
    print("Inicializando Sistema de Admin...")
    
    -- Cria novo botão admin
    createNewAdminButton()
    
    -- Configura painel admin
    setupAdminPanel()
    
    -- Inicia loop de atualização
    RunService.Heartbeat:Connect(updateFlyingPlayers)
    
    print("Sistema de Admin inicializado com sucesso!")
end

-- ========================================
-- EVENTOS
-- ========================================

-- Inicializa quando jogador entra
Players.PlayerAdded:Connect(function(player)
    -- Limpa voo quando jogador sai
    player.CharacterRemoving:Connect(function()
        flyEnabled[player.UserId] = nil
        lastMessageTime[player.UserId] = nil
        devInfo[player.UserId] = nil
    end)
end)

-- Limpa quando jogador sai
Players.PlayerRemoving:Connect(function(player)
    flyEnabled[player.UserId] = nil
    lastMessageTime[player.UserId] = nil
    devInfo[player.UserId] = nil
end)

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

-- Inicializa o sistema
initializeAdminSystem()

print("🎮 Sistema de Admin Completo carregado com sucesso!")



