--[[
    SISTEMA DE TESTES E DEBUG VOE
    ============================
    
    Este script fornece ferramentas completas para testar
    e debugar o sistema de voo Voe.
    
    CARACTERÍSTICAS:
    - Testes automáticos de funcionalidade
    - Debug em tempo real
    - Relatórios de status
    - Testes de performance
    - Validação de integração
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Execute após os outros sistemas Voe
    3. Use comandos de chat para controlar
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- ========================================
-- CONFIGURAÇÕES
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar

-- Configurações de teste
local TEST_COMMANDS = {
    "!voe_test",      -- Executa todos os testes
    "!voe_debug",     -- Ativa/desativa debug
    "!voe_status",    -- Mostra status do sistema
    "!voe_perf",      -- Teste de performance
    "!voe_integration", -- Testa integração
    "!voe_help"       -- Mostra ajuda
}

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local debugMode = false
local testResults = {}
local performanceData = {}
local testGUI = nil

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================

-- Função para debug
local function debugPrint(message, level)
    level = level or "INFO"
    local prefix = "🧪 [Voe Test]"
    
    if level == "ERROR" then
        prefix = "❌ [Voe Test]"
    elseif level == "WARNING" then
        prefix = "⚠️ [Voe Test]"
    elseif level == "SUCCESS" then
        prefix = "✅ [Voe Test]"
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
-- SISTEMA DE TESTES AUTOMÁTICOS
-- ========================================

-- Função para testar sistema de voo
local function testFlySystem()
    debugPrint("Testando sistema de voo...")
    
    local results = {
        name = "Sistema de Voo",
        tests = {},
        passed = 0,
        failed = 0
    }
    
    -- Teste 1: Verificar se sistema Voe existe
    local test1 = {
        name = "Sistema Voe disponível",
        passed = _G.VoeSystem ~= nil,
        message = _G.VoeSystem and "Sistema Voe encontrado" or "Sistema Voe não encontrado"
    }
    table.insert(results.tests, test1)
    
    if test1.passed then
        results.passed = results.passed + 1
    else
        results.failed = results.failed + 1
    end
    
    -- Teste 2: Verificar funções principais
    local test2 = {
        name = "Funções principais disponíveis",
        passed = false,
        message = "Funções não encontradas"
    }
    
    if _G.VoeSystem then
        local hasEnable = type(_G.VoeSystem.enable) == "function"
        local hasDisable = type(_G.VoeSystem.disable) == "function"
        local hasToggle = type(_G.VoeSystem.toggle) == "function"
        local hasIsEnabled = type(_G.VoeSystem.isEnabled) == "function"
        
        test2.passed = hasEnable and hasDisable and hasToggle and hasIsEnabled
        test2.message = test2.passed and "Todas as funções encontradas" or "Algumas funções estão faltando"
    end
    
    table.insert(results.tests, test2)
    
    if test2.passed then
        results.passed = results.passed + 1
    else
        results.failed = results.failed + 1
    end
    
    -- Teste 3: Verificar integração
    local test3 = {
        name = "Sistema de integração disponível",
        passed = _G.VoeIntegration ~= nil,
        message = _G.VoeIntegration and "Integração encontrada" or "Integração não encontrada"
    }
    table.insert(results.tests, test3)
    
    if test3.passed then
        results.passed = results.passed + 1
    else
        results.failed = results.failed + 1
    end
    
    debugPrint("Teste do sistema de voo concluído: " .. results.passed .. " passou, " .. results.failed .. " falhou")
    return results
end

-- Função para testar performance
local function testPerformance()
    debugPrint("Testando performance do sistema...")
    
    local results = {
        name = "Teste de Performance",
        tests = {},
        passed = 0,
        failed = 0
    }
    
    -- Teste 1: Tempo de resposta do sistema
    local startTime = tick()
    local test1 = {
        name = "Tempo de resposta",
        passed = false,
        message = "Tempo não medido"
    }
    
    if _G.VoeSystem then
        local testPlayer = Players:GetPlayers()[1]
        if testPlayer then
            local flyEnabled = _G.VoeSystem.isEnabled(testPlayer)
            local responseTime = tick() - startTime
            
            test1.passed = responseTime < 0.1 -- Menos de 100ms
            test1.message = "Tempo de resposta: " .. math.floor(responseTime * 1000) .. "ms"
        end
    end
    
    table.insert(results.tests, test1)
    
    if test1.passed then
        results.passed = results.passed + 1
    else
        results.failed = results.failed + 1
    end
    
    -- Teste 2: Uso de memória
    local test2 = {
        name = "Uso de memória",
        passed = true,
        message = "Memória OK"
    }
    
    local memoryUsage = collectgarbage("count")
    if memoryUsage > 1000 then -- Mais de 1MB
        test2.passed = false
        test2.message = "Uso de memória alto: " .. math.floor(memoryUsage) .. "KB"
    else
        test2.message = "Uso de memória: " .. math.floor(memoryUsage) .. "KB"
    end
    
    table.insert(results.tests, test2)
    
    if test2.passed then
        results.passed = results.passed + 1
    else
        results.failed = results.failed + 1
    end
    
    debugPrint("Teste de performance concluído: " .. results.passed .. " passou, " .. results.failed .. " falhou")
    return results
end

-- Função para testar integração
local function testIntegration()
    debugPrint("Testando integração com painéis admin...")
    
    local results = {
        name = "Teste de Integração",
        tests = {},
        passed = 0,
        failed = 0
    }
    
    -- Teste 1: Verificar se integração está completa
    local test1 = {
        name = "Integração completa",
        passed = false,
        message = "Integração não completa"
    }
    
    if _G.VoeIntegration then
        test1.passed = _G.VoeIntegration.isComplete()
        test1.message = test1.passed and "Integração completa" or "Integração em andamento"
    end
    
    table.insert(results.tests, test1)
    
    if test1.passed then
        results.passed = results.passed + 1
    else
        results.failed = results.failed + 1
    end
    
    -- Teste 2: Verificar painéis admin
    local test2 = {
        name = "Painéis admin encontrados",
        passed = false,
        message = "Nenhum painel encontrado"
    }
    
    local adminPanels = {
        workspace:FindFirstChild("AdminPanel"),
        workspace:FindFirstChild("AdminGui"),
        workspace:FindFirstChild("AdminGUI")
    }
    
    local foundPanels = 0
    for _, panel in pairs(adminPanels) do
        if panel then
            foundPanels = foundPanels + 1
        end
    end
    
    test2.passed = foundPanels > 0
    test2.message = foundPanels .. " painéis admin encontrados"
    
    table.insert(results.tests, test2)
    
    if test2.passed then
        results.passed = results.passed + 1
    else
        results.failed = results.failed + 1
    end
    
    debugPrint("Teste de integração concluído: " .. results.passed .. " passou, " .. results.failed .. " falhou")
    return results
end

-- ========================================
-- SISTEMA DE RELATÓRIOS
-- ========================================

-- Função para gerar relatório completo
local function generateReport()
    debugPrint("Gerando relatório completo...")
    
    local report = {
        timestamp = os.date("%Y-%m-%d %H:%M:%S"),
        tests = {}
    }
    
    -- Executa todos os testes
    table.insert(report.tests, testFlySystem())
    table.insert(report.tests, testPerformance())
    table.insert(report.tests, testIntegration())
    
    -- Calcula estatísticas gerais
    local totalPassed = 0
    local totalFailed = 0
    
    for _, testGroup in pairs(report.tests) do
        totalPassed = totalPassed + testGroup.passed
        totalFailed = totalFailed + testGroup.failed
    end
    
    report.summary = {
        totalTests = totalPassed + totalFailed,
        passed = totalPassed,
        failed = totalFailed,
        successRate = math.floor((totalPassed / (totalPassed + totalFailed)) * 100)
    }
    
    return report
end

-- Função para exibir relatório
local function displayReport(player, report)
    if not player or not player.Character then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "VoeTestReport"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 500, 0, 400)
    frame.Position = UDim2.new(0.5, -250, 0.5, -200)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 40)
    title.Position = UDim2.new(0, 10, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "🧪 RELATÓRIO DE TESTES VOE"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    -- Resumo
    local summary = Instance.new("TextLabel")
    summary.Size = UDim2.new(1, -20, 0, 60)
    summary.Position = UDim2.new(0, 10, 0, 60)
    summary.BackgroundTransparency = 1
    summary.Text = string.format(
        "📊 RESUMO:\n" ..
        "Total: %d | Passou: %d | Falhou: %d\n" ..
        "Taxa de sucesso: %d%%",
        report.summary.totalTests,
        report.summary.passed,
        report.summary.failed,
        report.summary.successRate
    )
    summary.TextColor3 = Color3.new(1, 1, 1)
    summary.TextScaled = true
    summary.Font = Enum.Font.SourceSans
    summary.Parent = frame
    
    -- Detalhes dos testes
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -20, 0, 250)
    scrollFrame.Position = UDim2.new(0, 10, 0, 130)
    scrollFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 8
    scrollFrame.Parent = frame
    
    local scrollCorner = Instance.new("UICorner")
    scrollCorner.CornerRadius = UDim.new(0, 5)
    scrollCorner.Parent = scrollFrame
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 5)
    listLayout.Parent = scrollFrame
    
    -- Adiciona detalhes de cada teste
    for i, testGroup in pairs(report.tests) do
        local testFrame = Instance.new("Frame")
        testFrame.Size = UDim2.new(1, -10, 0, 80)
        testFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        testFrame.BorderSizePixel = 0
        testFrame.Parent = scrollFrame
        
        local testCorner = Instance.new("UICorner")
        testCorner.CornerRadius = UDim.new(0, 5)
        testCorner.Parent = testFrame
        
        local testTitle = Instance.new("TextLabel")
        testTitle.Size = UDim2.new(1, -10, 0, 25)
        testTitle.Position = UDim2.new(0, 5, 0, 5)
        testTitle.BackgroundTransparency = 1
        testTitle.Text = testGroup.name .. " (" .. testGroup.passed .. "/" .. (testGroup.passed + testGroup.failed) .. ")"
        testTitle.TextColor3 = Color3.new(1, 1, 1)
        testTitle.TextScaled = true
        testTitle.Font = Enum.Font.SourceSansBold
        testTitle.Parent = testFrame
        
        local testDetails = Instance.new("TextLabel")
        testDetails.Size = UDim2.new(1, -10, 0, 50)
        testDetails.Position = UDim2.new(0, 5, 0, 30)
        testDetails.BackgroundTransparency = 1
        testDetails.Text = ""
        testDetails.TextColor3 = Color3.new(0.8, 0.8, 0.8)
        testDetails.TextScaled = true
        testDetails.Font = Enum.Font.SourceSans
        testDetails.TextWrapped = true
        testDetails.Parent = testFrame
        
        -- Adiciona detalhes de cada teste individual
        for j, test in pairs(testGroup.tests) do
            local status = test.passed and "✅" or "❌"
            testDetails.Text = testDetails.Text .. status .. " " .. test.name .. ": " .. test.message .. "\n"
        end
    end
    
    -- Botão de fechar
    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(0, 100, 0, 30)
    closeButton.Position = UDim2.new(0.5, -50, 1, -40)
    closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeButton.Text = "Fechar"
    closeButton.TextColor3 = Color3.new(1, 1, 1)
    closeButton.TextScaled = true
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.Parent = frame
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 5)
    closeCorner.Parent = closeButton
    
    closeButton.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
    
    -- Remove automaticamente após 30 segundos
    game:GetService("Debris"):AddItem(gui, 30)
