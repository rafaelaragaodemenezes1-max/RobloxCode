--[[
    BOSS FIGHT - HELPER DE TESTES
    ============================
    
    Script para facilitar testes e debug do sistema de Boss Fight:
    - Criação automática de partes necessárias
    - Sistema de teste automatizado
    - Monitoramento de performance
    - Relatórios de teste
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Execute os comandos de teste
    3. Monitore os resultados
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- ===== SISTEMA DE TESTES =====
local TestHelper = {}

-- Configurações de teste
local TEST_CONFIG = {
    AUTO_CREATE_PARTS = true,
    MONITOR_PERFORMANCE = true,
    SHOW_TEST_UI = true,
    LOG_LEVEL = "ALL" -- ALL, INFO, WARNING, ERROR
}

-- Variáveis de monitoramento
local performanceData = {
    fps = 0,
    memory = 0,
    particles = 0,
    connections = 0
}

-- ===== FUNÇÕES DE CRIAÇÃO AUTOMÁTICA =====
function TestHelper.createTestParts()
    print("🔧 Creating test parts...")
    
    -- Cria BossArena
    local arena = workspace:FindFirstChild("BossArena")
    if not arena then
        arena = Instance.new("Part")
        arena.Name = "BossArena"
        arena.Size = Vector3.new(50, 1, 50)
        arena.Position = Vector3.new(0, 0, 0)
        arena.Material = Enum.Material.Grass
        arena.Color = Color3.fromRGB(0, 255, 0)
        arena.Anchored = true
        arena.CanCollide = true
        arena.Parent = workspace
        print("✅ BossArena created")
    else
        print("ℹ️ BossArena already exists")
    end
    
    -- Cria BossSpawn dentro da arena
    local bossSpawn = arena:FindFirstChild("BossSpawn")
    if not bossSpawn then
        bossSpawn = Instance.new("Part")
        bossSpawn.Name = "BossSpawn"
        bossSpawn.Size = Vector3.new(4, 1, 4)
        bossSpawn.Position = arena.Position + Vector3.new(0, 1, 0)
        bossSpawn.Material = Enum.Material.Neon
        bossSpawn.Color = Color3.fromRGB(255, 0, 0)
        bossSpawn.Anchored = true
        bossSpawn.CanCollide = false
        bossSpawn.Parent = arena
        print("✅ BossSpawn created")
    else
        print("ℹ️ BossSpawn already exists")
    end
    
    -- Cria ArenaEntrance
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if not entrance then
        entrance = Instance.new("Part")
        entrance.Name = "ArenaEntrance"
        entrance.Size = Vector3.new(6, 1, 6)
        entrance.Position = arena.Position + Vector3.new(0, 1, -30)
        entrance.Material = Enum.Material.Neon
        entrance.Color = Color3.fromRGB(0, 255, 255)
        entrance.Anchored = true
        entrance.CanCollide = true
        entrance.Parent = workspace
        print("✅ ArenaEntrance created")
    else
        print("ℹ️ ArenaEntrance already exists")
    end
    
    print("🎉 All test parts created successfully!")
end

-- ===== SISTEMA DE MONITORAMENTO =====
function TestHelper.startPerformanceMonitoring()
    if not TEST_CONFIG.MONITOR_PERFORMANCE then return end
    
    print("📊 Starting performance monitoring...")
    
    local connection
    connection = RunService.Heartbeat:Connect(function()
        -- Monitora FPS
        performanceData.fps = math.floor(1 / RunService.Heartbeat:Wait())
        
        -- Monitora memória
        performanceData.memory = collectgarbage("count")
        
        -- Monitora partículas
        local particleCount = 0
        for _, obj in pairs(workspace:GetChildren()) do
            if obj.Name == "BossParticle" then
                particleCount = particleCount + 1
            end
        end
        performanceData.particles = particleCount
        
        -- Monitora conexões
        performanceData.connections = #getconnections(RunService.Heartbeat)
    end)
    
    print("✅ Performance monitoring started")
end

-- ===== SISTEMA DE UI DE TESTE =====
function TestHelper.createTestUI(player)
    if not TEST_CONFIG.SHOW_TEST_UI then return end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "TestHelperUI"
    gui.Parent = player:WaitForChild("PlayerGui")
    
    -- Frame principal
    local frame = Instance.new("Frame")
    frame.Name = "TestFrame"
    frame.Size = UDim2.new(0, 300, 0, 200)
    frame.Position = UDim2.new(1, -320, 0, 20)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "🧪 TEST HELPER"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame
    
    -- FPS
    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Name = "FPSLabel"
    fpsLabel.Size = UDim2.new(1, -10, 0, 25)
    fpsLabel.Position = UDim2.new(0, 5, 0, 35)
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.Text = "FPS: --"
    fpsLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    fpsLabel.TextScaled = true
    fpsLabel.Font = Enum.Font.SourceSans
    fpsLabel.Parent = frame
    
    -- Memória
    local memoryLabel = Instance.new("TextLabel")
    memoryLabel.Name = "MemoryLabel"
    memoryLabel.Size = UDim2.new(1, -10, 0, 25)
    memoryLabel.Position = UDim2.new(0, 5, 0, 65)
    memoryLabel.BackgroundTransparency = 1
    memoryLabel.Text = "Memory: -- KB"
    memoryLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
    memoryLabel.TextScaled = true
    memoryLabel.Font = Enum.Font.SourceSans
    memoryLabel.Parent = frame
    
    -- Partículas
    local particleLabel = Instance.new("TextLabel")
    particleLabel.Name = "ParticleLabel"
    particleLabel.Size = UDim2.new(1, -10, 0, 25)
    particleLabel.Position = UDim2.new(0, 5, 0, 95)
    particleLabel.BackgroundTransparency = 1
    particleLabel.Text = "Particles: --"
    particleLabel.TextColor3 = Color3.fromRGB(255, 100, 255)
    particleLabel.TextScaled = true
    particleLabel.Font = Enum.Font.SourceSans
    particleLabel.Parent = frame
    
    -- Status
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "StatusLabel"
    statusLabel.Size = UDim2.new(1, -10, 0, 25)
    statusLabel.Position = UDim2.new(0, 5, 0, 125)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Status: Ready"
    statusLabel.TextColor3 = Color3.fromRGB(100, 100, 255)
    statusLabel.TextScaled = true
    statusLabel.Font = Enum.Font.SourceSans
    statusLabel.Parent = frame
    
    -- Botões de teste
    local testButton = Instance.new("TextButton")
    testButton.Name = "TestButton"
    testButton.Size = UDim2.new(0.45, 0, 0, 30)
    testButton.Position = UDim2.new(0, 5, 0, 160)
    testButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    testButton.BorderSizePixel = 0
    testButton.Text = "Run Test"
    testButton.TextColor3 = Color3.new(1, 1, 1)
    testButton.TextScaled = true
    testButton.Font = Enum.Font.SourceSansBold
    testButton.Parent = frame
    
    local corner2 = Instance.new("UICorner")
    corner2.CornerRadius = UDim.new(0, 5)
    corner2.Parent = testButton
    
    local clearButton = Instance.new("TextButton")
    clearButton.Name = "ClearButton"
    clearButton.Size = UDim2.new(0.45, 0, 0, 30)
    clearButton.Position = UDim2.new(0.55, 0, 0, 160)
    clearButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    clearButton.BorderSizePixel = 0
    clearButton.Text = "Clear"
    clearButton.TextColor3 = Color3.new(1, 1, 1)
    clearButton.TextScaled = true
    clearButton.Font = Enum.Font.SourceSansBold
    clearButton.Parent = frame
    
    local corner3 = Instance.new("UICorner")
    corner3.CornerRadius = UDim.new(0, 5)
    corner3.Parent = clearButton
    
    -- Conecta botões
    testButton.MouseButton1Click:Connect(function()
        TestHelper.runAutomatedTest()
    end)
    
    clearButton.MouseButton1Click:Connect(function()
        TestHelper.clearTestData()
    end)
    
    print("✅ Test UI created for " .. player.Name)
end

-- ===== SISTEMA DE TESTE AUTOMATIZADO =====
function TestHelper.runAutomatedTest()
    print("🧪 Running automated test...")
    
    local testResults = {
        partsCreated = false,
        bossSpawned = false,
        cameraWorking = false,
        uiWorking = false,
        performance = false
    }
    
    -- Teste 1: Verifica se as partes existem
    local arena = workspace:FindFirstChild("BossArena")
    local bossSpawn = arena and arena:FindFirstChild("BossSpawn")
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    
    if arena and bossSpawn and entrance then
        testResults.partsCreated = true
        print("✅ Test 1: Parts exist")
    else
        print("❌ Test 1: Parts missing")
    end
    
    -- Teste 2: Verifica se o boss pode ser criado
    if testResults.partsCreated then
        local boss = workspace:FindFirstChild("EpicBoss")
        if boss then
            testResults.bossSpawned = true
            print("✅ Test 2: Boss exists")
        else
            print("❌ Test 2: Boss not found")
        end
    end
    
    -- Teste 3: Verifica se a câmera está funcionando
    local camera = workspace.CurrentCamera
    if camera and camera.CFrame then
        testResults.cameraWorking = true
        print("✅ Test 3: Camera working")
    else
        print("❌ Test 3: Camera not working")
    end
    
    -- Teste 4: Verifica se a UI está funcionando
    for _, player in pairs(Players:GetPlayers()) do
        local gui = player.PlayerGui:FindFirstChild("BossFightUI")
        if gui then
            testResults.uiWorking = true
            print("✅ Test 4: UI working")
            break
        end
    end
    
    if not testResults.uiWorking then
        print("❌ Test 4: UI not working")
    end
    
    -- Teste 5: Verifica performance
    if performanceData.fps > 30 then
        testResults.performance = true
        print("✅ Test 5: Performance good")
    else
        print("❌ Test 5: Performance poor")
    end
    
    -- Atualiza UI de teste
    TestHelper.updateTestUI(testResults)
    
    -- Relatório final
    local passedTests = 0
    for _, result in pairs(testResults) do
        if result then passedTests = passedTests + 1 end
    end
    
    print("📊 Test Results: " .. passedTests .. "/5 tests passed")
    
    if passedTests == 5 then
        print("🎉 All tests passed! System is working correctly.")
    else
        print("⚠️ Some tests failed. Check the issues above.")
    end
end

-- ===== FUNÇÕES AUXILIARES =====
function TestHelper.updateTestUI(results)
    for _, player in pairs(Players:GetPlayers()) do
        local gui = player.PlayerGui:FindFirstChild("TestHelperUI")
        if gui then
            local frame = gui.TestFrame
            local statusLabel = frame.StatusLabel
            
            local passedTests = 0
            for _, result in pairs(results) do
                if result then passedTests = passedTests + 1 end
            end
            
            statusLabel.Text = "Status: " .. passedTests .. "/5 tests passed"
            
            if passedTests == 5 then
                statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
            else
                statusLabel.TextColor3 = Color3.fromRGB(255, 100, 0)
            end
        end
    end
end

function TestHelper.clearTestData()
    print("🧹 Clearing test data...")
    
    -- Remove boss
    local boss = workspace:FindFirstChild("EpicBoss")
    if boss then boss:Destroy() end
    
    -- Remove partículas
    for _, obj in pairs(workspace:GetChildren()) do
        if obj.Name == "BossParticle" then
            obj:Destroy()
        end
    end
    
    -- Remove UI do boss
    for _, player in pairs(Players:GetPlayers()) do
        local gui = player.PlayerGui:FindFirstChild("BossFightUI")
        if gui then gui:Destroy() end
    end
    
    print("✅ Test data cleared")
end

function TestHelper.updatePerformanceUI()
    for _, player in pairs(Players:GetPlayers()) do
        local gui = player.PlayerGui:FindFirstChild("TestHelperUI")
        if gui then
            local frame = gui.TestFrame
            local fpsLabel = frame.FPSLabel
            local memoryLabel = frame.MemoryLabel
            local particleLabel = frame.ParticleLabel
            
            fpsLabel.Text = "FPS: " .. performanceData.fps
            memoryLabel.Text = "Memory: " .. math.floor(performanceData.memory) .. " KB"
            particleLabel.Text = "Particles: " .. performanceData.particles
        end
    end
end

-- ===== COMANDOS DE TESTE =====
function TestHelper.printCommands()
    print("🎮 TEST HELPER COMMANDS:")
    print("TestHelper.createTestParts() - Create necessary parts")
    print("TestHelper.runAutomatedTest() - Run all tests")
    print("TestHelper.clearTestData() - Clear test data")
    print("TestHelper.startPerformanceMonitoring() - Start monitoring")
    print("TestHelper.printCommands() - Show this help")
end

-- ===== INICIALIZAÇÃO =====
local function initializeTestHelper()
    print("🧪 Initializing Test Helper...")
    
    if TEST_CONFIG.AUTO_CREATE_PARTS then
        TestHelper.createTestParts()
    end
    
    TestHelper.startPerformanceMonitoring()
    
    -- Cria UI para jogadores existentes
    for _, player in pairs(Players:GetPlayers()) do
        TestHelper.createTestUI(player)
    end
    
    -- Cria UI para novos jogadores
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            wait(2) -- Espera o character carregar
            TestHelper.createTestUI(player)
        end)
    end)
    
    -- Atualiza UI de performance
    local connection
    connection = RunService.Heartbeat:Connect(function()
        TestHelper.updatePerformanceUI()
    end)
    
    TestHelper.printCommands()
    print("✅ Test Helper initialized successfully!")
end

-- ===== INICIALIZAÇÃO =====
initializeTestHelper()

-- ===== EXPOSIÇÃO GLOBAL =====
_G.TestHelper = TestHelper

print("🎉 Boss Fight Test Helper loaded successfully!")
print("Type 'TestHelper.printCommands()' in the console for help")




