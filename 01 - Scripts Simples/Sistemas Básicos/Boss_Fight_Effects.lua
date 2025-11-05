--[[
    BOSS FIGHT EFFECTS E ANIMAÇÕES
    =============================
    
    Script complementar para adicionar efeitos visuais avançados ao Boss Fight:
    - Efeitos de partículas dinâmicos
    - Animações do boss
    - Efeitos de fase
    - Sons e música
    - Efeitos de tela
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Certifique-se de que o Boss_Fight_Avancado.lua está rodando
    3. Os efeitos serão aplicados automaticamente
]]--

-- Serviços necessários
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

-- Variáveis de configuração
local EFFECT_COLORS = {
    Phase1 = Color3.fromRGB(255, 0, 0),      -- Vermelho
    Phase2 = Color3.fromRGB(255, 100, 0),    -- Laranja
    Phase3 = Color3.fromRGB(255, 0, 255)     -- Magenta
}

-- Função para criar efeito de partículas baseado na fase
local function createPhaseParticles(boss, phase)
    local torso = boss:FindFirstChild("Torso")
    if not torso then return end
    
    -- Remove partículas existentes
    local existingAttachment = torso:FindFirstChild("PhaseAttachment")
    if existingAttachment then
        existingAttachment:Destroy()
    end
    
    local attachment = Instance.new("Attachment")
    attachment.Name = "PhaseAttachment"
    attachment.Parent = torso
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/fire_main.dds"
    particles.Lifetime = NumberRange.new(1, 3)
    particles.Rate = 100 + (phase * 50) -- Mais partículas em fases mais altas
    particles.SpreadAngle = Vector2.new(45, 45)
    particles.Speed = NumberRange.new(5, 15 + (phase * 5))
    particles.Color = ColorSequence.new(EFFECT_COLORS["Phase" .. phase])
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(0.5, 1 + (phase * 0.5)),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    -- Efeito de fumaça para fase 3
    if phase == 3 then
        local smokeAttachment = Instance.new("Attachment")
        smokeAttachment.Name = "SmokeAttachment"
        smokeAttachment.Parent = torso
        
        local smoke = Instance.new("ParticleEmitter")
        smoke.Parent = smokeAttachment
        smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
        smoke.Lifetime = NumberRange.new(2, 4)
        smoke.Rate = 200
        smoke.SpreadAngle = Vector2.new(60, 60)
        smoke.Speed = NumberRange.new(2, 8)
        smoke.Color = ColorSequence.new(Color3.fromRGB(100, 100, 100))
        smoke.Size = NumberSequence.new{
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 2),
            NumberSequenceKeypoint.new(1, 3)
        }
    end
end

-- Função para criar efeito de raio
local function createLightningEffect(boss)
    local torso = boss:FindFirstChild("Torso")
    if not torso then return end
    
    local lightning = Instance.new("Part")
    lightning.Name = "LightningEffect"
    lightning.Size = Vector3.new(0.2, 20, 0.2)
    lightning.Position = torso.Position + Vector3.new(0, 10, 0)
    lightning.Material = Enum.Material.Neon
    lightning.Color = Color3.fromRGB(255, 255, 0)
    lightning.Transparency = 0.3
    lightning.Anchored = true
    lightning.CanCollide = false
    lightning.Parent = workspace
    
    -- Animação do raio
    local tween = TweenService:Create(lightning, 
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true),
        {Transparency = 1}
    )
    tween:Play()
    
    Debris:AddItem(lightning, 2)
end

-- Função para criar efeito de explosão
local function createExplosionEffect(position, size)
    local explosion = Instance.new("Explosion")
    explosion.Position = position
    explosion.BlastRadius = size
    explosion.BlastPressure = 0
    explosion.Parent = workspace
    
    -- Efeito de partículas da explosão
    local part = Instance.new("Part")
    part.Size = Vector3.new(1, 1, 1)
    part.Position = position
    part.Transparency = 1
    part.Anchored = true
    part.CanCollide = false
    part.Parent = workspace
    
    local attachment = Instance.new("Attachment")
    attachment.Parent = part
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/fire_main.dds"
    particles.Lifetime = NumberRange.new(0.5, 1.5)
    particles.Rate = 500
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(10, 30)
    particles.Color = ColorSequence.new(Color3.fromRGB(255, 100, 0))
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 2),
        NumberSequenceKeypoint.new(0.5, 1),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    Debris:AddItem(part, 2)
end

-- Função para criar efeito de tela para todos os jogadores
local function createScreenEffect(effectType, duration)
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local gui = Instance.new("ScreenGui")
            gui.Name = "BossScreenEffect"
            gui.Parent = player:WaitForChild("PlayerGui")
            
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, 0, 1, 0)
            frame.Position = UDim2.new(0, 0, 0, 0)
            frame.BackgroundTransparency = 1
            frame.BorderSizePixel = 0
            frame.Parent = gui
            
            if effectType == "damage" then
                frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                frame.BackgroundTransparency = 0.7
            elseif effectType == "phase_change" then
                frame.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
                frame.BackgroundTransparency = 0.5
            elseif effectType == "victory" then
                frame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                frame.BackgroundTransparency = 0.3
            end
            
            -- Animação de fade
            local tween = TweenService:Create(frame,
                TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                {BackgroundTransparency = 1}
            )
            tween:Play()
            
            Debris:AddItem(gui, duration + 1)
        end
    end
end

