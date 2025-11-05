--[[
    SISTEMA VOE - SCRIPT DE INICIALIZAÇÃO
    ====================================
    
    Este script facilita a configuração e inicialização
    de todo o sistema Voe de forma automática.
    
    CARACTERÍSTICAS:
    - Configuração automática
    - Verificação de dependências
    - Inicialização sequencial
    - Validação de sistema
    - Debug integrado
    
    INSTRUÇÕES DE USO:
    1. Configure o ADMIN_GROUP_ID abaixo
    2. Coloque este script em ServerScriptService
    3. Execute o jogo - tudo será configurado automaticamente
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- ========================================
-- CONFIGURAÇÕES PRINCIPAIS
-- ========================================
local ADMIN_GROUP_ID = 0 -- ⚠️ SUBSTITUA pelo ID real do seu grupo
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar voo

-- Configurações do sistema
local SYSTEM_CONFIG = {
    -- Sistema de voo
    flySpeed = 50,
    flyAcceleration = 100,
    flyDeceleration = 0.85,
    flyBoostSpeed = 100,
    
    -- Efeitos visuais
    effectsEnabled = true,
    soundEnabled = true,
    guiEnabled = true,
    
    -- Integração
    autoDetectPanels = true,
    createFallbackPanel = true,
    
    -- Debug
    debugMode = false,
    testMode = false
}

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local systemStatus = {
    initialized = false,
    flySystem = false,
    integration = false,
    testSystem = false,
    errors = {}
}

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================

-- Função para debug
local function debugPrint(message, level)
    level = level or "INFO"
    local prefix = "🚀 [Voe Starter]"
    
    if level == "ERROR" then
        prefix = "❌ [Voe Starter]"
    elseif level == "WARNING" then
        prefix = "⚠️ [Voe Starter]"
    elseif level == "SUCCESS" then
        prefix = "✅ [Voe Starter]"
    end
    
    print(prefix .. " " .. message)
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
-- SISTEMA DE VALIDAÇÃO
-- ========================================

-- Função para validar configurações
local function validateConfig()
    debugPrint("Validando configurações...")
    
    local errors = {}
    
    -- Verifica ID do grupo
    if ADMIN_GROUP_ID == 0 then
        table.insert(errors, "ADMIN_GROUP_ID não configurado! Configure o ID do seu grupo.")
    end
    
    -- Verifica ranks
    if #ADMIN_RANKS == 0 then
        table.insert(errors, "ADMIN_RANKS vazio! Configure pelo menos um rank.")
    end
    
    -- Verifica configurações do sistema
    if SYSTEM_CONFIG.flySpeed <= 0 then
        table.insert(errors, "flySpeed deve ser maior que 0")
    end
    
    if SYSTEM_CONFIG.flyAcceleration <= 0 then
        table.insert(errors, "flyAcceleration deve ser maior que 0")
    end
    
    if SYSTEM_CONFIG.flyDeceleration <= 0 or SYSTEM_CONFIG.flyDeceleration >= 1 then
        table.insert(errors, "flyDeceleration deve estar entre 0 e 1")
    end
    
    if #errors > 0 then
        for _, error in pairs(errors) do
            debugPrint(error, "ERROR")
        end
        return false
    end
    
    debugPrint("Configurações validadas com sucesso!", "SUCCESS")
    return true
end

-- ========================================
-- SISTEMA DE CARREGAMENTO DE SCRIPTS
-- ========================================

-- Função para carregar script do sistema de voo
local function loadFlySystem()
    debugPrint("Carregando sistema de voo...")
    
    local script = ServerScriptService:FindFirstChild("Voe_System_Enhanced")
    if not script then
        debugPrint("Script Voe_System_Enhanced não encontrado!", "ERROR")
        return false
    end
    
    -- Configura variáveis globais antes de executar
    _G.ADMIN_GROUP_ID = ADMIN_GROUP_ID
    _G.ADMIN_RANKS = ADMIN_RANKS
    _G.FLY_SPEED = SYSTEM_CONFIG.flySpeed
    _G.FLY_ACCELERATION = SYSTEM_CONFIG.flyAcceleration
    _G.FLY_DECELERATION = SYSTEM_CONFIG.flyDeceleration
    _G.FLY_BOOST_SPEED = SYSTEM_CONFIG.flyBoostSpeed
    _G.FLY_EFFECTS_ENABLED = SYSTEM_CONFIG.effectsEnabled
    _G.FLY_SOUND_ENABLED = SYSTEM_CONFIG.soundEnabled
    _G.FLY_GUI_ENABLED = SYSTEM_CONFIG.guiEnabled
    
    debugPrint("Sistema de voo carregado!", "SUCCESS")
    systemStatus.flySystem = true
    return true
end

-- Função para carregar script de integração
local function loadIntegrationSystem()
    debugPrint("Carregando sistema de integração...")
    
    local script = ServerScriptService:FindFirstChild("Voe_Integration_System")
    if not script then
        debugPrint("Script Voe_Integration_System não encontrado!", "ERROR")
        return false
    end
    
    -- Configura variáveis globais
    _G.ADMIN_GROUP_ID = ADMIN_GROUP_ID
    _G.ADMIN_RANKS = ADMIN_RANKS
    _G.AUTO_DETECT_PANELS = SYSTEM_CONFIG.autoDetectPanels
    _G.CREATE_FALLBACK_PANEL = SYSTEM_CONFIG.createFallbackPanel
    
    debugPrint("Sistema de integração carregado!", "SUCCESS")
    systemStatus.integration = true
    return true
end

-- Função para carregar script de testes
local function loadTestSystem()
    if not SYSTEM_CONFIG.testMode then
        debugPrint("Sistema de testes desabilitado")
        return true
    end
    
    debugPrint("Carregando sistema de testes...")
    
    local script = ServerScriptService:FindFirstChild("Voe_Test_System")
    if not script then
        debugPrint("Script Voe_Test_System não encontrado!", "WARNING")
        return false
    end
    
    -- Configura variáveis globais
    _G.ADMIN_GROUP_ID = ADMIN_GROUP_ID
    _G.ADMIN_RANKS = ADMIN_RANKS
    _G.DEBUG_MODE = SYSTEM_CONFIG.debugMode
    
    debugPrint("Sistema de testes carregado!", "SUCCESS")
    systemStatus.testSystem = true
    return true
end

-- ========================================
-- SISTEMA DE INICIALIZAÇÃO
-- ========================================

-- Função para inicializar sistema completo
local function initializeSystem()
    debugPrint("Inicializando Sistema Voe Completo...")
    
    -- Valida configurações
    if not validateConfig() then
        debugPrint("Falha na validação! Sistema não será inicializado.", "ERROR")
        return false
    end
    
    -- Carrega scripts na ordem correta
    local success = true
    
    -- 1. Sistema de voo
    if not loadFlySystem() then
        success = false
    end
    
    -- 2. Sistema de integração
    if not loadIntegrationSystem() then
        success = false
    end
    
    -- 3. Sistema de testes (opcional)
    if not loadTestSystem() then
        debugPrint("Sistema de testes não carregado (opcional)", "WARNING")
    end
    
    if success then
        systemStatus.initialized = true
        debugPrint("Sistema Voe inicializado com sucesso! 🎉", "SUCCESS")
        return true
    else
        debugPrint("Falha na inicialização do sistema!", "ERROR")
        return false
    end
end

-- ========================================
-- SISTEMA DE MONITORAMENTO
-- ========================================

-- Função para monitorar status do sistema
local function monitorSystem()
    if not systemStatus.initialized then return end
    
    -- Verifica se sistemas ainda estão funcionando
    local flySystemWorking = _G.VoeSystem ~= nil
    local integrationWorking = _G.VoeIntegration ~= nil
    local testSystemWorking = _G.VoeTest ~= nil or not SYSTEM_CONFIG.testMode
    
    -- Atualiza status
    systemStatus.flySystem = flySystemWorking
    systemStatus.integration = integrationWorking
    systemStatus.testSystem = testSystemWorking
    
    -- Verifica se há problemas
    if not flySystemWorking then
        debugPrint("Sistema de voo parou de funcionar!", "ERROR")
    end
    
    if not integrationWorking then
        debugPrint("Sistema de integração parou de funcionar!", "ERROR")
    end
end

-- ========================================
-- SISTEMA DE COMANDOS
-- ========================================

-- Função para processar comandos de chat
local function processCommand(player, message)
    if not isPlayerAdmin(player) then return end
    
    local command = message:lower()
    
    if command == "!voe_status" then
        debugPrint("=== STATUS DO SISTEMA VOE ===")
        debugPrint("Inicializado: " .. (systemStatus.initialized and "✅" or "❌"))
        debugPrint("Sistema de voo: " .. (systemStatus.flySystem and "✅" or "❌"))
        debugPrint("Integração: " .. (systemStatus.integration and "✅" or "❌"))
        debugPrint("Sistema de testes: " .. (systemStatus.testSystem and "✅" or "❌"))
        debugPrint("ID do grupo: " .. ADMIN_GROUP_ID)
        debugPrint("Ranks admin: " .. table.concat(ADMIN_RANKS, ", "))
        
    elseif command == "!voe_reload" then
        debugPrint("Recarregando sistema...")
        systemStatus.initialized = false
        wait(1)
        initializeSystem()
        
    elseif command == "!voe_config" then
        debugPrint("=== CONFIGURAÇÕES ATUAIS ===")
        debugPrint("Velocidade: " .. SYSTEM_CONFIG.flySpeed)
        debugPrint("Aceleração: " .. SYSTEM_CONFIG.flyAcceleration)
        debugPrint("Desaceleração: " .. SYSTEM_CONFIG.flyDeceleration)
        debugPrint("Boost: " .. SYSTEM_CONFIG.flyBoostSpeed)
        debugPrint("Efeitos: " .. (SYSTEM_CONFIG.effectsEnabled and "✅" or "❌"))
        debugPrint("Som: " .. (SYSTEM_CONFIG.soundEnabled and "✅" or "❌"))
        debugPrint("GUI: " .. (SYSTEM_CONFIG.guiEnabled and "✅" or "❌"))
        debugPrint("Debug: " .. (SYSTEM_CONFIG.debugMode and "✅" or "❌"))
        debugPrint("Testes: " .. (SYSTEM_CONFIG.testMode and "✅" or "❌"))
        
    elseif command == "!voe_help" then
        debugPrint("=== COMANDOS DISPONÍVEIS ===")
        debugPrint("!voe_status - Status do sistema")
        debugPrint("!voe_reload - Recarregar sistema")
        debugPrint("!voe_config - Configurações atuais")
        debugPrint("!voe_help - Esta ajuda")
        
        if SYSTEM_CONFIG.testMode then
            debugPrint("!voe_test - Executar testes")
            debugPrint("!voe_debug - Ativar/deativar debug")
        end
    end
end

-- ========================================
-- SISTEMA DE INTERFACE
-- ========================================

-- Função para criar GUI de status
local function createStatusGUI(player)
    if not isPlayerAdmin(player) then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "VoeSystemStatus"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 150)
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
    title.Text = "🚁 SISTEMA VOE"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    local statusText = Instance.new("TextLabel")
    statusText.Size = UDim2.new(1, -10, 0, 100)
    statusText.Position = UDim2.new(0, 5, 0, 40)
    statusText.BackgroundTransparency = 1
    statusText.Text = "Carregando..."
    statusText.TextColor3 = Color3.new(1, 1, 1)
    statusText.TextScaled = true
    statusText.Font = Enum.Font.SourceSans
    statusText.TextWrapped = true
    statusText.Parent = frame
    
    -- Atualiza status periodicamente
    spawn(function()
        while gui.Parent do
            local status = "Sistema: " .. (systemStatus.initialized and "✅" or "❌") .. "\n"
            status = status .. "Voo: " .. (systemStatus.flySystem and "✅" or "❌") .. "\n"
            status = status .. "Integração: " .. (systemStatus.integration and "✅" or "❌") .. "\n"
            status = status .. "Testes: " .. (systemStatus.testSystem and "✅" or "❌")
            
            statusText.Text = status
            wait(1)
        end
    end)
    
    -- Remove após 10 segundos
    game:GetService("Debris"):AddItem(gui, 10)
end

-- ========================================
-- EVENTOS
-- ========================================

-- Comandos de chat
Players.PlayerAdded:Connect(function(player)
    player.Chatted:Connect(function(message)
        processCommand(player, message)
    end)
    
    -- Mostra GUI de status para admins
    if isPlayerAdmin(player) then
        spawn(function()
            wait(2) -- Aguarda character spawnar
            createStatusGUI(player)
        end)
    end
end)

-- Monitoramento do sistema
game:GetService("RunService").Heartbeat:Connect(function()
    monitorSystem()
end)

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

-- Inicializa o sistema
spawn(function()
    wait(1) -- Aguarda outros scripts carregarem
    initializeSystem()
end)

-- ========================================
-- EXPOSIÇÃO DE FUNÇÕES
-- ========================================

-- Torna funções disponíveis globalmente
_G.VoeStarter = {
    initialize = initializeSystem,
    status = function() return systemStatus end,
    config = function() return SYSTEM_CONFIG end,
    reload = function()
        systemStatus.initialized = false
        wait(1)
        return initializeSystem()
    end
}

debugPrint("Sistema Voe Starter carregado! 🚀")
debugPrint("Configure o ADMIN_GROUP_ID e execute o jogo!")
debugPrint("Use !voe_help para ver comandos disponíveis")


