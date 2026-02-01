Config = {}

-- Available languages: pt, en, es, de, tr, fr, it, pl
Config.Language = "pt"

-- Mostrar nome IC (in-character) ou nome Steam/CFX
Config.ShowICName = true

-- Show player identifiers
Config.ShowIdentifiers = {
    discord = true, -- Show Discord ID 
    steam = true,   -- Show Steam ID 
}

-- Time until logs are deleted (in minutes)
Config.LogDeletionTime = 3

-- WEBHOOK DISCORD
Config.Webhook = {
    enabled = true, -- Enable/Disable webhook
    url = "https://discord.com/api/webhooks/1460755077299048602/4AnW8yd3dYzuuUpM4_5TKiI_g4ilJSCYKL13uwcQMWpjYZObIwPVpBuApdm8rSDS10HW", -- Paste your Discord Webhook URL here.
    botName = "Itz Combat-Log", -- Name that will appear on Discord
    avatarUrl = "", -- Avatar image URL (optional)
}

-- Display settings
Config.Display = {
    maxDistance = 50.0,      -- Maximum distance to display logs (meters)
    showIdentifiersDistance = 10.0, -- Distance to display IDs (meters)
    textScale = 0.35,        -- Text size (0.1 - 1.0)
    heightOffset = 1.5,      -- Text height above the ground
    lineSpacing = 0.15,      -- Line spacing
}

-- Custom Colors
Config.Colors = {
    timeout = "~o~",   -- Orange
    crashed = "~r~",   -- Red
    exiting = "~b~",   -- Blue
    kicked = "~p~",    -- Purple
    other = "~y~",     -- Yellow
}

-- Custom Icons (usando caracteres simples para compatibilidade)
Config.Icons = {
    timeout = "[T]",    -- Timeout
    crashed = "[!]",    -- Crashed
    exiting = "[X]",    -- Exiting
    kicked = "[K]",     -- Kicked
    other = "[-]",      -- Other
}

-- Notify
Config.Notifications = {
    position = "top-right", -- Notify Position
    duration = 3000,        -- Duration in milliseconds
}

-- DEBUG MODE
Config.Debug = false -- Enables debug messages in the console.

-- Permissions
Config.Permissions = {
    useDebugCommand = false, -- true = everyone can use | false = only admins
}

-- SISTEMA ATIVA AUTOMATICAMENTE (NEW)
Config.AutoEnable = false -- true = sistema ativa automaticamente ao entrar | false = precisa usar /cl
