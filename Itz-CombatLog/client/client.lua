local clSystemEnabled = false
local activeLogs = {}

-- ATIVAR AUTOMATICAMENTE SE CONFIGURADO
Citizen.CreateThread(function()
    Wait(2000)
    if Config.AutoEnable then
        clSystemEnabled = true
        if Config.Debug then
            print("^2[Itz-CombatLog] Sistema ativado automaticamente!^0")
        end
        CLNotify({
            text = _L('systemEnabled'),
            time = 3000,
            type = "success"
        })
    end
end)

-- TEXTO 3D COMPACTO
local function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = GetScreenCoordFromWorldCoord(x, y, z)
    
    if onScreen then
        local str = CreateVarString(10, "LITERAL_STRING", text)
        SetTextScale(Config.Display.textScale, Config.Display.textScale)
        SetTextColor(255, 255, 255, 215)
        SetTextCentre(true)
        SetTextFontForCurrentCommand(1)
        DisplayText(str, _x, _y)
    end
end

-- COR DO MOTIVO
local function GetReasonColor(reason)
    local reasonLower = reason:lower()
    if string.find(reasonLower, "timeout") or string.find(reasonLower, "timed out") then
        return Config.Colors.timeout
    elseif string.find(reasonLower, "crash") then
        return Config.Colors.crashed
    elseif string.find(reasonLower, "exit") or string.find(reasonLower, "sai") or string.find(reasonLower, "disconnect") then
        return Config.Colors.exiting
    elseif string.find(reasonLower, "kick") then
        return Config.Colors.kicked
    else
        return Config.Colors.other
    end
end

-- ÍCONE DO MOTIVO
local function GetReasonIcon(reason)
    local reasonLower = reason:lower()
    if string.find(reasonLower, "timeout") or string.find(reasonLower, "timed out") then
        return Config.Icons.timeout
    elseif string.find(reasonLower, "crash") then
        return Config.Icons.crashed
    elseif string.find(reasonLower, "exit") or string.find(reasonLower, "sai") or string.find(reasonLower, "disconnect") then
        return Config.Icons.exiting
    elseif string.find(reasonLower, "kick") then
        return Config.Icons.kicked
    else
        return Config.Icons.other
    end
end

-- COMANDO PARA ATIVAR/DESATIVAR
RegisterCommand('cl', function()
    clSystemEnabled = not clSystemEnabled
    
    local statusText = clSystemEnabled and _L('systemEnabled') or _L('systemDisabled')
    
    if Config.Debug then
        print(string.format("^3[Itz-CombatLog]^0 Sistema %s", clSystemEnabled and "^2ATIVADO^0" or "^1DESATIVADO^0"))
    end
    
    CLNotify({
        text = statusText,
        time = 3000,
        type = clSystemEnabled and "success" or "error"
    })
end)

