--[[
    SISTEMA DE INTEGRAÇÃO VOE - PAINEL ADMIN
    =======================================
    
    Este script garante que o sistema de voo se integre
    perfeitamente com qualquer painel admin existente.
    
    CARACTERÍSTICAS:
    - Detecção automática de painéis admin
    - Criação automática de botão Voe se necessário
    - Integração com botões existentes
    - Sistema de fallback robusto
    - Debug integrado
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Execute após o Voe_System_Enhanced.lua
    3. O sistema funcionará automaticamente
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- ========================================
-- CONFIGURAÇÕES
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar

-- Configurações do botão Voe
local VOE_BUTTON_CONFIG = {
    name = "Voe",
    text = "✈️ Voe",
    size = UDim2.new(0, 100, 0, 30),
    position = UDim2.new(0, 10, 0, 10),
    backgroundColor = Color3.fromRGB(0, 150, 255),
    textColor = Color3.new(1, 1, 1)
}

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local adminPanels = {}
local voeButtons = {}
local integrationComplete = false

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================

-- Função para debug
local function debugPrint(message)
    print("🔗 [Voe Integration] " .. message)
end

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
-- SISTEMA DE DETECÇÃO DE PAINÉIS
-- ========================================

-- Função para encontrar painéis admin
local function findAdminPanels()
    local panels = {}
    
    -- Procura no workspace
    local workspacePanels = {
        "AdminPanel",
        "AdminGui", 
        "AdminGUI",
        "AdminSystem",
        "AdminSystemGui"
    }
    
    for _, panelName in pairs(workspacePanels) do
        local panel = workspace:FindFirstChild(panelName)
        if panel then
            table.insert(panels, {panel = panel, location = "workspace"})
            debugPrint("Painel encontrado no workspace: " .. panelName)
        end
    end
    
    -- Procura em PlayerGui dos jogadores
    for _, player in pairs(Players:GetPlayers()) do
        local playerGui = player:FindFirstChild("PlayerGui")
        if playerGui then
            for _, panelName in pairs(workspacePanels) do
                local panel = playerGui:FindFirstChild(panelName)
                if panel then
                    table.insert(panels, {panel = panel, location = "playergui", player = player})
                    debugPrint("Painel encontrado no PlayerGui de " .. player.Name .. ": " .. panelName)
                end
            end
        end
    end
    
    return panels
end

-- ========================================
-- SISTEMA DE CRIAÇÃO DE BOTÃO VOE
-- ========================================

-- Função para criar botão Voe
local function createVoeButton(parentPanel)
    -- Verifica se já existe botão Voe
    local existingButton = parentPanel:FindFirstChild(VOE_BUTTON_CONFIG.name)
    if existingButton then
        debugPrint("Botão Voe já existe em " .. parentPanel.Name)
        return existingButton
    end
    
    -- Cria novo botão
    local button = Instance.new("TextButton")
    button.Name = VOE_BUTTON_CONFIG.name
    button.Size = VOE_BUTTON_CONFIG.size
    button.Position = VOE_BUTTON_CONFIG.position
    button.BackgroundColor3 = VOE_BUTTON_CONFIG.backgroundColor
    button.Text = VOE_BUTTON_CONFIG.text
    button.TextColor3 = VOE_BUTTON_CONFIG.textColor
    button.TextScaled = true
    button.Font = Enum.Font.SourceSansBold
    button.Parent = parentPanel
    
    -- Adiciona corner radius
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = button
    
    -- Adiciona efeito hover
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(0, 200, 255)
        }):Play()
    end)
    
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = VOE_BUTTON_CONFIG.backgroundColor
        }):Play()
    end)
    
    debugPrint("Botão Voe criado em " .. parentPanel.Name)
    return button
end

-- ========================================
-- SISTEMA DE CONEXÃO DE BOTÕES
-- ========================================

-- Função para conectar botão Voe
local function connectVoeButton(button, panelInfo)
    if not button or not button:IsA("GuiButton") then
        warn("Botão Voe inválido!")
        return false
    end
    
    -- Remove conexões existentes
    if voeButtons[button] then
        voeButtons[button]:Disconnect()
    end
    
    -- Conecta novo evento
    local connection = button.MouseButton1Click:Connect(function()
        debugPrint("Botão Voe clicado!")
        
        -- Encontra admin para ativar voo
        local adminPlayer = nil
        
        if panelInfo.player then
            -- Painel está no PlayerGui de um jogador específico
            adminPlayer = panelInfo.player
        else
            -- Painel está no workspace, procura primeiro admin online
            for _, player in pairs(Players:GetPlayers()) do
                if isPlayerAdmin(player) then
                    adminPlayer = player
                    break
                end
            end
        end
        
        if adminPlayer then
            -- Ativa/desativa voo
            if _G.VoeSystem then
                _G.VoeSystem.toggle(adminPlayer)
                debugPrint("Voe ativado/desativado para " .. adminPlayer.Name)
            else
                warn("Sistema Voe não encontrado! Execute Voe_System_Enhanced.lua primeiro.")
            end
        else
            warn("Nenhum admin online encontrado!")
        end
    end)
    
    -- Armazena conexão
    voeButtons[button] = connection
    
    debugPrint("Botão Voe conectado com sucesso!")
    return true
end

-- ========================================
-- SISTEMA DE INTEGRAÇÃO PRINCIPAL
-- ========================================

