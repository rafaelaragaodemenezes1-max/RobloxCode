--[[
    BOSS FIGHT - SCRIPT DE DEBUG
    ===========================
    
    Script para debugar problemas no sistema de Boss Fight:
    - Verifica se as partes existem
    - Testa o sistema de entrada
    - Verifica se o boss está funcionando
    - Mostra informações de debug
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Execute os comandos de debug
    3. Verifique os problemas
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- ===== SISTEMA DE DEBUG =====
local Debug = {}

function Debug.log(message, level)
    local prefix = ""
    if level == "ERROR" then
        prefix = "❌ [ERROR] "
    elseif level == "WARNING" then
        prefix = "⚠️ [WARNING] "
    elseif level == "INFO" then
        prefix = "ℹ️ [INFO] "
    else
        prefix = "🔍 [DEBUG] "
    end
    
    print(prefix .. message)
end

-- ===== FUNÇÕES DE DEBUG =====
function Debug.checkParts()
    Debug.log("=== VERIFICANDO PARTES NECESSÁRIAS ===", "INFO")
    
    -- Verifica BossArena
    local arena = workspace:FindFirstChild("BossArena")
    if arena then
        Debug.log("✅ BossArena encontrada!", "INFO")
        Debug.log("   Posição: " .. tostring(arena.Position), "DEBUG")
        Debug.log("   Tamanho: " .. tostring(arena.Size), "DEBUG")
        
        -- Verifica BossSpawn dentro da arena
        local bossSpawn = arena:FindFirstChild("BossSpawn")
        if bossSpawn then
            Debug.log("✅ BossSpawn encontrada dentro da BossArena!", "INFO")
            Debug.log("   Posição: " .. tostring(bossSpawn.Position), "DEBUG")
        else
            Debug.log("❌ BossSpawn NÃO encontrada dentro da BossArena!", "ERROR")
            Debug.log("   Crie uma parte chamada 'BossSpawn' dentro da BossArena", "WARNING")
        end
    else
        Debug.log("❌ BossArena NÃO encontrada!", "ERROR")
        Debug.log("   Crie uma parte chamada 'BossArena' no workspace", "WARNING")
    end
    
    -- Verifica ArenaEntrance
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if entrance then
        Debug.log("✅ ArenaEntrance encontrada!", "INFO")
        Debug.log("   Posição: " .. tostring(entrance.Position), "DEBUG")
        
        -- Verifica ProximityPrompt
        local prompt = entrance:FindFirstChild("ProximityPrompt")
        if prompt then
            Debug.log("✅ ProximityPrompt encontrado!", "INFO")
            Debug.log("   Texto: " .. prompt.ActionText, "DEBUG")
        else
            Debug.log("❌ ProximityPrompt NÃO encontrado!", "ERROR")
        end
    else
        Debug.log("❌ ArenaEntrance NÃO encontrada!", "ERROR")
        Debug.log("   Crie uma parte chamada 'ArenaEntrance' no workspace", "WARNING")
    end
    
    Debug.log("=== FIM DA VERIFICAÇÃO ===", "INFO")
end

function Debug.checkBoss()
    Debug.log("=== VERIFICANDO BOSS ===", "INFO")
    
    local boss = workspace:FindFirstChild("EpicBoss")
    if boss then
        Debug.log("✅ EpicBoss encontrado!", "INFO")
        Debug.log("   Posição: " .. tostring(boss.Position), "DEBUG")
        
        -- Verifica Humanoid
        local humanoid = boss:FindFirstChild("Humanoid")
        if humanoid then
            Debug.log("✅ Humanoid encontrado!", "INFO")
            Debug.log("   Vida: " .. humanoid.Health .. "/" .. humanoid.MaxHealth, "DEBUG")
            Debug.log("   Velocidade: " .. humanoid.WalkSpeed, "DEBUG")
        else
            Debug.log("❌ Humanoid NÃO encontrado!", "ERROR")
        end
        
        -- Verifica RootPart
        local rootPart = boss:FindFirstChild("HumanoidRootPart")
        if rootPart then
            Debug.log("✅ HumanoidRootPart encontrado!", "INFO")
            Debug.log("   Posição: " .. tostring(rootPart.Position), "DEBUG")
        else
            Debug.log("❌ HumanoidRootPart NÃO encontrado!", "ERROR")
        end
        
        -- Verifica partes do Rig
        local parts = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}
        for _, partName in pairs(parts) do
            local part = boss:FindFirstChild(partName)
            if part then
                Debug.log("✅ " .. partName .. " encontrado!", "DEBUG")
            else
                Debug.log("❌ " .. partName .. " NÃO encontrado!", "WARNING")
            end
        end
        
    else
        Debug.log("❌ EpicBoss NÃO encontrado!", "ERROR")
        Debug.log("   O boss não foi criado ainda", "INFO")
    end
    
    Debug.log("=== FIM DA VERIFICAÇÃO DO BOSS ===", "INFO")
end

function Debug.checkPlayers()
    Debug.log("=== VERIFICANDO JOGADORES ===", "INFO")
    
    local players = Players:GetPlayers()
    Debug.log("Jogadores conectados: " .. #players, "INFO")
    
    for _, player in pairs(players) do
        Debug.log("Jogador: " .. player.Name, "DEBUG")
        
        if player.Character then
            Debug.log("  ✅ Character encontrado", "DEBUG")
            
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart then
                Debug.log("  ✅ HumanoidRootPart encontrado", "DEBUG")
                Debug.log("  Posição: " .. tostring(humanoidRootPart.Position), "DEBUG")
            else
                Debug.log("  ❌ HumanoidRootPart NÃO encontrado!", "ERROR")
            end
            
            local humanoid = player.Character:FindFirstChild("Humanoid")
            if humanoid then
                Debug.log("  ✅ Humanoid encontrado", "DEBUG")
                Debug.log("  Vida: " .. humanoid.Health .. "/" .. humanoid.MaxHealth, "DEBUG")
            else
                Debug.log("  ❌ Humanoid NÃO encontrado!", "ERROR")
            end
            
            -- Verifica se tem arma
            local sword = player.Backpack:FindFirstChild("BossSword")
            if sword then
                Debug.log("  ✅ BossSword encontrada!", "DEBUG")
            else
                Debug.log("  ❌ BossSword NÃO encontrada!", "WARNING")
            end
            
            -- Verifica UI
            local gui = player.PlayerGui:FindFirstChild("BossFightUI")
            if gui then
                Debug.log("  ✅ BossFightUI encontrada!", "DEBUG")
            else
                Debug.log("  ❌ BossFightUI NÃO encontrada!", "WARNING")
            end
            
        else
            Debug.log("  ❌ Character NÃO encontrado!", "ERROR")
        end
    end
    
    Debug.log("=== FIM DA VERIFICAÇÃO DOS JOGADORES ===", "INFO")
end

function Debug.testBossCreation()
    Debug.log("=== TESTANDO CRIAÇÃO DO BOSS ===", "INFO")
    
    local arena = workspace:FindFirstChild("BossArena")
    if not arena then
        Debug.log("❌ BossArena não encontrada! Não é possível criar o boss.", "ERROR")
        return false
    end
    
    local bossSpawn = arena:FindFirstChild("BossSpawn")
    if not bossSpawn then
        Debug.log("❌ BossSpawn não encontrada! Não é possível criar o boss.", "ERROR")
        return false
    end
    
    Debug.log("✅ Partes necessárias encontradas! Criando boss de teste...", "INFO")
    
    -- Remove boss existente
    local existingBoss = workspace:FindFirstChild("EpicBoss")
    if existingBoss then
        existingBoss:Destroy()
        Debug.log("Boss existente removido", "DEBUG")
    end
    
    -- Cria boss de teste simples
    local boss = Instance.new("Model")
    boss.Name = "EpicBoss"
    boss.Parent = workspace
    
    local rootPart = Instance.new("Part")
    rootPart.Name = "HumanoidRootPart"
    rootPart.Size = Vector3.new(2, 2, 1)
    rootPart.Position = bossSpawn.Position + Vector3.new(0, 3, 0)
    rootPart.Material = Enum.Material.Neon
    rootPart.Color = Color3.fromRGB(255, 0, 0)
    rootPart.Anchored = false
    rootPart.CanCollide = true
    rootPart.Parent = boss
    
    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = 1000
    humanoid.Health = 1000
    humanoid.WalkSpeed = 16
    humanoid.Parent = boss
    humanoid.RootPart = rootPart
    
    Debug.log("✅ Boss de teste criado com sucesso!", "INFO")
    Debug.log("Posição: " .. tostring(rootPart.Position), "DEBUG")
    
    return true
end

function Debug.testWeapon()
    Debug.log("=== TESTANDO ARMA ===", "INFO")
    
    local player = Players.LocalPlayer
    if not player or not player.Character then
        Debug.log("❌ Jogador local não encontrado!", "ERROR")
        return false
    end
    
    -- Remove arma existente
    local existingSword = player.Backpack:FindFirstChild("BossSword")
    if existingSword then
        existingSword:Destroy()
        Debug.log("Arma existente removida", "DEBUG")
    end
    
    -- Cria arma de teste
    local tool = Instance.new("Tool")
    tool.Name = "BossSword"
    tool.RequiresHandle = true
    tool.Parent = player.Backpack
    
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.2, 4, 0.2)
    handle.Material = Enum.Material.Neon
    handle.Color = Color3.fromRGB(0, 255, 255)
    handle.Parent = tool
    
    tool.Activated:Connect(function()
        Debug.log("Arma ativada!", "INFO")
        
        local character = tool.Parent.Parent
        local humanoid = character:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        local boss = workspace:FindFirstChild("EpicBoss")
        if not boss then 
            Debug.log("Boss não encontrado!", "ERROR")
            return 
        end
        
        local bossHumanoid = boss:FindFirstChild("Humanoid")
        if not bossHumanoid then 
            Debug.log("Boss Humanoid não encontrado!", "ERROR")
            return 
        end
        
        local distance = (character.HumanoidRootPart.Position - boss.HumanoidRootPart.Position).Magnitude
        Debug.log("Distância do boss: " .. math.floor(distance), "DEBUG")
        
        if distance <= 10 then
            local oldHealth = bossHumanoid.Health
            bossHumanoid.Health = bossHumanoid.Health - 25
            Debug.log("Boss recebeu 25 de dano! Vida: " .. oldHealth .. " -> " .. bossHumanoid.Health, "INFO")
            
            -- Efeito visual
            local explosion = Instance.new("Explosion")
            explosion.Position = boss.HumanoidRootPart.Position
            explosion.BlastRadius = 5
            explosion.BlastPressure = 0
            explosion.Parent = workspace
        else
            Debug.log("Muito longe do boss! Distância: " .. math.floor(distance), "WARNING")
        end
    end)
    
    Debug.log("✅ Arma de teste criada com sucesso!", "INFO")
    return true
end

function Debug.runFullTest()
    Debug.log("=== INICIANDO TESTE COMPLETO ===", "INFO")
    
    Debug.checkParts()
    Debug.checkBoss()
    Debug.checkPlayers()
    
    Debug.log("=== TESTE COMPLETO FINALIZADO ===", "INFO")
end

-- ===== COMANDOS DE DEBUG =====
function Debug.printCommands()
    print("🔧 COMANDOS DE DEBUG DISPONÍVEIS:")
    print("Debug.checkParts() - Verifica se as partes existem")
    print("Debug.checkBoss() - Verifica se o boss está funcionando")
    print("Debug.checkPlayers() - Verifica jogadores")
    print("Debug.testBossCreation() - Testa criação do boss")
    print("Debug.testWeapon() - Testa criação da arma")
    print("Debug.runFullTest() - Executa todos os testes")
    print("Debug.printCommands() - Mostra esta ajuda")
end

-- ===== INICIALIZAÇÃO =====
local function initializeDebug()
    Debug.log("Sistema de Debug do Boss Fight carregado!", "INFO")
    Debug.printCommands()
    
    -- Executa teste automático após 3 segundos
    wait(3)
    Debug.runFullTest()
end

-- ===== INICIALIZAÇÃO =====
initializeDebug()

-- ===== EXPOSIÇÃO GLOBAL =====
_G.Debug = Debug

print("🎉 Boss Fight Debug System loaded successfully!")
print("Type 'Debug.printCommands()' in the console for help")