-- RECEBER DADOS DO LOG
RegisterNetEvent('Itz-CombatLog:client:receiveLogData', function(logData)
    if Config.Debug then
        print("^3[Itz-CombatLog]^0 Log recebido para jogador: ^2" .. logData.name .. "^0 (ID: ^2" .. logData.src .. "^0)")
        print("^3[Itz-CombatLog]^0 Sistema ativo: " .. (clSystemEnabled and "^2SIM^0" or "^1NAO^0"))
    end
    
    if not clSystemEnabled then 
        if Config.Debug then
            print("^1[Itz-CombatLog] Sistema desativado! Use /cl para ativar^0")
        end
        return 
    end
    
    local logId = "log_" .. logData.src .. "_" .. GetGameTimer()
    local minuteInMs = 1000 * 60 * Config.LogDeletionTime
    local logEndTime = GetGameTimer() + minuteInMs
    
    activeLogs[logId] = {
        data = logData,
        endTime = logEndTime,
        startTime = GetGameTimer()
    }
    
    if Config.Debug then
        print(string.format("^2[Itz-CombatLog] Log criado! Expira em %d minutos^0", Config.LogDeletionTime))
        print(string.format("^2[Itz-CombatLog] Coordenadas: X=%.2f, Y=%.2f, Z=%.2f^0", logData.coords.x, logData.coords.y, logData.coords.z))
    end
    
    -- Thread para desenhar o log
    Citizen.CreateThread(function()
        while activeLogs[logId] and GetGameTimer() < logEndTime do
            local playerCoords = GetEntityCoords(PlayerPedId())
            local logCoords = logData.coords
            local distance = #(playerCoords - logCoords)
            
            if distance < Config.Display.maxDistance then
                local heightOffset = Config.Display.heightOffset
                local lineHeight = Config.Display.lineSpacing
                
                local reasonColor = GetReasonColor(logData.reason)
                local reasonIcon = GetReasonIcon(logData.reason)
                
                -- DISPLAY ULTRA COMPACTO
                local currentLine = 0
                
                -- Linha 1: Título com ícone
                DrawText3D(
                    logCoords.x, logCoords.y, logCoords.z + heightOffset - (lineHeight * currentLine),
                    reasonIcon .. " ~r~COMBAT-LOG~s~"
                )
                currentLine = currentLine + 1
                
                -- Linha 2: Nome do jogador
                DrawText3D(
                    logCoords.x, logCoords.y, logCoords.z + heightOffset - (lineHeight * currentLine),
                    "~y~" .. logData.name .. "~s~"
                )
                currentLine = currentLine + 1
                
                -- Linha 3: ID
                DrawText3D(
                    logCoords.x, logCoords.y, logCoords.z + heightOffset - (lineHeight * currentLine),
                    "~w~ID: ~g~#" .. logData.src .. "~s~"
                )
                currentLine = currentLine + 1
                
                -- Linha 4: Motivo
                DrawText3D(
                    logCoords.x, logCoords.y, logCoords.z + heightOffset - (lineHeight * currentLine),
                    reasonColor .. logData.reason .. "~s~"
                )
                currentLine = currentLine + 1
                
                -- Linha 5: Horário
                DrawText3D(
                    logCoords.x, logCoords.y, logCoords.z + heightOffset - (lineHeight * currentLine),
                    "~w~" .. logData.date .. "~s~"
                )
                currentLine = currentLine + 1
                
                -- Identificadores (só se muito próximo)
                if distance < Config.Display.showIdentifiersDistance and Config.ShowIdentifiers then
                    if Config.ShowIdentifiers.discord and logData.identifiers.discord ~= "NULL" then
                        DrawText3D(
                            logCoords.x, logCoords.y, logCoords.z + heightOffset - (lineHeight * currentLine),
                            "~b~" .. logData.identifiers.discord .. "~s~"
                        )
                        currentLine = currentLine + 1
                    end
                    
                    if Config.ShowIdentifiers.steam and logData.identifiers.steam ~= "NULL" then
                        DrawText3D(
                            logCoords.x, logCoords.y, logCoords.z + heightOffset - (lineHeight * currentLine),
                            "~g~" .. logData.identifiers.steam .. "~s~"
                        )
                        currentLine = currentLine + 1
                    end
                end
            end
            
            -- Sleep otimizado
            if distance < 10.0 then
                Wait(0)
            elseif distance < 25.0 then
                Wait(5)
            else
                Wait(50)
            end
        end
        
        if Config.Debug then
            print("^3[Itz-CombatLog]^0 Log expirado e removido: ^2" .. logData.name .. "^0")
        end
        activeLogs[logId] = nil
    end)
end)

-- COMANDO DE DEBUG/LOAD
RegisterCommand('debugcombatlog', function()
    TriggerServerEvent('Itz-CombatLog:server:requestPlayerData')
    if Config.Debug then
        print("^2[Itz-CombatLog] Solicitando dados do jogador ao servidor^0")
    end
end)

-- LIMPAR LOGS AO SAIR DO RESOURCE
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        activeLogs = {}
        if Config.Debug then
            print("^3[Itz-CombatLog]^0 Logs limpos ao parar o resource")
        end
    end
end)

-- DEBUG: Mostrar logs ativos
if Config.Debug then
    Citizen.CreateThread(function()
        while true do
            Wait(30000)
            local count = 0
            for _ in pairs(activeLogs) do
                count = count + 1
            end
            if count > 0 then
                print(string.format("^3[Itz-CombatLog]^0 Logs ativos: ^2%d^0", count))
            end
        end
    end)
end
