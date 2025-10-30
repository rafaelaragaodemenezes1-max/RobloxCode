    -- BOSS FIGHT SEM ERROS
    local Players = game:GetService("Players")

    local bossActive = false
    local bossHealth = 1000

    -- Função para criar o boss
    local function createBoss()
        local bossSpawn = workspace:FindFirstChild("BossSpawn")
        if not bossSpawn then
            warn("BossSpawn não encontrado!")
            return nil
        end
        
        local boss = Instance.new("Part")
        boss.Name = "EpicBoss"
        boss.Size = Vector3.new(4, 8, 2)
        boss.Position = bossSpawn.Position + Vector3.new(0, 4, 0)
        boss.Material = Enum.Material.Neon
        boss.Color = Color3.fromRGB(255, 0, 0)
        boss.Anchored = true
        boss.CanCollide = true
        boss.Parent = workspace
        
        print("Boss criado!")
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
            if not character then return end
            
            local boss = workspace:FindFirstChild("EpicBoss")
            if not boss then 
                print("Boss não encontrado!")
                return 
            end
            
            local distance = (character.HumanoidRootPart.Position - boss.Position).Magnitude
            
            print("Distância: " .. math.floor(distance))
            print("Vida: " .. bossHealth)
            
            if distance <= 15 then
                bossHealth = bossHealth - 25
                print("Dano! Vida: " .. bossHealth)
                
                boss.Color = Color3.fromRGB(255, 255, 0)
                wait(0.1)
                boss.Color = Color3.fromRGB(255, 0, 0)
                
                if bossHealth <= 0 then
                    boss:Destroy()
                    print("BOSS DERROTADO!")
                    bossHealth = 1000
                end
            else
                print("Muito longe! Distância: " .. math.floor(distance))
            end
        end)
        
        print("Arma dada para " .. player.Name)
    end

    -- Configurar entrada
    local entrance = workspace:FindFirstChild("ArenaEntrance")
    if entrance then
        local existingPrompt = entrance:FindFirstChild("ProximityPrompt")
        if existingPrompt then existingPrompt:Destroy() end
        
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
            giveWeapon(player)
            createBoss()
            print("Boss fight iniciada!")
        end)
        
        print("Entrada configurada!")
    end

    print("Script de boss fight carregado!")

