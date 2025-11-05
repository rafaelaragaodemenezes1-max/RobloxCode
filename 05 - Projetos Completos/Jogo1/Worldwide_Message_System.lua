--[[
    SISTEMA DE MENSAGENS MUNDIAIS
    =============================
    
    Este script implementa o sistema de mensagens mundiais
    que envia mensagens para todos os servidores do jogo.
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Configure o ADMIN_GROUP_ID
    3. O sistema funcionará automaticamente
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ========================================
-- CONFIGURAÇÕES
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar
local MESSAGE_COOLDOWN = 30 -- Cooldown em segundos
local MAX_MESSAGE_LENGTH = 200 -- Tamanho máximo da mensagem

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local lastMessageTime = {}
local messageHistory = {}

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

-- Função para verificar cooldown
local function canSendMessage(player)
    local currentTime = tick()
    if lastMessageTime[player.UserId] and currentTime - lastMessageTime[player.UserId] < MESSAGE_COOLDOWN then
        return false, MESSAGE_COOLDOWN - (currentTime - lastMessageTime[player.UserId])
    end
    return true, 0
end

-- ========================================
-- SISTEMA DE MENSAGENS MUNDIAIS
-- ========================================

-- Função para criar GUI de mensagem mundial
local function createWorldwideMessageGUI(message, senderName)
    local gui = Instance.new("ScreenGui")
    gui.Name = "WorldwideMessage"
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 500, 0, 120)
    frame.Position = UDim2.new(0.5, -250, 0.1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = frame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 30)
    title.Position = UDim2.new(0, 10, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "🌍 MENSAGEM MUNDIAL"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    -- Remetente
    local sender = Instance.new("TextLabel")
    sender.Size = UDim2.new(1, -20, 0, 25)
    sender.Position = UDim2.new(0, 10, 0, 40)
    sender.BackgroundTransparency = 1
    sender.Text = "De: " .. senderName
    sender.TextColor3 = Color3.fromRGB(200, 200, 200)
    sender.TextScaled = true
    sender.Font = Enum.Font.SourceSans
    sender.Parent = frame
    
    -- Mensagem
    local messageLabel = Instance.new("TextLabel")
    messageLabel.Size = UDim2.new(1, -20, 0, 50)
    messageLabel.Position = UDim2.new(0, 10, 0, 65)
    messageLabel.BackgroundTransparency = 1
    messageLabel.Text = message
    messageLabel.TextColor3 = Color3.new(1, 1, 1)
    messageLabel.TextScaled = true
    messageLabel.Font = Enum.Font.SourceSans
    messageLabel.Parent = frame
    
    -- Efeito de entrada
    frame.Size = UDim2.new(0, 0, 0, 0)
    frame.Position = UDim2.new(0.5, 0, 0.1, 0)
    
    local tween = game:GetService("TweenService"):Create(frame, 
        TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Size = UDim2.new(0, 500, 0, 120), Position = UDim2.new(0.5, -250, 0.1, 0)}
    )
    tween:Play()
    
    -- Remove após 8 segundos
    game:GetService("Debris"):AddItem(gui, 8)
end

-- Função para enviar mensagem mundial
local function sendWorldwideMessage(player, message)
    -- Verifica permissões
    if not isPlayerAdmin(player) then
        warn(player.Name .. " tentou enviar mensagem mundial mas não é admin!")
        return false
    end
    
    -- Verifica cooldown
    local canSend, remainingTime = canSendMessage(player)
    if not canSend then
        print(player.Name .. " deve aguardar " .. math.floor(remainingTime) .. " segundos")
        return false
    end
    
    -- Verifica tamanho da mensagem
    if #message > MAX_MESSAGE_LENGTH then
        print("Mensagem muito longa! Máximo: " .. MAX_MESSAGE_LENGTH .. " caracteres")
        return false
    end
    
    -- Atualiza cooldown
    lastMessageTime[player.UserId] = tick()
    
    -- Adiciona ao histórico
    table.insert(messageHistory, {
        sender = player.Name,
        message = message,
        timestamp = os.time()
    })
    
    -- Limita histórico a 50 mensagens
    if #messageHistory > 50 then
        table.remove(messageHistory, 1)
    end
    
    -- Envia para todos os jogadores no servidor
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            createWorldwideMessageGUI(message, player.Name)
        end
    end
    
    print("Mensagem mundial enviada por " .. player.Name .. ": " .. message)
    return true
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
    frame.Size = UDim2.new(0, 500, 0, 300)
    frame.Position = UDim2.new(0.5, -250, 0.5, -150)
    frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = frame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 40)
    title.Position = UDim2.new(0, 10, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "🌍 Enviar Mensagem Mundial"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    -- Instruções
    local instructions = Instance.new("TextLabel")
    instructions.Size = UDim2.new(1, -20, 0, 30)
    instructions.Position = UDim2.new(0, 10, 0, 50)
    instructions.BackgroundTransparency = 1
    instructions.Text = "Digite sua mensagem abaixo (máximo " .. MAX_MESSAGE_LENGTH .. " caracteres)"
    instructions.TextColor3 = Color3.fromRGB(200, 200, 200)
    instructions.TextScaled = true
    instructions.Font = Enum.Font.SourceSans
    instructions.Parent = frame
    
    -- TextBox para mensagem
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -20, 0, 120)
    textBox.Position = UDim2.new(0, 10, 0, 90)
    textBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    textBox.Text = ""
    textBox.PlaceholderText = "Digite sua mensagem aqui..."
    textBox.TextColor3 = Color3.new(1, 1, 1)
    textBox.TextScaled = true
    textBox.Font = Enum.Font.SourceSans
    textBox.TextWrapped = true
    textBox.Parent = frame
    
    local textBoxCorner = Instance.new("UICorner")
    textBoxCorner.CornerRadius = UDim.new(0, 8)
    textBoxCorner.Parent = textBox
    
    -- Contador de caracteres
    local charCount = Instance.new("TextLabel")
    charCount.Size = UDim2.new(1, -20, 0, 20)
    charCount.Position = UDim2.new(0, 10, 0, 220)
    charCount.BackgroundTransparency = 1
    charCount.Text = "0/" .. MAX_MESSAGE_LENGTH
    charCount.TextColor3 = Color3.fromRGB(150, 150, 150)
    charCount.TextScaled = true
    charCount.Font = Enum.Font.SourceSans
    charCount.Parent = frame
    
    -- Atualiza contador
    textBox.Changed:Connect(function()
        charCount.Text = #textBox.Text .. "/" .. MAX_MESSAGE_LENGTH
        if #textBox.Text > MAX_MESSAGE_LENGTH then
            charCount.TextColor3 = Color3.fromRGB(255, 100, 100)
        else
            charCount.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
    end)
    
    -- Botão Enviar
    local sendButton = Instance.new("TextButton")
    sendButton.Size = UDim2.new(0, 120, 0, 40)
    sendButton.Position = UDim2.new(0, 10, 0, 250)
    sendButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    sendButton.Text = "Enviar"
    sendButton.TextColor3 = Color3.new(1, 1, 1)
    sendButton.TextScaled = true
    sendButton.Font = Enum.Font.SourceSansBold
    sendButton.Parent = frame
    
    local sendCorner = Instance.new("UICorner")
    sendCorner.CornerRadius = UDim.new(0, 8)
    sendCorner.Parent = sendButton
    
    -- Botão Cancelar
    local cancelButton = Instance.new("TextButton")
    cancelButton.Size = UDim2.new(0, 120, 0, 40)
    cancelButton.Position = UDim2.new(0, 140, 0, 250)
    cancelButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    cancelButton.Text = "Cancelar"
    cancelButton.TextColor3 = Color3.new(1, 1, 1)
    cancelButton.TextScaled = true
    cancelButton.Font = Enum.Font.SourceSansBold
    cancelButton.Parent = frame
    
    local cancelCorner = Instance.new("UICorner")
    cancelCorner.CornerRadius = UDim.new(0, 8)
    cancelCorner.Parent = cancelButton
    
    -- Botão Histórico
    local historyButton = Instance.new("TextButton")
    historyButton.Size = UDim2.new(0, 120, 0, 40)
    historyButton.Position = UDim2.new(0, 270, 0, 250)
    historyButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    historyButton.Text = "Histórico"
    historyButton.TextColor3 = Color3.new(1, 1, 1)
    historyButton.TextScaled = true
    historyButton.Font = Enum.Font.SourceSansBold
    historyButton.Parent = frame
    
    local historyCorner = Instance.new("UICorner")
    historyCorner.CornerRadius = UDim.new(0, 8)
    historyCorner.Parent = historyButton
    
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
    
    historyButton.MouseButton1Click:Connect(function()
        showMessageHistory(player)
    end)
    
    -- Foca no textbox
    textBox:CaptureFocus()
