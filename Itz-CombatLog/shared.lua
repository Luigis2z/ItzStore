local Framework = GetResourceState('vorp_core') == 'started' and 'VORP' or (GetResourceState('rsg-core') == 'started' and 'RSG' or false)

if IsDuplicityVersion() then
    if Framework == 'VORP' then
        local VorpCore = exports.vorp_core:GetCore()
        print('^3[^2'..GetCurrentResourceName()..'^3] ^5VORP Framework Detectado e Carregado!^0')
        
        function CLGetCharacterName(src)
            local Character = VorpCore.getUser(src)?.getUsedCharacter
            if not Character then return 'Not Logged In' end
            return Character.firstname..' '..Character.lastname
        end

        function CLGetCharId(src)
            local Character = VorpCore.getUser(src)?.getUsedCharacter
            if not Character then return false end
            return Character.charIdentifier
        end

        function CLGetCharData(uid, cb)
            local function ConvertTable(comps, compTints)
                local NewComps = {}

                for k, comp in pairs(comps) do
                    NewComps[k] = { comp = comp, tint0 = 0, tint1 = 0, tint2 = 0, palette = 0 }

                    if compTints and compTints[k] and compTints[k][tostring(comp)] then
                        local compTint = compTints[k][tostring(comp)]
                        NewComps[k].tint0 = compTint.tint0 or 0
                        NewComps[k].tint1 = compTint.tint1 or 0
                        NewComps[k].tint2 = compTint.tint2 or 0
                        NewComps[k].palette = compTint.palette or 0
                    end
                end

                return NewComps
            end

            exports['oxmysql']:execute('SELECT * FROM `characters` WHERE charidentifier = ?', {uid}, function(result)
                if not result[1] then return cb(false) end

                local components = ConvertTable(json.decode(result[1].compPlayer), json.decode(result[1].compTints))

                cb({
                    outfit = {
                        skin = json.decode(result[1].skinPlayer),
                        components = components,
                    },
                    coords = json.decode(result[1].coords)
                })
            end)
        end
        
    elseif Framework == 'RSG' then
        print('^3[^2'..GetCurrentResourceName()..'^3] ^5RSG Framework Detectado e Carregado!^0')
        local RSGCore = exports['rsg-core']:GetCoreObject()
        
        function CLGetCharacterName(src)
            local Player = RSGCore.Functions.GetPlayer(src)
            if not Player then return 'Not Logged In' end
            return Player.PlayerData.charinfo.firstname.. ' '..Player.PlayerData.charinfo.lastname
        end

        function CLGetCharId(src)
            local Player = RSGCore.Functions.GetPlayer(src)
            if not Player then return 'Not Logged In' end
            return Player.PlayerData.citizenid
        end

        function CLGetCharData(uid, cb)
            exports['oxmysql']:execute('SELECT * FROM `playerskins` WHERE citizenid = ?', {uid}, function(result)
                if not result[1] then return cb(false) end
                exports['oxmysql']:execute('SELECT * FROM `players` WHERE citizenid = ?', {uid}, function(result2)
                    if not result2[1] then return cb(false) end
                    cb({
                        outfit = {
                            skin = json.decode(result[1].skin),
                            clothes = json.decode(result[1].clothes),
                        },
                        coords = json.decode(result2[1].position)
                    })
                end)
            end)
        end
    else
        print('^1[^2'..GetCurrentResourceName()..'^1] ERRO: Nenhum Framework detectado! (VORP/RSG)^0')
    end
    
else
    if Framework == 'VORP' then
        RegisterNetEvent('vorp:SelectedCharacter', function()
            TriggerServerEvent('Itz-CombatLog:server:requestPlayerData')
        end)

    elseif Framework == 'RSG' then
        RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function()
            TriggerServerEvent('Itz-CombatLog:server:requestPlayerData')
        end)

    else
        Citizen.CreateThread(function()
            while true do
                print('^1[^2'..GetCurrentResourceName()..'^1] ERRO: Framework não encontrado!^0')
                Citizen.Wait(10000)
            end
        end)
    end
end

function CLLang(key, suItz)
    local translate = Config.Locale[Config.Language][key] and Config.Locale[Config.Language][key] or 'Locale ['..key..'] não existe'
    suItz = suItz and suItz or {}
    
    for k, v in pairs(suItz) do
        local templateToFind = '%${' .. k .. '}'
        local safeValue = tostring(v):gsub("%%", "%%%%")
        translate = translate:gsub(templateToFind, safeValue)
    end
    
    translate = tostring(translate):gsub("%%%%", "%%")
    return tostring(translate)
end

-- Função de notificação
function CLNotify(data)
    local text = data.text
    local time = data.time or 5000  
    local type = data.type 
    local src = data.src

    if IsDuplicityVersion() then
        -- Server Side
        if Framework == "RSG" then
            TriggerClientEvent('ox_lib:notify', src, { 
                title = text, 
                type = type, 
                duration = time 
            })
        elseif Framework == "VORP" then
            TriggerClientEvent("vorp:TipBottom", src, text, time, type)
        end
    else
        -- Client Side
        if Framework == "RSG" then
            TriggerEvent('ox_lib:notify', { 
                title = text, 
                type = type, 
                duration = time 
            })
        elseif Framework == "VORP" then
            TriggerEvent("vorp:TipBottom", text, time, type)
        end
    end
end