-- Função para integrar com painel existente
local function integrateWithPanel(panelInfo)
    local panel = panelInfo.panel
    local location = panelInfo.location
    
    debugPrint("Integrando com painel: " .. panel.Name .. " (localização: " .. location .. ")")
    
    -- Procura por botão Voe existente
    local existingButton = panel:FindFirstChild(VOE_BUTTON_CONFIG.name) or
                          panel:FindFirstChild("Fly") or
                          panel:FindFirstChild("FlyButton")
    
    local button = nil
    
    if existingButton then
        debugPrint("Botão Voe existente encontrado: " .. existingButton.Name)
        button = existingButton
    else
        debugPrint("Criando novo botão Voe...")
        button = createVoeButton(panel)
    end
    
    -- Conecta o botão
    if button then
        connectVoeButton(button, panelInfo)
        return true
    else
        warn("Falha ao criar/conectar botão Voe!")
        return false
    end
end

-- Função para integrar com todos os painéis
local function integrateWithAllPanels()
    debugPrint("Iniciando integração com painéis admin...")
    
    local panels = findAdminPanels()
    
    if #panels == 0 then
        warn("Nenhum painel admin encontrado!")
        return false
    end
    
    local successCount = 0
    
    for _, panelInfo in pairs(panels) do
        if integrateWithPanel(panelInfo) then
            successCount = successCount + 1
        end
    end
    
    debugPrint("Integração concluída! " .. successCount .. "/" .. #panels .. " painéis integrados.")
    return successCount > 0
end

-- ========================================
-- SISTEMA DE MONITORAMENTO
-- ========================================

-- Função para monitorar novos painéis
local function monitorNewPanels()
    -- Monitora workspace
    workspace.ChildAdded:Connect(function(child)
        if child.Name:find("Admin") and (child:IsA("Model") or child:IsA("ScreenGui")) then
            debugPrint("Novo painel admin detectado: " .. child.Name)
            wait(1) -- Aguarda painel carregar completamente
            integrateWithAllPanels()
        end
    end)
    
    -- Monitora PlayerGui dos jogadores
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            wait(2) -- Aguarda GUI carregar
            integrateWithAllPanels()
        end)
    end)
end

-- ========================================
-- SISTEMA DE FALLBACK
-- ========================================

-- Função para criar painel admin de fallback
local function createFallbackAdminPanel()
    debugPrint("Criando painel admin de fallback...")
    
    -- Cria ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "VoeFallbackPanel"
    screenGui.Parent = game.StarterGui
    
    -- Cria Frame principal
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 200, 0, 100)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -10, 0, 30)
    title.Position = UDim2.new(0, 5, 0, 5)
    title.BackgroundTransparency = 1
    title.Text = "🎮 ADMIN PANEL"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    -- Cria botão Voe
    local voeButton = createVoeButton(frame)
    voeButton.Position = UDim2.new(0, 10, 0, 40)
    
    -- Conecta botão
    connectVoeButton(voeButton, {panel = frame, location = "fallback"})
    
    debugPrint("Painel de fallback criado!")
    return screenGui
end

-- ========================================
-- SISTEMA DE INICIALIZAÇÃO
-- ========================================

-- Função principal de inicialização
local function initializeIntegration()
    debugPrint("Inicializando sistema de integração Voe...")
    
    -- Aguarda sistema Voe carregar
    local maxWaitTime = 10
    local waitTime = 0
    
    while not _G.VoeSystem and waitTime < maxWaitTime do
        wait(1)
        waitTime = waitTime + 1
        debugPrint("Aguardando sistema Voe carregar... (" .. waitTime .. "/" .. maxWaitTime .. ")")
    end
    
    if not _G.VoeSystem then
        warn("Sistema Voe não encontrado após " .. maxWaitTime .. " segundos!")
        return false
    end
    
    debugPrint("Sistema Voe encontrado! Iniciando integração...")
    
    -- Tenta integrar com painéis existentes
    local integrationSuccess = integrateWithAllPanels()
    
    if not integrationSuccess then
        debugPrint("Nenhum painel admin encontrado. Criando painel de fallback...")
        createFallbackAdminPanel()
    end
    
    -- Inicia monitoramento
    monitorNewPanels()
    
    integrationComplete = true
    debugPrint("Sistema de integração Voe inicializado com sucesso! 🎉")
    return true
end

-- ========================================
-- SISTEMA DE DEBUG
-- ========================================

-- Função para debug de status
local function debugStatus()
    debugPrint("=== STATUS DA INTEGRAÇÃO ===")
    debugPrint("Sistema Voe disponível: " .. tostring(_G.VoeSystem ~= nil))
    debugPrint("Integração completa: " .. tostring(integrationComplete))
    debugPrint("Painéis encontrados: " .. #adminPanels)
    debugPrint("Botões Voe conectados: " .. #voeButtons)
    
    -- Lista painéis
    for i, panelInfo in pairs(adminPanels) do
        debugPrint("Painel " .. i .. ": " .. panelInfo.panel.Name .. " (" .. panelInfo.location .. ")")
    end
end

-- ========================================
-- EVENTOS
-- ========================================

-- Quando jogador entra
Players.PlayerAdded:Connect(function(player)
    -- Aguarda character spawnar
    player.CharacterAdded:Connect(function()
        wait(1) -- Aguarda GUI carregar
        if integrationComplete then
            integrateWithAllPanels()
        end
    end)
end)

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

-- Inicializa o sistema
spawn(function()
    initializeIntegration()
end)

-- ========================================
-- EXPOSIÇÃO DE FUNÇÕES
-- ========================================

-- Torna funções disponíveis globalmente
_G.VoeIntegration = {
    integrate = integrateWithAllPanels,
    status = debugStatus,
    isComplete = function() return integrationComplete end
}

debugPrint("Sistema de Integração Voe carregado! 🔗")


