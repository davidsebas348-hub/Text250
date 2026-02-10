local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local RANGE = 15 -- Distancia máxima para detectar jugadores

-- Tabla para evitar teletransportes repetidos al mismo jugador
local teleportedPlayers = {}

RunService.RenderStepped:Connect(function()
    local character = LocalPlayer.Character
    local hrp = character and (character:FindFirstChild("HumanoidRootPart") 
                              or character:FindFirstChild("Torso") 
                              or character:FindFirstChild("UpperTorso"))
    if not hrp then return end

    local liveFolder = Workspace:FindFirstChild("Live")
    if not liveFolder then return end

    for _, targetModel in ipairs(liveFolder:GetChildren()) do
        -- Ignorar nuestro propio modelo
        if targetModel.Name ~= LocalPlayer.Name then
            -- Comprobar si el jugador está M1ing o ha recibido un hit reciente
            local m1ing = targetModel:FindFirstChild("M1ing", true)
            local recentHit = targetModel:FindFirstChild("RecentM1Hit", true)

            if m1ing or recentHit then
                -- Obtener la parte central del jugador objetivo
                local targetHRP = targetModel:FindFirstChild("HumanoidRootPart") 
                                  or targetModel:FindFirstChild("Torso") 
                                  or targetModel:FindFirstChild("UpperTorso")
                
                if targetHRP then
                    local distance = (hrp.Position - targetHRP.Position).Magnitude

                    -- Teletransportarse solo si está dentro del rango y no se ha teletransportado recientemente
                    if distance <= RANGE and not teleportedPlayers[targetModel.Name] then
                        local behindPosition = targetHRP.Position - targetHRP.CFrame.LookVector * 2
                        hrp.CFrame = CFrame.new(behindPosition)

                        teleportedPlayers[targetModel.Name] = true

                        -- Permitir teletransportarse de nuevo después de 2 segundos
                        task.delay(2, function()
                            teleportedPlayers[targetModel.Name] = nil
                        end)
                    end
                end
            end
        end
    end
end)
