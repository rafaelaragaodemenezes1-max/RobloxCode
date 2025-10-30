--[[
    BOSS FIGHT SIMPLES E FUNCIONAL
    ==============================
    
    Script simples que funciona perfeitamente.
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Crie uma parte chamada "BossSpawn" no workspace
    3. Crie uma parte chamada "ArenaEntrance" no workspace
    4. Teste!
]]--

local Players = game:GetService("Players")

local bossActive = false
local playersInArena = {}

-- Função para criar o boss (versão ULTRA simples)
local function createBoss()
    local bossSpawn = workspace:FindFirstChild("BossSpawn")
    if not bossSpawn then
        warn("BossSpawn não encontrado!")
        return nil
    end
    
    -- Cria apenas UMA parte como boss
    local boss = Instance.new("Part")
    boss.Name = "EpicBoss"
    boss.Size = Vector3.new(4, 8, 2)
    boss.Position = bossSpawn.Position + Vector3.new(0, 4, 0)
    boss.Material = Enum.Material.Neon
    boss.Color = Color3.fromRGB(255, 0, 0)
    boss.Anchored = true -- ANCHORED = NÃO CAI!
    boss.CanCollide = true
    boss.Parent = workspace
    
    -- Cria um Humanoid para ter vida (sem RootPart customizado)
    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = 1000
    humanoid.Health = 1000
    humanoid.Parent = boss
    
    print("Boss Humanoid criado com vida: " .. humanoid.Health)
    
    print("Boss ULTRA simples criado!")
    return boss
end

-- Função para dar arma
local function giveWeapon(player)
    if not player.Character then return end
    
    local existingSword = player.Backpack:FindFirstChild("BossSword")
    if existingSword then return end
    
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
        print("Espada ativada!")
        
        local character = tool.Parent.Parent
        if not character then
            print("Character não encontrado!")
            return
        end
        
        local boss = workspace:FindFirstChild("EpicBoss")
        if not boss then 
            print("Boss não encontrado!")
            return 
        end
        
        local bossHumanoid = boss:FindFirstChild("Humanoid")
        if not bossHumanoid then 
            print("Boss Humanoid não encontrado!")
            return 
        end
        
        local distance = (character.HumanoidRootPart.Position - boss.Position).Magnitude
        
        print("Distância do boss: " .. math.floor(distance))
        print("Vida atual do boss: " .. bossHumanoid.Health)
        
        if distance <= 15 then
            local oldHealth = bossHumanoid.Health
            bossHumanoid.Health = bossHumanoid.Health - 25
            print("Boss recebeu 25 de dano! Vida: " .. oldHealth .. " -> " .. bossHumanoid.Health)
            
            -- Efeito visual
            local explosion = Instance.new("Explosion")
            explosion.Position = boss.Position
            explosion.BlastRadius = 5
            explosion.BlastPressure = 0
            explosion.Parent = workspace
            
            -- Efeito de cor
            boss.Color = Color3.fromRGB(255, 255, 0) -- Fica amarelo quando toma dano
            wait(0.1)
            boss.Color = Color3.fromRGB(255, 0, 0) -- Volta ao vermelho
            
            if bossHumanoid.Health <= 0 then
                boss:Destroy()
                print("BOSS DERROTADO!")
            end
        else
            print("Muito longe do boss! Aproxime-se mais. Distância: " .. math.floor(distance))
        end
    end)
    
    print("Arma dada para " .. player.Name)
end

-- Função para configurar entrada
local function setupEntrance()
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if not entrance then
        warn("ArenaEntrance não encontrada!")
        return
    end
    
    local existingPrompt = entrance:FindFirstChild("ProximityPrompt")
    if existingPrompt then
        existingPrompt:Destroy()
    end
    
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "BossFightPrompt"
    prompt.Parent = entrance
    prompt.ActionText = "Iniciar Boss Fight"
    prompt.ObjectText = "Pressione E para entrar na arena"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.MaxActivationDistance = 10
    prompt.HoldDuration = 0
    
    prompt.Triggered:Connect(function(player)
        if bossActive then
            print("Boss fight já está ativa!")
            return
        end
        
        bossActive = true
        table.insert(playersInArena, player)
        
        giveWeapon(player)
        
        local boss = createBoss()
        if boss then
            print("Boss fight iniciada!")
        end
    end)
    
    print("Entrada da arena configurada!")
end

setupEntrance()

print("Script de boss fight carregado!")
