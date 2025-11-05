--[[
    Efeitos Visuais Avançados
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Biblioteca de efeitos visuais reutilizáveis para jogos Roblox
    Dependências: TweenService, RunService, SoundService
--]]

-- Services
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

-- Configurações
local CONFIG = {
    PARTICLE_TEXTURES = {
        SPARKLES = "rbxasset://textures/particles/sparkles_main.dds",
        FIRE = "rbxasset://textures/particles/fire_main.dds",
        SMOKE = "rbxasset://textures/particles/smoke_main.dds"
    },
    SOUND_IDS = {
        EXPLOSION = "rbxasset://sounds/impact_water.wav",
        MAGIC = "rbxasset://sounds/electronicpingshort.wav",
        SUCCESS = "rbxasset://sounds/button.wav"
    }
}

-- Variáveis globais
local effects = {}

-- Função para criar explosão
local function createExplosion(position, size, color)
    size = size or 10
    color = color or Color3.new(1, 0.5, 0)
    
    local explosion = Instance.new("Explosion")
    explosion.Position = position
    explosion.BlastRadius = size
    explosion.BlastPressure = 0
    explosion.Parent = workspace
    
    -- Efeito de partículas
    local attachment = Instance.new("Attachment")
    attachment.Parent = workspace.Terrain
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = CONFIG.PARTICLE_TEXTURES.FIRE
    particles.Lifetime = NumberRange.new(0.5, 2)
    particles.Rate = 100
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(5, 20)
    particles.Color = ColorSequence.new(color)
    particles.Size = NumberRange.new(0.5, 2)
    particles.Enabled = true
    
    -- Posicionar attachment
    attachment.Position = position
    
    -- Tocar som
    local sound = Instance.new("Sound")
    sound.SoundId = CONFIG.SOUND_IDS.EXPLOSION
    sound.Volume = 0.7
    sound.Parent = SoundService
    sound:Play()
    
    -- Remover após 2 segundos
    Debris:AddItem(attachment, 2)
    Debris:AddItem(sound, 2)
    
    return explosion
end

-- Função para criar efeito de teleporte
local function createTeleportEffect(position, color)
    color = color or Color3.new(0, 1, 1)
    
    local effect = Instance.new("Model")
    effect.Name = "TeleportEffect"
    effect.Parent = workspace
    
    -- Círculo de teleporte
    local circle = Instance.new("Part")
    circle.Name = "Circle"
    circle.Size = Vector3.new(8, 0.2, 8)
    circle.Position = position
    circle.Material = Enum.Material.Neon
    circle.Color = color
    circle.Anchored = true
    circle.CanCollide = false
    circle.Parent = effect
    
    -- Efeito de partículas
    local attachment = Instance.new("Attachment")
    attachment.Parent = circle
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = CONFIG.PARTICLE_TEXTURES.SPARKLES
    particles.Lifetime = NumberRange.new(1, 3)
    particles.Rate = 50
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(2, 8)
    particles.Color = ColorSequence.new(color)
    particles.Size = NumberRange.new(0.3, 1)
    particles.Enabled = true
    
    -- Animação de rotação
    local rotationConnection
    rotationConnection = RunService.Heartbeat:Connect(function()
        circle.CFrame = circle.CFrame * CFrame.Angles(0, math.rad(2), 0)
    end)
    
    -- Tocar som
    local sound = Instance.new("Sound")
    sound.SoundId = CONFIG.SOUND_IDS.MAGIC
    sound.Volume = 0.5
    sound.Parent = SoundService
    sound:Play()
    
    -- Remover após 3 segundos
    Debris:AddItem(effect, 3)
    Debris:AddItem(sound, 3)
    
    return effect
end

-- Função para criar efeito de cura
local function createHealEffect(position, color)
    color = color or Color3.new(0, 1, 0)
    
    local effect = Instance.new("Model")
    effect.Name = "HealEffect"
    effect.Parent = workspace
    
    -- Partículas de cura
    local attachment = Instance.new("Attachment")
    attachment.Parent = workspace.Terrain
    attachment.Position = position
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = CONFIG.PARTICLE_TEXTURES.SPARKLES
    particles.Lifetime = NumberRange.new(1, 2)
    particles.Rate = 30
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(2, 5)
    particles.Color = ColorSequence.new(color)
    particles.Size = NumberRange.new(0.2, 0.8)
    particles.Enabled = true
    
    -- Animação de subida
    local riseTween = TweenService:Create(
        attachment,
        TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Position = position + Vector3.new(0, 10, 0)}
    )
    riseTween:Play()
    
    -- Tocar som
    local sound = Instance.new("Sound")
    sound.SoundId = CONFIG.SOUND_IDS.SUCCESS
    sound.Volume = 0.3
    sound.Parent = SoundService
    sound:Play()
    
    -- Remover após 2 segundos
    Debris:AddItem(attachment, 2)
    Debris:AddItem(sound, 2)
    
    return effect