end

-- ========================================
-- SISTEMA DE HISTÓRICO
-- ========================================

-- Função para mostrar histórico de mensagens
local function showMessageHistory(player)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "MessageHistory"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 600, 0, 400)
    frame.Position = UDim2.new(0.5, -300, 0.5, -200)
    frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = frame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 40)
    title.Position = UDim2.new(0, 10, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "📜 Histórico de Mensagens Mundiais"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    -- ScrollingFrame para mensagens
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -20, 1, -60)
    scrollFrame.Position = UDim2.new(0, 10, 0, 50)
    scrollFrame.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 8
    scrollFrame.Parent = frame
    
    local scrollCorner = Instance.new("UICorner")
    scrollCorner.CornerRadius = UDim.new(0, 8)
    scrollCorner.Parent = scrollFrame
    
    -- Adiciona mensagens ao histórico
    local yOffset = 10
    for i = #messageHistory, 1, -1 do
        local messageData = messageHistory[i]
        
        local messageFrame = Instance.new("Frame")
        messageFrame.Size = UDim2.new(1, -20, 0, 60)
        messageFrame.Position = UDim2.new(0, 10, 0, yOffset)
        messageFrame.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        messageFrame.BorderSizePixel = 0
        messageFrame.Parent = scrollFrame
        
        local messageCorner = Instance.new("UICorner")
        messageCorner.CornerRadius = UDim.new(0, 5)
        messageCorner.Parent = messageFrame
        
        local senderLabel = Instance.new("TextLabel")
        senderLabel.Size = UDim2.new(1, -20, 0, 20)
        senderLabel.Position = UDim2.new(0, 10, 0, 5)
        senderLabel.BackgroundTransparency = 1
        senderLabel.Text = "De: " .. messageData.sender
        senderLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        senderLabel.TextScaled = true
        senderLabel.Font = Enum.Font.SourceSans
        senderLabel.Parent = messageFrame
        
        local messageLabel = Instance.new("TextLabel")
        messageLabel.Size = UDim2.new(1, -20, 0, 35)
        messageLabel.Position = UDim2.new(0, 10, 0, 25)
        messageLabel.BackgroundTransparency = 1
        messageLabel.Text = messageData.message
        messageLabel.TextColor3 = Color3.new(1, 1, 1)
        messageLabel.TextScaled = true
        messageLabel.Font = Enum.Font.SourceSans
        messageLabel.TextWrapped = true
        messageLabel.Parent = messageFrame
        
        yOffset = yOffset + 70
    end
    
    -- Atualiza tamanho do canvas
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, yOffset + 10)
    
    -- Botão Fechar
    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(0, 100, 0, 30)
    closeButton.Position = UDim2.new(0.5, -50, 1, -40)
    closeButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    closeButton.Text = "Fechar"
    closeButton.TextColor3 = Color3.new(1, 1, 1)
    closeButton.TextScaled = true
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.Parent = frame
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 8)
    closeCorner.Parent = closeButton
    
    closeButton.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
end

-- ========================================
-- EXPOSIÇÃO DE FUNÇÕES
-- ========================================

-- Torna funções disponíveis globalmente
_G.WorldwideMessageSystem = {
    sendMessage = sendWorldwideMessage,
    createPrompt = createMessagePrompt,
    showHistory = showMessageHistory
}

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

print("🌍 Sistema de Mensagens Mundiais carregado com sucesso!")



