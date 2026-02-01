local playerTempData = {}

local function GetPlayerIDs(source)
    local discordId = GetPlayerIdentifierByType(source, 'discord')
    local steamId = GetPlayerIdentifierByType(source, 'steam')
    
    if not discordId then discordId = "NULL" end
    if not steamId then steamId = "NULL" end
    
    return {
        discord = discordId,
        steam = steamId,
    }
end

local function SendWebhookLog(webhookData)
    if not Config.Webhook.enabled then 
        if Config.Debug then
            print("^3[Itz-CombatLog]^0 Webhook desativado no config")
        end
        return 
    end
    
    local embed = {
        {
            ["title"] = "🚨 Combat-Log",
            ["color"] = 15158332, -- Cor vermelha
            ["fields"] = {
                {
                    ["name"] = "👤 Player",
                    ["value"] = webhookData.playerName,
                    ["inline"] = true
                },
                {
                    ["name"] = "🆔 ID",
                    ["value"] = tostring(webhookData.playerId),
                    ["inline"] = true
                },
                {
                    ["name"] = "❌ Reason",
                    ["value"] = webhookData.reason,
                    ["inline"] = false
                },
                {
                    ["name"] = "🕐 Time",
                    ["value"] = webhookData.time,
                    ["inline"] = true
                },
                {
                    ["name"] = "📍 Location",
                    ["value"] = string.format("X: %.2f, Y: %.2f, Z: %.2f", 
                        webhookData.coords.x, 
                        webhookData.coords.y, 
                        webhookData.coords.z
                    ),
                    ["inline"] = false
                },
            },
            ["footer"] = {
                ["text"] = "Itz-CombatLog System",
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }
    }
    
    -- Adiciona identificadores se configurado
    if Config.ShowIdentifiers then
        if Config.ShowIdentifiers.discord and webhookData.identifiers.discord ~= "NULL" then
            table.insert(embed[1].fields, {
                ["name"] = "Discord",
                ["value"] = webhookData.identifiers.discord,
                ["inline"] = true
            })
        end
        
        if Config.ShowIdentifiers.steam and webhookData.identifiers.steam ~= "NULL" then
            table.insert(embed[1].fields, {
                ["name"] = "Steam",
                ["value"] = webhookData.identifiers.steam,
                ["inline"] = true
            })
        end
    end
    
    PerformHttpRequest(Config.Webhook.url, function(err, text, headers) 
        if Config.Debug then
            print("^2[Itz-CombatLog] Webhook enviado para Discord^0")
        end
    end, 'POST', json.encode({
        username = Config.Webhook.botName,
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

-- Registra dados do jogador ao logar
RegisterNetEvent('Itz-CombatLog:server:requestPlayerData', function()
    local src = source

    if Config.Debug then
        print(string.format("^3[Itz-CombatLog]^0 Carregando dados do jogador ID: ^2%s^0", src))
    end

    playerTempData[src] = {
        name = CLGetCharacterName(src),
        uid = CLGetCharId(src)
    }
    
    if Config.Debug and playerTempData[src] then
        print(string.format("^2[Itz-CombatLog]^0 Dados carregados: ^2%s^0 (UID: ^2%s^0)", 
            playerTempData[src].name or "NULL", 
            playerTempData[src].uid or "NULL"
        ))
    end
end)

-- Comando de debug para testar o sistema
RegisterCommand('combatlogdebug', function(source, args)
    local src = tonumber(args[1]) or source
    
    print(string.format("^3[Itz-CombatLog]^0 Testando combat-log para ID: ^2%s^0", src))
    
    if not playerTempData[src] then
        print('^1[Itz-CombatLog] Jogador não possui dados carregados!^0')
        print('^3[Itz-CombatLog] Use /loadcombatlog primeiro ou aguarde o jogador logar^0')
        return
    end
    
    local identifiers = GetPlayerIDs(src)
    local logArray = {}
    
    CLGetCharData(playerTempData[src].uid, function(data)
        if not data then
            print('^1[Itz-CombatLog] Falha ao obter dados do personagem!^0')
            return
        end
        
        logArray = {
            src = src,
            name = Config.ShowICName and playerTempData[src].name or GetPlayerName(src),
            identifiers = identifiers,
            coords = vector3(data.coords.x, data.coords.y, data.coords.z),
            outfit = data.outfit,
            date = os.date("%d/%m/%Y %H:%M:%S"),
            reason = args[2] or 'Debug Test - Exiting'
        }
        
        print(string.format("^2[Itz-CombatLog] Enviando log para todos os clientes^0"))
        print(string.format("^2[Itz-CombatLog] Nome: %s | ID: %s^0", logArray.name, logArray.src))
        print(string.format("^2[Itz-CombatLog] Coords: X=%.2f, Y=%.2f, Z=%.2f^0", 
            logArray.coords.x, logArray.coords.y, logArray.coords.z))
        
        -- Envia para todos os clientes
        TriggerClientEvent('Itz-CombatLog:client:receiveLogData', -1, logArray)
        
        -- Envia para webhook
        SendWebhookLog({
            playerId = logArray.src,
            playerName = logArray.name,
            reason = logArray.reason,
            time = logArray.date,
            coords = logArray.coords,
            identifiers = logArray.identifiers
        })
        
        print('^2[Itz-CombatLog] Debug executado com sucesso!^0')
    end)
end, true) 

-- Evento quando jogador desconecta
AddEventHandler('playerDropped', function(reason)
    local src = source
    
    if Config.Debug then
        print(string.format("^3[Itz-CombatLog]^0 Jogador ID ^2%s^0 desconectando: ^1%s^0", src, reason))
    end
    
    if not playerTempData[src] then 
        if Config.Debug then
            print("^1[Itz-CombatLog] Jogador não possui dados carregados (não estava logado)^0")
        end
        return 
    end
    
    local identifiers = GetPlayerIDs(src)
    local logArray = {}
    
    CLGetCharData(playerTempData[src].uid, function(data)
        if not data then
            if Config.Debug then
                print("^1[Itz-CombatLog] Falha ao obter dados do personagem do banco^0")
            end
            playerTempData[src] = nil
            return
        end
        
        logArray = {
            src = src,
            name = Config.ShowICName and playerTempData[src].name or GetPlayerName(src),
            identifiers = identifiers,
            coords = vector3(data.coords.x, data.coords.y, data.coords.z),
            outfit = data.outfit,
            date = os.date("%d/%m/%Y %H:%M:%S"),
            reason = reason
        }
        
        if Config.Debug then
            print(string.format("^2[Itz-CombatLog] Criando log de combat para: %s (ID: %s)^0", logArray.name, logArray.src))
            print(string.format("^2[Itz-CombatLog] Coords: X=%.2f, Y=%.2f, Z=%.2f^0", 
                logArray.coords.x, logArray.coords.y, logArray.coords.z))
        end
        
        -- Envia para todos os clientes
        TriggerClientEvent('Itz-CombatLog:client:receiveLogData', -1, logArray)
        
        -- Envia para webhook
        SendWebhookLog({
            playerId = logArray.src,
            playerName = logArray.name,
            reason = logArray.reason,
            time = logArray.date,
            coords = logArray.coords,
            identifiers = logArray.identifiers
        })
        
        -- Limpa dados temporários
        playerTempData[src] = nil
        
        -- print(string.format('^2[Itz-CombatLog]^0 Jogador ^2%s^0 (ID: ^2%s^0) desconectou: ^1%s^0', 
        --     logArray.name, 
        --     logArray.src, 
        --     reason
        -- ))
    end)
end)

-- DEBUG: Mostrar jogadores com dados carregados
if Config.Debug then
    Citizen.CreateThread(function()
        while true do
            Wait(60000) -- A cada 60 segundos
            local count = 0
            for _ in pairs(playerTempData) do
                count = count + 1
            end
            print(string.format("^3[Itz-CombatLog]^0 Jogadores com dados carregados: ^2%d^0", count))
        end
    end)
end