end

-- Função para criar efeito de dano
local function createDamageEffect(position, color)
    color = color or Color3.new(1, 0, 0)
    
    local effect = Instance.new("Model")
    effect.Name = "DamageEffect"
    effect.Parent = workspace
    
    -- Partículas de dano
    local attachment = Instance.new("Attachment")
    attachment.Parent = workspace.Terrain
    attachment.Position = position
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = CONFIG.PARTICLE_TEXTURES.FIRE
    particles.Lifetime = NumberRange.new(0.5, 1.5)
    particles.Rate = 40
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(3, 8)
    particles.Color = ColorSequence.new(color)
    particles.Size = NumberRange.new(0.3, 1)
    particles.Enabled = true
    
    -- Animação de explosão
    local explosionTween = TweenService:Create(
        attachment,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Position = position + Vector3.new(0, 5, 0)}
    )
    explosionTween:Play()
    
    -- Tocar som
    local sound = Instance.new("Sound")
    sound.SoundId = CONFIG.SOUND_IDS.EXPLOSION
    sound.Volume = 0.4
    sound.Parent = SoundService
    sound:Play()
    
    -- Remover após 1.5 segundos
    Debris:AddItem(attachment, 1.5)
    Debris:AddItem(sound, 1.5)
    
    return effect
end

-- Função para criar efeito de moeda
local function createCoinEffect(position, amount)
    amount = amount or 1
    
    local effect = Instance.new("Model")
    effect.Name = "CoinEffect"
    effect.Parent = workspace
    
    -- Criar moedas visuais
    for i = 1, amount do
        local coin = Instance.new("Part")
        coin.Name = "Coin"
        coin.Size = Vector3.new(0.5, 0.5, 0.1)
        coin.Position = position + Vector3.new(math.random(-2, 2), 0, math.random(-2, 2))
        coin.Material = Enum.Material.Neon
        coin.Color = Color3.new(1, 1, 0)
        coin.CanCollide = false
        coin.Anchored = true
        coin.Parent = effect
        
        -- Animação da moeda
        local coinTween = TweenService:Create(
            coin,
            TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {
                Position = coin.Position + Vector3.new(0, 5, 0),
                Transparency = 1
            }
        )
        coinTween:Play()
        
        -- Rotação da moeda
        local rotationConnection
        rotationConnection = RunService.Heartbeat:Connect(function()
            coin.CFrame = coin.CFrame * CFrame.Angles(0, math.rad(5), 0)
        end)
        
        -- Remover conexão após animação
        coinTween.Completed:Connect(function()
            rotationConnection:Disconnect()
        end)
    end
    
    -- Tocar som
    local sound = Instance.new("Sound")
    sound.SoundId = CONFIG.SOUND_IDS.SUCCESS
    sound.Volume = 0.3
    sound.Parent = SoundService
    sound:Play()
    
    -- Remover após 1 segundo
    Debris:AddItem(effect, 1)
    Debris:AddItem(sound, 1)
    
    return effect
end

-- Função para criar efeito de fogo
local function createFireEffect(position, size)
    size = size or 5
    
    local effect = Instance.new("Model")
    effect.Name = "FireEffect"
    effect.Parent = workspace
    
    -- Base do fogo
    local fireBase = Instance.new("Part")
    fireBase.Name = "FireBase"
    fireBase.Size = Vector3.new(size, 0.5, size)
    fireBase.Position = position
    fireBase.Material = Enum.Material.Neon
    fireBase.Color = Color3.new(1, 0.5, 0)
    fireBase.Anchored = true
    fireBase.CanCollide = false
    fireBase.Parent = effect
    
    -- Efeito de partículas de fogo
    local attachment = Instance.new("Attachment")
    attachment.Parent = fireBase
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = CONFIG.PARTICLE_TEXTURES.FIRE
    particles.Lifetime = NumberRange.new(1, 3)
    particles.Rate = 50
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(2, 8)
    particles.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.new(1, 0.5, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.new(1, 0.8, 0)),
        ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
    }
    particles.Size = NumberRange.new(0.5, 2)
    particles.Enabled = true
    
    -- Luz do fogo
    local pointLight = Instance.new("PointLight")
    pointLight.Color = Color3.new(1, 0.5, 0)
    pointLight.Brightness = 2
    pointLight.Range = size * 2
    pointLight.Parent = fireBase
    
    return effect
end

