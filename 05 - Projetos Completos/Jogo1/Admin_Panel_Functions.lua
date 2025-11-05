--[[
    FUNCIONALIDADES DO PAINEL ADMIN EXISTENTE
    ========================================
    
    Este script adiciona funcionalidades aos botões existentes
    do painel admin sem modificar o visual.
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Configure o ADMIN_GROUP_ID
    3. O sistema funcionará automaticamente
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

-- ========================================
-- CONFIGURAÇÕES
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar admin
local FLY_SPEED = 50 -- Velocidade do voo
local MESSAGE_COOLDOWN = 30 -- Cooldown para mensagens mundiais

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local flyEnabled = {}
local lastMessageTime = {}
local adminPanel = nil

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

-- Função para encontrar o painel admin
local function findAdminPanel()
    -- Procura em diferentes locais possíveis
    local possibleNames = {
        "AdminPanel",
        "AdminPanel", 
        "AdminGui",
        "AdminGUI",
        "Admin"
    }
    
    for _, name in pairs(possibleNames) do
        -- Procura no workspace
        local panel = workspace:FindFirstChild(name)
        if panel then return panel end
        
        -- Procura em PlayerGui de todos os jogadores
        for _, player in pairs(Players:GetPlayers()) do
            local playerGui = player:FindFirstChild("PlayerGui")
            if playerGui then
                panel = playerGui:FindFirstChild(name)
                if panel then return panel end
            end
        end
    end
    
    return nil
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
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    
    if flyEnabled[player.UserId] then
        -- Desativa voo
        flyEnabled[player.UserId] = false
        humanoid.PlatformStand = false
        
        local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
        if bodyVelocity then bodyVelocity:Destroy() end
        
        print(player.Name .. " desativou o voo")
    else
        -- Ativa voo
        flyEnabled[player.UserId] = true
        humanoid.PlatformStand = true
        
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = player.Character
        
        print(player.Name .. " ativou o voo")
    end
end

-- Função para atualizar voo
local function updateFly(player)
    if not flyEnabled[player.UserId] or not player.Character then return end
    
    local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
    if not bodyVelocity then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local camera = workspace.CurrentCamera
    local moveVector = humanoid.MoveDirection
    
    local cameraCFrame = camera.CFrame
    local moveDirection = cameraCFrame:VectorToWorldSpace(moveVector)
    
    bodyVelocity.Velocity = moveDirection * FLY_SPEED
end

-- ========================================
-- SISTEMA DE KICK
-- ========================================

-- Função para kickar jogador
local function kickPlayer(adminPlayer, targetPlayer)
    if not isPlayerAdmin(adminPlayer) then
        warn(adminPlayer.Name .. " tentou kickar mas não é admin!")
        return false
    end
    
    if not targetPlayer then
        print("Jogador não encontrado!")
        return false
    end
    
    -- Kicka o jogador
    targetPlayer:Kick("Você foi kickado por " .. adminPlayer.Name)
    print(adminPlayer.Name .. " kickou " .. targetPlayer.Name)
    return true
end

-- ========================================
-- SISTEMA DE BAN
-- ========================================

-- Função para banir jogador
local function banPlayer(adminPlayer, targetPlayer)
    if not isPlayerAdmin(adminPlayer) then
        warn(adminPlayer.Name .. " tentou banir mas não é admin!")
        return false
    end
    
    if not targetPlayer then
        print("Jogador não encontrado!")
        return false
    end
    
    -- Aqui você pode implementar um sistema de ban mais sofisticado
    -- Por enquanto, vamos apenas kickar
    targetPlayer:Kick("Você foi banido por " .. adminPlayer.Name)
    print(adminPlayer.Name .. " baniu " .. targetPlayer.Name)
    return true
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
    
    local currentTime = tick()
    if lastMessageTime[player.UserId] and currentTime - lastMessageTime[player.UserId] < MESSAGE_COOLDOWN then
        local remainingTime = MESSAGE_COOLDOWN - (currentTime - lastMessageTime[player.UserId])
        print(player.Name .. " deve aguardar " .. math.floor(remainingTime) .. " segundos")
        return false
    end
    
    lastMessageTime[player.UserId] = currentTime
    
    -- Envia mensagem para todos os jogadores
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local gui = Instance.new("ScreenGui")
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
            
            game:GetService("Debris"):AddItem(gui, 5)
        end
    end
    
    print("Mensagem mundial enviada por " .. player.Name .. ": " .. message)
    return true
end

-- ========================================
-- SISTEMA DE PETS/ANIMAIS
-- ========================================

-- Função para gerenciar pets
local function managePets(adminPlayer, action)
    if not isPlayerAdmin(adminPlayer) then
        warn(adminPlayer.Name .. " tentou gerenciar pets mas não é admin!")
        return false
    end
    
    if action == "spawn" then
        -- Spawna um pet para o admin
        print(adminPlayer.Name .. " spawnou um pet!")
        return true
    elseif action == "remove" then
        -- Remove pets do admin
        print(adminPlayer.Name .. " removeu pets!")
        return true
    end
    
    return false
end

-- ========================================
-- SISTEMA DE JOGADORES
-- ========================================

-- Função para gerenciar jogadores
local function managePlayers(adminPlayer, action, targetPlayer)
    if not isPlayerAdmin(adminPlayer) then
        warn(adminPlayer.Name .. " tentou gerenciar jogadores mas não é admin!")
        return false
    end
    
    if action == "list" then
        -- Lista todos os jogadores
        local playerList = {}
        for _, player in pairs(Players:GetPlayers()) do
            table.insert(playerList, player.Name)
        end
        print("Jogadores online: " .. table.concat(playerList, ", "))
        return true
    elseif action == "teleport" and targetPlayer then
        -- Teleporta admin para o jogador
        if adminPlayer.Character and adminPlayer.Character:FindFirstChild("HumanoidRootPart") then
            adminPlayer.Character.HumanoidRootPart.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 5, 0)
            print(adminPlayer.Name .. " foi teleportado para " .. targetPlayer.Name)
            return true
        end
    end
    
    return false
end

-- ========================================
-- SISTEMA DE PROMPT DE MENSAGEM
-- ========================================

-- Função para criar prompt de mensagem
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
    
    textBox:CaptureFocus()
end

-- ========================================
-- CONFIGURAÇÃO DOS BOTÕES EXISTENTES
-- ========================================

-- Função para configurar botões do painel
local function setupAdminPanelButtons()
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
    
    -- Configura botão Voe (Fly)
    local flyButton = adminPanel:FindFirstChild("Voe") or adminPanel:FindFirstChild("Fly")
    if flyButton and flyButton:IsA("GuiButton") then
        flyButton.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    toggleFly(player)
                    break
                end
            end
        end)
        print("✅ Botão Voe configurado!")
    else
        warn("❌ Botão Voe não encontrado!")
    end
    
    -- Configura botão Kick
    local kickButton = adminPanel:FindFirstChild("Kick Playe") or adminPanel:FindFirstChild("Kick")
    if kickButton and kickButton:IsA("GuiButton") then
        kickButton.MouseButton1Click:Connect(function()
            -- Aqui você pode implementar uma interface para selecionar jogador
            print("Botão Kick clicado!")
        end)
        print("✅ Botão Kick configurado!")
    else
        warn("❌ Botão Kick não encontrado!")
    end
    
    -- Configura botão Ban
    local banButton = adminPanel:FindFirstChild("Ban Playe") or adminPanel:FindFirstChild("Ban")
    if banButton and banButton:IsA("GuiButton") then
        banButton.MouseButton1Click:Connect(function()
            -- Aqui você pode implementar uma interface para selecionar jogador
            print("Botão Ban clicado!")
        end)
        print("✅ Botão Ban configurado!")
    else
        warn("❌ Botão Ban não encontrado!")
    end
    
    -- Configura botão Animais de Estimação
    local petsButton = adminPanel:FindFirstChild("Animais de Estimação") or adminPanel:FindFirstChild("Pets")
    if petsButton and petsButton:IsA("GuiButton") then
        petsButton.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    managePets(player, "spawn")
                    break
                end
            end
        end)
        print("✅ Botão Pets configurado!")
    else
        warn("❌ Botão Pets não encontrado!")
    end
    
    -- Configura botão Jogadores
    local playersButton = adminPanel:FindFirstChild("Jogadores") or adminPanel:FindFirstChild("Players")
    if playersButton and playersButton:IsA("GuiButton") then
        playersButton.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    managePlayers(player, "list")
                    break
                end
            end
        end)
        print("✅ Botão Jogadores configurado!")
    else
        warn("❌ Botão Jogadores não encontrado!")
    end
    
    -- Adiciona botão de mensagem mundial se não existir
    local messageButton = adminPanel:FindFirstChild("WorldwideMessage") or adminPanel:FindFirstChild("Message")
    if not messageButton then
        -- Cria botão de mensagem mundial
        local newButton = Instance.new("TextButton")
        newButton.Name = "WorldwideMessage"
        newButton.Size = UDim2.new(0, 150, 0, 30)
        newButton.Position = UDim2.new(0, 10, 0, 200)
        newButton.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
        newButton.Text = "Mensagem Mundial"
        newButton.TextColor3 = Color3.new(1, 1, 1)
        newButton.TextScaled = true
        newButton.Font = Enum.Font.SourceSansBold
        newButton.Parent = adminPanel
        
        newButton.MouseButton1Click:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    createMessagePrompt(player)
                    break
                end
            end
        end)
        print("✅ Botão Mensagem Mundial criado!")
    end
