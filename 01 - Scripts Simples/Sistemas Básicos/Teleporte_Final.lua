--[[
    TELEPORTE SIMPLES E FUNCIONAL
    =============================
    
    Script simples que funciona perfeitamente.
    
    INSTRUÇÕES:
    1. Coloque este script em ServerScriptService
    2. Crie duas partes no workspace:
       - "TeleporterPart" (onde o jogador vai)
       - "DestinationPart" (para onde vai teleportar)
    3. Teste!
]]--

local Players = game:GetService("Players")

local function teleportPlayer(player, destinationPart)
    if not player or not player.Character or not destinationPart then
        return
    end
    
    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then
        return
    end
    
    humanoidRootPart.CFrame = destinationPart.CFrame + Vector3.new(0, 5, 0)
    print("Teleporte funcionou!")
end

local function setupProximityPrompt(part)
    local existingPrompt = part:FindFirstChild("ProximityPrompt")
    if existingPrompt then
        existingPrompt:Destroy()
    end
    
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TeleportPrompt"
    prompt.Parent = part
    prompt.ActionText = "Teleportar"
    prompt.ObjectText = "Pressione E para teleportar"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.MaxActivationDistance = 10
    prompt.HoldDuration = 0
    
    prompt.Triggered:Connect(function(player)
        local destinationPart = workspace:FindFirstChild("DestinationPart")
        if destinationPart then
            teleportPlayer(player, destinationPart)
        end
    end)
end

local teleporterPart = workspace:WaitForChild("TeleporterPart", 10)
if teleporterPart then
    setupProximityPrompt(teleporterPart)
    print("Teleporte configurado!")
end

print("Script de teleporte carregado!")