end

-- ========================================
-- SISTEMA DE COMANDOS DE CHAT
-- ========================================

-- Função para processar comandos
local function processCommand(player, message)
    if not isPlayerAdmin(player) then return end
    
    local command = message:lower()
    
    if command == "!voe_test" then
        debugPrint("Executando todos os testes...")
        local report = generateReport()
        displayReport(player, report)
        
    elseif command == "!voe_debug" then
        debugMode = not debugMode
        debugPrint("Modo debug " .. (debugMode and "ativado" or "desativado"))
        
    elseif command == "!voe_status" then
        debugPrint("Status do sistema:")
        debugPrint("- Sistema Voe: " .. (_G.VoeSystem and "✅" or "❌"))
        debugPrint("- Integração: " .. (_G.VoeIntegration and "✅" or "❌"))
        debugPrint("- Modo debug: " .. (debugMode and "✅" or "❌"))
        
    elseif command == "!voe_perf" then
        debugPrint("Testando performance...")
        local perfResults = testPerformance()
        debugPrint("Performance: " .. perfResults.passed .. "/" .. (perfResults.passed + perfResults.failed) .. " testes passaram")
        
    elseif command == "!voe_integration" then
        debugPrint("Testando integração...")
        local intResults = testIntegration()
        debugPrint("Integração: " .. intResults.passed .. "/" .. (intResults.passed + intResults.failed) .. " testes passaram")
        
    elseif command == "!voe_help" then
        debugPrint("Comandos disponíveis:")
        for _, cmd in pairs(TEST_COMMANDS) do
            debugPrint("- " .. cmd)
        end
    end