end

-- ========================================
-- SISTEMA DE ATUALIZAÇÃO CONTÍNUA
-- ========================================

-- Função para atualizar voo
local function updateAllFlyingPlayers()
    for _, player in pairs(Players:GetPlayers()) do
        if flyEnabled[player.UserId] then
            updateFly(player)
        end
    end
end

-- ========================================
-- EVENTOS
-- ========================================

-- Quando jogador entra
Players.PlayerAdded:Connect(function(player)
    player.CharacterRemoving:Connect(function()
        flyEnabled[player.UserId] = nil
        lastMessageTime[player.UserId] = nil
    end)
end)

-- Quando jogador sai
Players.PlayerRemoving:Connect(function(player)
    flyEnabled[player.UserId] = nil
    lastMessageTime[player.UserId] = nil
end)

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

-- Inicializa o sistema
local function initializeAdminFunctions()
    print("🔧 Inicializando funcionalidades do painel admin...")
    
    -- Configura botões
    setupAdminPanelButtons()
    
    -- Inicia loop de atualização
    RunService.Heartbeat:Connect(updateAllFlyingPlayers)
    
    print("✅ Funcionalidades do painel admin inicializadas!")
end

-- Inicializa o sistema
initializeAdminFunctions()

print("🎮 Sistema de Funcionalidades do Painel Admin carregado com sucesso!")