-- Função para criar efeito de gelo
local function createIceEffect(position, size)
    size = size or 5
    
    local effect = Instance.new("Model")
    effect.Name = "IceEffect"
    effect.Parent = workspace
    
    -- Base do gelo
    local iceBase = Instance.new("Part")
    iceBase.Name = "IceBase"
    iceBase.Size = Vector3.new(size, 0.5, size)
    iceBase.Position = position
    iceBase.Material = Enum.Material.Ice
    iceBase.Color = Color3.new(0.8, 0.9, 1)
    iceBase.Anchored = true
    iceBase.CanCollide = true
    iceBase.Parent = effect
    
    -- Efeito de partículas de gelo
    local attachment = Instance.new("Attachment")
    attachment.Parent = iceBase
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = CONFIG.PARTICLE_TEXTURES.SPARKLES
    particles.Lifetime = NumberRange.new(2, 4)
    particles.Rate = 30
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(1, 3)
    particles.Color = ColorSequence.new(Color3.new(0.8, 0.9, 1))
    particles.Size = NumberRange.new(0.3, 1)
    particles.Enabled = true
    
    -- Luz do gelo
    local pointLight = Instance.new("PointLight")
    pointLight.Color = Color3.new(0.8, 0.9, 1)
    pointLight.Brightness = 1
    pointLight.Range = size * 2
    pointLight.Parent = iceBase
    
    return effect
end

-- Função para criar efeito de raio
local function createLightningEffect(startPos, endPos, color)
    color = color or Color3.new(1, 1, 0)
    
    local effect = Instance.new("Model")
    effect.Name = "LightningEffect"
    effect.Parent = workspace
    
    -- Calcular direção e distância
    local direction = (endPos - startPos).Unit
    local distance = (endPos - startPos).Magnitude
    
    -- Criar segmentos do raio
    local segments = math.floor(distance / 2)
    for i = 0, segments do
        local segmentPos = startPos + direction * (distance * i / segments)
        local segmentSize = Vector3.new(0.2, 0.2, 2)
        
        local segment = Instance.new("Part")
        segment.Name = "LightningSegment"
        segment.Size = segmentSize
        segment.Position = segmentPos
        segment.Material = Enum.Material.Neon
        segment.Color = color
        segment.Anchored = true
        segment.CanCollide = false
        segment.Parent = effect
        
        -- Orientar segmento
        segment.CFrame = CFrame.lookAt(segmentPos, endPos)
    end
    
    -- Tocar som
    local sound = Instance.new("Sound")
    sound.SoundId = CONFIG.SOUND_IDS.EXPLOSION
    sound.Volume = 0.6
    sound.Parent = SoundService
    sound:Play()
    
    -- Remover após 0.5 segundos
    Debris:AddItem(effect, 0.5)
    Debris:AddItem(sound, 0.5)
    
    return effect
end

-- Função para criar efeito de poção
local function createPotionEffect(position, color)
    color = color or Color3.new(0, 1, 0)
    
    local effect = Instance.new("Model")
    effect.Name = "PotionEffect"
    effect.Parent = workspace
    
    -- Partículas de poção
    local attachment = Instance.new("Attachment")
    attachment.Parent = workspace.Terrain
    attachment.Position = position
    
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = attachment
    particles.Texture = CONFIG.PARTICLE_TEXTURES.SPARKLES
    particles.Lifetime = NumberRange.new(1, 2)
    particles.Rate = 40
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Speed = NumberRange.new(1, 4)
    particles.Color = ColorSequence.new(color)
    particles.Size = NumberRange.new(0.3, 1)
    particles.Enabled = true
    
    -- Animação de subida
    local riseTween = TweenService:Create(
        attachment,
        TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Position = position + Vector3.new(0, 8, 0)}
    )
    riseTween:Play()
    
    -- Tocar som
    local sound = Instance.new("Sound")
    sound.SoundId = CONFIG.SOUND_IDS.MAGIC
    sound.Volume = 0.4
    sound.Parent = SoundService
    sound:Play()
    
    -- Remover após 2 segundos
    Debris:AddItem(attachment, 2)
    Debris:AddItem(sound, 2)
    
    return effect
end

-- Expor funções para uso externo
_G.VisualEffects = {
    createExplosion = createExplosion,
    createTeleportEffect = createTeleportEffect,
    createHealEffect = createHealEffect,
    createDamageEffect = createDamageEffect,
    createCoinEffect = createCoinEffect,
    createFireEffect = createFireEffect,
    createIceEffect = createIceEffect,
    createLightningEffect = createLightningEffect,
    createPotionEffect = createPotionEffect
}

print("✅ Efeitos Visuais carregados com sucesso!")