-- Função para animar o boss
local function animateBoss(boss, animationType)
    local torso = boss:FindFirstChild("Torso")
    if not torso then return end
    
    if animationType == "rage" then
        -- Animação de raiva - pisca e vibra
        local tween = TweenService:Create(torso,
            TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true),
            {Color = Color3.fromRGB(255, 255, 0)}
        )
        tween:Play()
        
        -- Para a animação após 2 segundos
        wait(2)
        tween:Cancel()
        torso.Color = EFFECT_COLORS["Phase" .. currentPhase]
        
    elseif animationType == "attack" then
        -- Animação de ataque - cresce e volta
        local originalSize = torso.Size
        local tween = TweenService:Create(torso,
            TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Size = originalSize * 1.2}
        )
        tween:Play()
        
        tween.Completed:Connect(function()
            local tweenBack = TweenService:Create(torso,
                TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                {Size = originalSize}
            )
            tweenBack:Play()
        end)
    end
end

-- Função para criar efeito de fase
local function createPhaseEffect(boss, newPhase)
    currentPhase = newPhase
    
    -- Atualiza partículas
    createPhaseParticles(boss, newPhase)
    
    -- Efeito de tela
    createScreenEffect("phase_change", 1)
    
    -- Animação do boss
    animateBoss(boss, "rage")
    
    -- Efeito de raio para fase 3
    if newPhase == 3 then
        createLightningEffect(boss)
    end
    
    print("Boss entered Phase " .. newPhase .. "!")
end

-- Função para criar efeito de dano
local function createDamageEffect(boss, damage)
    local torso = boss:FindFirstChild("Torso")
    if not torso then return end
    
    -- Efeito de tela
    createScreenEffect("damage", 0.5)
    
    -- Animação do boss
    animateBoss(boss, "attack")
    
    -- Efeito de explosão
    createExplosionEffect(torso.Position, 5)
    
    -- Efeito de partículas de dano
    local attachment = Instance.new("Attachment")
    attachment.Parent = torso
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = "rbxasset://textures/particles/fire_main.dds"
    particles.Lifetime = NumberRange.new(0.5, 1)
    particles.Rate = 200
    particles.SpreadAngle = Vector2.new(180, 180)
    particles.Speed = NumberRange.new(5, 15)
    particles.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
    particles.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 0)
    }
    
    Debris:AddItem(attachment, 1)
end

-- Função para criar efeito de vitória
local function createVictoryEffect()
    createScreenEffect("victory", 3)
    
    -- Efeito de confetes
    for i = 1, 50 do
        local confetti = Instance.new("Part")
        confetti.Size = Vector3.new(0.5, 0.5, 0.5)
        confetti.Position = Vector3.new(
            math.random(-50, 50),
            math.random(20, 40),
            math.random(-50, 50)
        )
        confetti.Material = Enum.Material.Neon
        confetti.Color = Color3.fromRGB(
            math.random(0, 255),
            math.random(0, 255),
            math.random(0, 255)
        )
        confetti.Shape = Enum.PartType.Ball
        confetti.Anchored = false
        confetti.CanCollide = false
        confetti.Parent = workspace
        
        -- Adiciona força para fazer o confete cair
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
        bodyVelocity.Velocity = Vector3.new(
            math.random(-10, 10),
            -math.random(5, 15),
            math.random(-10, 10)
        )
        bodyVelocity.Parent = confetti
        
        Debris:AddItem(confetti, 5)
    end
end

-- Função para monitorar o boss e aplicar efeitos
local function monitorBoss()
    local connection
    connection = RunService.Heartbeat:Connect(function()
        local boss = workspace:FindFirstChild("EpicBoss")
        if not boss or not boss.Parent then
            connection:Disconnect()
            return
        end
        
        local humanoid = boss:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        local healthPercent = humanoid.Health / humanoid.MaxHealth
        local newPhase = 1
        
        if healthPercent > 0.6 then
            newPhase = 1
        elseif healthPercent > 0.3 then
            newPhase = 2
        else
            newPhase = 3
        end
        
        -- Verifica mudança de fase
        if newPhase ~= currentPhase then
            createPhaseEffect(boss, newPhase)
        end
        
        -- Verifica se o boss morreu
        if humanoid.Health <= 0 then
            connection:Disconnect()
            createVictoryEffect()
        end
    end)
end

-- Função para conectar aos eventos do boss
local function connectBossEvents()
    -- Monitora quando o boss é criado
    workspace.ChildAdded:Connect(function(child)
        if child.Name == "EpicBoss" then
            wait(1) -- Espera o boss ser completamente criado
            monitorBoss()
        end
    end)
    
    -- Monitora dano ao boss
    workspace.ChildAdded:Connect(function(child)
        if child.Name == "EpicBoss" then
            local humanoid = child:WaitForChild("Humanoid")
            local lastHealth = humanoid.Health
            
            humanoid.HealthChanged:Connect(function()
                if humanoid.Health < lastHealth then
                    local damage = lastHealth - humanoid.Health
                    createDamageEffect(child, damage)
                end
                lastHealth = humanoid.Health
            end)
        end
    end)
end

-- Inicializa o sistema de efeitos
local function initializeEffects()
    print("Initializing Boss Fight Effects System...")
    connectBossEvents()
    print("Boss Fight Effects System loaded successfully!")
end

-- Inicializa o sistema
initializeEffects()

print("Boss Fight Effects System loaded successfully!")