end

-- ========================================
-- SISTEMA DE MONITORAMENTO EM TEMPO REAL
-- ========================================

-- Função para monitorar sistema
local function monitorSystem()
    if not debugMode then return end
    
    local players = Players:GetPlayers()
    local flyingPlayers = 0
    
    for _, player in pairs(players) do
        if _G.VoeSystem and _G.VoeSystem.isEnabled(player) then
            flyingPlayers = flyingPlayers + 1
        end
    end
    
    debugPrint("Monitor: " .. flyingPlayers .. " jogadores voando, " .. #players .. " jogadores online")
end

-- ========================================
-- EVENTOS
-- ========================================

-- Comandos de chat
Players.PlayerAdded:Connect(function(player)
    player.Chatted:Connect(function(message)
        processCommand(player, message)
    end)
end)

-- Monitoramento em tempo real
RunService.Heartbeat:Connect(function()
    if debugMode then
        monitorSystem()
    end
end)

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

debugPrint("Sistema de Testes Voe carregado! 🧪")
debugPrint("Use !voe_help para ver comandos disponíveis")

-- ========================================
-- EXPOSIÇÃO DE FUNÇÕES
-- ========================================

-- Torna funções disponíveis globalmente
_G.VoeTest = {
    runTests = generateReport,
    testFly = testFlySystem,
    testPerformance = testPerformance,
    testIntegration = testIntegration,
    setDebugMode = function(enabled) debugMode = enabled end,
    isDebugMode = function() return debugMode end
}


