--[[
Leaked by /printed
]]

local runtimeState = {}

local function createGeneralizedIterator(iteratorFunction, iteratorState, iteratorControl)
    if type(iteratorFunction) ~= "function" then
        local mt = getmetatable(iteratorFunction)

        if type(mt) == "table" and mt.__iter then
            iteratorFunction, iteratorState, iteratorControl = mt.__iter(iteratorFunction)
        elseif type(iteratorFunction) == "table" then
            iteratorFunction, iteratorState, iteratorControl = next, iteratorFunction, nil
        end
    end

    return function()
        local iterationResults = table.pack(iteratorFunction(iteratorState, iteratorControl))

        if iterationResults[1] == nil then
            return false
        end

        iteratorControl = iterationResults[1]

        return true, table.unpack(iterationResults, 1, iterationResults.n)
    end
end

runtimeState.ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
runtimeState.StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

runtimeState.ReplicatedStorage:WaitForChild("Packages")

runtimeState.Datas = runtimeState.ReplicatedStorage:WaitForChild("Datas")
runtimeState.Shared = runtimeState.ReplicatedStorage:WaitForChild("Shared")
runtimeState.Utils = runtimeState.ReplicatedStorage:WaitForChild("Utils")
runtimeState.Animals = require(runtimeState.Datas:WaitForChild("Animals"))

require(runtimeState.Shared:WaitForChild("Animals"))

runtimeState.NumberUtils = require(runtimeState.Utils:WaitForChild("NumberUtils"))
runtimeState.BaseSkins = require(runtimeState.ReplicatedStorage.Shared.BaseSkins)
runtimeState.ReplicatedStorage2 = game:GetService("ReplicatedStorage")

require(runtimeState.ReplicatedStorage2.Shared.BrainrotAssets)

runtimeState.BrainrotSizes = runtimeState.ReplicatedStorage2:FindFirstChild("BrainrotSizes")

runtimeState.BrainrotSizes = runtimeState.BrainrotSizes or {}

runtimeState.isMatchmakingActive = false
runtimeState.matchmakingQueueSize = 0

if not request then
    if syn and syn.request then
        request = syn.request
    else
        if not http_request then
            warn("⚠️ 'request' function not available!")

            return
        end

        request = http_request
    end
end

if WebSocket and type(WebSocket.connect) == "function" then
    runtimeState.isWebSocketSupported = true
else
    runtimeState.isWebSocketSupported = false
    print("⚠️ WebSocket NO disponible, usando polling cada 10 segundos")
end

runtimeState.pvpListings = {}
runtimeState.tradeListings = {}
runtimeState.wealthLeaderboard = {}

runtimeState.isSocketConnected = false
runtimeState.isMainMenuOpen = false
runtimeState.isPvpFinderOpen = false
runtimeState.isTradeFinderOpen = false
runtimeState.isItemSelectionOpen = false
runtimeState.isLeaderboardOpen = false
runtimeState.isPremiumWindowOpen = false

runtimeState.BrainrotAssets = require(game:GetService("ReplicatedStorage").Shared.BrainrotAssets)
runtimeState.cachedAnimalAssets = {}

SECRET_KEY = "Zl2026ontopniggers"
VALIDATION_MESSAGES = {
    "Hola",
    "ZL",
    "OnTop",
    "Prueba",
}

runtimeState.xorEncodePayload = function(plaintext)
    local encodedBytes = {}

    for i = 1, #plaintext do
        local result3 = string.byte(SECRET_KEY, (i - 1) % #SECRET_KEY + 1)

        encodedBytes[i] = bit32.bxor(string.byte(plaintext, i), result3)
    end

    return encodedBytes
end
runtimeState.bytesToHex = function(bytes)
    local text3 = ""

    for i2 = 1, #bytes do
        text3 ..= string.format("%02x", bytes[i2])
    end

    return text3
end
runtimeState.createAuthenticationPadding = function(length)
    local paddingCharacters = {}

    for i3 = 1, length do
        local result4 = math.random(1, 31)

        paddingCharacters[i3] = string.sub("!@#$%^&*()_+=-[]{};:'\",.<>/?\\|`", result4, result4)
    end

    return table.concat(paddingCharacters)
end
runtimeState.createAuthenticationToken = function()
    local now2 = os.time()
    local result5 = runtimeState.xorEncodePayload(
        VALIDATION_MESSAGES[math.random(1, #VALIDATION_MESSAGES)]
            .. "|"
            .. now2
            .. "|"
            .. LocalPlayer.UserId
            .. "|"
            .. LocalPlayer.Name
    )
    local result6 = runtimeState.bytesToHex(result5)
    local authenticationPadding = runtimeState.createAuthenticationPadding(math.random(5, 10))
    local authenticationPadding2 = runtimeState.createAuthenticationPadding(math.random(5, 10))
    local result7 = math.random(1, 3)
    local formattedText

    if result7 == 1 then
        formattedText = authenticationPadding .. "##HEX##" .. result6 .. authenticationPadding2
    elseif result7 == 2 then
        formattedText = result6 .. "##HEX##" .. authenticationPadding .. authenticationPadding2
    else
        formattedText = authenticationPadding .. authenticationPadding2 .. "##HEX##" .. result6
    end

    return formattedText
end

runtimeState.isSocketAuthenticated = false

runtimeState.authenticateSocket = function()
    if not runtimeState.socketConnection or not runtimeState.isSocketConnected then
        print("❌ [z] Falla: WebSocket no conectado")

        return false
    end

    local key = runtimeState.createAuthenticationToken()

    if not key or key == "" then
        print("❌ Error: Key de  vacía")

        return false
    end

    local Send = runtimeState.socketConnection.Send or runtimeState.socketConnection.send

    if not Send then
        print("❌ Error: WebSocket no tiene método Send/send")

        return false
    end

    local isEnabled = false
    local isEnabled2 = false
    local formattedText2
    local isActive
    local signalConnection

    signalConnection = runtimeState.socketConnection.OnMessage:Connect(function(value47)
        local result8 = value47:gsub("[%z\1-\31]", ""):gsub("^%s*(.-)%s*$", "%1")

        isActive = result8

        local ok, result = pcall(function()
            return HttpService:JSONDecode(result8)
        end)

        if not ok then
            formattedText2 = "JSON inválido: " .. tostring(result8):sub(1, 100)
            print("❌ Error decodificando:", formattedText2)
            isEnabled = true
            isEnabled2 = false

            if signalConnection then
                signalConnection:Disconnect()
            end

            return
        end

        if result and result.type == "handshake_response" then
            if result.success then
                print("✅ Éxito -autenticado")
                isEnabled2 = true
                runtimeState.isSocketAuthenticated = true
            else
                formattedText2 = result.error or "Error desconocido del servidor"
                print("❌ Servidor rechazó:", formattedText2)
                isEnabled2 = false
                runtimeState.isSocketAuthenticated = false
            end

            isEnabled = true

            if signalConnection then
                signalConnection:Disconnect()
            end
        elseif result and result.type == "error" then
            formattedText2 = "Servidor envió error: " .. (result.error or "unknown")
            print("❌ Error del servidor:", formattedText2)
            isEnabled = true
            isEnabled2 = false

            if signalConnection then
                signalConnection:Disconnect()
            end
        elseif result and result.type then
            print(
                "⚠️ Respuesta inesperada tipo: "
                    .. tostring(result.type)
                    .. ", esperando handshake_response"
            )
        else
            print("⚠️ Respuesta sin tipo: " .. tostring(result8):sub(1, 80))
        end
    end)

    local json = HttpService:JSONEncode({
        type = "handshake",
        key = key,
    })

    print("Enviando...")

    local function sendAuthenticationPacket()
        Send(runtimeState.socketConnection, json)
    end

    local ok2, result2 = pcall(sendAuthenticationPacket)

    if not ok2 then
        print("❌  Error enviando mensaje:", result2)

        if signalConnection then
            signalConnection:Disconnect()
        end

        return false
    end

    print("Mensaje enviado, esperando respuesta...")

    local counter = 0

    while not isEnabled and counter < 50 do
        task.wait(0.1)
        counter += 1

        if counter % 10 == 0 then
            print("Esperando... " .. counter / 10 .. "s")
        end
    end

    if isEnabled then
        return isEnabled2
    end

    formattedText2 = "Timeout - Sin respuesta del servidor después de 5 segundos"
    print("❌ [HANDSHAKE] " .. formattedText2)

    if isActive then
        print("   Última respuesta recibida: " .. tostring(isActive):sub(1, 200))
    else
        print("   No se recibió ninguna respuesta del servidor")
    end

    if signalConnection then
        signalConnection:Disconnect()
    end

    return false
end

runtimeState.chatCallbacks = {}

registerChatCallback = function(userId2, callback)
    if not userId2 then
        return
    end

    local textValue = tostring(userId2)

    runtimeState.chatCallbacks[textValue] = callback
    userId2.Destroying:Connect(function()
        runtimeState.chatCallbacks[textValue] = nil
    end)
end
getChatCallback = function(userId3)
    if userId3 then
        return runtimeState.chatCallbacks[tostring(userId3)]
    end

    return nil
end

runtimeState.playerRankCache = {}
runtimeState.playerRankCacheTime = 0

runtimeState.getPlayerLeaderboardRank = function(userId4)
    if runtimeState.playerRankCache[userId4] and tick() - runtimeState.playerRankCacheTime < 60 then
        return runtimeState.playerRankCache[userId4]
    end

    runtimeState.playerRankCache = {}

    local i22

    for i4, value in ipairs(topRichList) do
        if value.userId ~= userId4 then
            runtimeState.playerRankCache[value.userId] = i4

            continue
        end

        i22 = i4
        runtimeState.playerRankCacheTime = tick()

        return i22
    end

    runtimeState.playerRankCacheTime = tick()

    return i22
end
runtimeState.formatRankBadge = function(rank)
    if not rank or rank <= 0 then
        return "", nil
    end

    local formattedText3, result9

    if rank == 1 then
        formattedText3 = " 🥇 #1"
        result9 = Color3.fromRGB(255, 255, 255)
    elseif rank == 2 then
        formattedText3 = " 🥈 #2"
        result9 = Color3.fromRGB(192, 192, 192)
    elseif rank == 3 then
        formattedText3 = " 🥉 #3"
        result9 = Color3.fromRGB(205, 127, 50)
    else
        formattedText3 = " #" .. rank
        result9 = Color3.fromRGB(255, 215, 0)
    end

    return formattedText3, result9
end
runtimeState.updatePlayerStatusLabel = function(label, displayName, userId5)
    if not label or not displayName then
        return
    end

    task.spawn(function()
        local playerLeaderboardRank = runtimeState.getPlayerLeaderboardRank(userId5)
        local result10, textColor3 = runtimeState.formatRankBadge(playerLeaderboardRank)

        if not result10 then
            label.Text = displayName
            label.TextColor3 = Color3.fromRGB(255, 215, 0)
        elseif result10 == "" then
            label.Text = displayName
            label.TextColor3 = Color3.fromRGB(255, 215, 0)

            return
        else
            label.Text = displayName .. result10

            if textColor3 then
                label.TextColor3 = textColor3
            end
        end
    end)
end

runtimeState.isPremiumMember = false
runtimeState.premiumExpirationTime = 0

runtimeState.getListingCooldownDuration = function()
    return 1
end
runtimeState.parseMembershipDuration = function(durationText)
    if durationText then
        if durationText ~= "" then
            local text4 = string.lower(string.gsub(durationText, "%s+", ""))
            local result11 = string.match(text4, "(%d+)d")
            local result12 = string.match(text4, "(%d+)h")
            local result13 = string.match(text4, "(%d+)m")
            local counter2 = 0

            if result11 then
                counter2 += tonumber(result11) * 86400
            end

            if result12 then
                counter2 += tonumber(result12) * 3600
            end

            if result13 then
                counter2 += tonumber(result13) * 60
            end

            if counter2 == 0 and string.find(text4, "expired") then
                return 0
            end

            return counter2
        end
    end

    return 0
end
runtimeState.refreshPremiumMembership = function()
    local ok3, result14 = pcall(function()
        return request({
            Url = "https://raw.githubusercontent.com/xspeedHub0/AutoJoinerAccess/refs/heads/main/users.txt",
            Method = "GET",
            Headers = {
                ["Cache-Control"] = "no-cache",
            },
        })
    end)

    if not ok3 or not result14 or result14.StatusCode ~= 200 then
        return false
    end

    local Body = result14.Body

    if not Body or Body == "" then
        return false
    end

    local text5 = string.lower(LocalPlayer.Name)

    for match in string.gmatch(Body, "[^\r\n]+") do
        local result142 = string.gsub(match, "^%s*(.-)%s*$", "%1")
        local result15, result16, result17 = string.match(result142, "^([^=]+)=([^#]+)#(%d+)$")

        if not result15 then
            result15, result16 = string.match(result142, "^([^=]+)=([^#]+)$")
        end

        if not result15 or not result16 then
            continue
        end

        local text6 = string.lower(string.gsub(result15, "^%s*(.-)%s*$", "%1"))
        local result18 = string.gsub(result16, "^%s*(.-)%s*$", "%1")

        if text6 ~= text5 then
            continue
        end

        if result17 and tonumber(result17) then
            local premiumExpirationTime2 = tonumber(result17)

            if os.time() <= premiumExpirationTime2 then
                runtimeState.isPremiumMember = true
                runtimeState.premiumExpirationTime = premiumExpirationTime2
                runtimeState.Name = LocalPlayer.Name

                local offset = premiumExpirationTime2 - os.time()
                local text7

                if offset >= 86400 then
                    text7 = string.format("%dd", math.floor(offset / 86400))
                elseif offset >= 3600 then
                    text7 = string.format("%dh", math.floor(offset / 3600))
                else
                    text7 = string.format("%dm", math.floor(offset / 60))
                end

                showNotification(
                    "👑 Premium Activo",
                    string.format("Bienvenido %s! Premium por %s", LocalPlayer.Name, text7),
                    5
                )

                return true
            end

            local result19 = runtimeState.parseMembershipDuration(result18)

            if result19 > 0 then
                runtimeState.isPremiumMember = true
                runtimeState.premiumExpirationTime = os.time() + result19
                runtimeState.Name = LocalPlayer.Name

                local text8

                if result19 >= 86400 then
                    text8 = string.format("%dd", math.floor(result19 / 86400))
                elseif result19 >= 3600 then
                    text8 = string.format("%dh", math.floor(result19 / 3600))
                else
                    text8 = string.format("%dm", math.floor(result19 / 60))
                end

                showNotification(
                    "👑 Premium Activo",
                    string.format(
                        "Bienvenido %s! Premium por %s (renovado)",
                        LocalPlayer.Name,
                        text8
                    ),
                    5
                )

                return true
            end
        end

        local result20 = runtimeState.parseMembershipDuration(result18)

        if not (result20 > 0) then
            runtimeState.isPremiumMember = false
            runtimeState.premiumExpirationTime = 0
            showNotification(
                "⚠️ Premium Expirado",
                "Tu premium ha expirado. Renueva para seguir usando todas las funciones.",
                5,
                true
            )

            return false
        end

        runtimeState.isPremiumMember = true
        runtimeState.premiumExpirationTime = os.time() + result20
        runtimeState.Name = LocalPlayer.Name

        local text9

        if result20 >= 86400 then
            text9 = string.format("%dd", math.floor(result20 / 86400))
        elseif result20 >= 3600 then
            text9 = string.format("%dh", math.floor(result20 / 3600))
        else
            text9 = string.format("%dm", math.floor(result20 / 60))
        end

        showNotification(
            "👑 Premium Activo",
            string.format("Bienvenido %s! Premium por %s", LocalPlayer.Name, text9),
            5
        )

        return true
    end

    runtimeState.isPremiumMember = false
    runtimeState.premiumExpirationTime = 0

    return false
end

task.spawn(function()
    task.wait(2)
    runtimeState.refreshPremiumMembership()

    while true do
        task.wait(300)

        if runtimeState.isPremiumMember then
            if
                runtimeState.premiumExpirationTime > 0
                and runtimeState.premiumExpirationTime <= os.time()
            then
                runtimeState.isPremiumMember = false
                showNotification(
                    "⚠️ Premium Expirado",
                    "Tu premium ha expirado durante la sesión.",
                    5,
                    true
                )

                continue
            end
        end

        if not runtimeState.isPremiumMember then
            runtimeState.refreshPremiumMembership()
        end
    end
end)

runtimeState.recentPremiumListings = {}
runtimeState.premiumUsernames = {}

runtimeState.refreshPremiumUserList = function()
    local ok4, result21 = pcall(function()
        return request({
            Url = "https://raw.githubusercontent.com/xspeedHub0/AutoJoinerAccess/refs/heads/main/users.txt",
            Method = "GET",
            Headers = {
                ["Cache-Control"] = "no-cache",
            },
        })
    end)

    if ok4 and result21 and result21.StatusCode == 200 then
        local Body2 = result21.Body

        if Body2 then
            runtimeState.premiumUsernames = {}

            for match2 in string.gmatch(Body2, "[^\r\n]+") do
                local result212 =
                    string.match(string.gsub(match2, "^%s*(.-)%s*$", "%1"), "^([^=]+)=")

                if result212 then
                    runtimeState.premiumUsernames[string.lower(
                        string.gsub(result212, "^%s*(.-)%s*$", "%1")
                    )] =
                        true
                end
            end
        end
    end
end
runtimeState.isPremiumUsername = function(username2)
    if not username2 or username2 == "" then
        return false
    end

    if not runtimeState.premiumUsernames then
        runtimeState.premiumUsernames = {}
    end

    return runtimeState.premiumUsernames[string.lower(username2)] == true
end
runtimeState.rememberPremiumListing = function(username3)
    if username3 then
        if username3 ~= "" then
            if not runtimeState.isPremiumUsername(username3) then
                return
            end

            if not runtimeState.recentPremiumListings then
                runtimeState.recentPremiumListings = {}
            end

            local now22 = tick()

            for i5 = #runtimeState.recentPremiumListings, 1, -1 do
                if runtimeState.recentPremiumListings[i5].expires < now22 then
                    table.remove(runtimeState.recentPremiumListings, i5)
                end
            end

            for i6, value2 in ipairs(runtimeState.recentPremiumListings) do
                if value2.username == username3 then
                    table.remove(runtimeState.recentPremiumListings, i6)

                    break
                end
            end

            table.insert(runtimeState.recentPremiumListings, 1, {
                username = username3,
                expires = now22 + 16,
            })

            return
        end
    end
end
runtimeState.mergePremiumListings = function(listings)
    if listings then
        if type(listings) == "table" then
            local now23 = tick()

            if runtimeState.recentPremiumListings then
                for i7 = #runtimeState.recentPremiumListings, 1, -1 do
                    if runtimeState.recentPremiumListings[i7].expires < now23 then
                        table.remove(runtimeState.recentPremiumListings, i7)
                    end
                end
            end

            local entries = {}
            local entries2 = {}

            for _, value3 in ipairs(listings) do
                if value3 then
                    if value3.username then
                        local isEnabled3 = false

                        if
                            runtimeState.isPremiumUsername(value3.username)
                            and runtimeState.recentPremiumListings
                        then
                            for _2, value4 in ipairs(runtimeState.recentPremiumListings) do
                                if value4.username == value3.username then
                                    isEnabled3 = true

                                    break
                                end
                            end
                        end

                        runtimeState.isPremiumUsername(value3.username)

                        if isEnabled3 then
                            table.insert(entries, value3)
                        else
                            table.insert(entries2, value3)
                        end
                    end
                end
            end

            local function compareListingTimestamps(firstListing, secondListing)
                return (firstListing.timestamp or 0) > (secondListing.timestamp or 0)
            end

            table.sort(entries, compareListingTimestamps)
            table.sort(entries2, function(value48, value49)
                return (value48.timestamp or 0) > (value49.timestamp or 0)
            end)

            local entries3 = {}

            for _3, value5 in ipairs(entries) do
                table.insert(entries3, value5)
            end

            for _4, value6 in ipairs(entries2) do
                table.insert(entries3, value6)
            end

            return entries3
        end
    end

    return {}
end
runtimeState.startPremiumListingRefresh = function()
    task.spawn(function()
        while true do
            task.wait(5)

            if runtimeState.recentPremiumListings then
                local now24 = tick()
                local isEnabled4 = false

                for i8 = #runtimeState.recentPremiumListings, 1, -1 do
                    if not (runtimeState.recentPremiumListings[i8].expires < now24) then
                        continue
                    end

                    table.remove(runtimeState.recentPremiumListings, i8)
                    isEnabled4 = true
                end

                if not isEnabled4 then
                    continue
                end

                if runtimeState.isPvpFinderOpen and runtimeState.parent11 then
                    runtimeState.pvpListings =
                        runtimeState.mergePremiumListings(runtimeState.pvpListings)
                    updatePlayersListIncremental()
                end

                if not runtimeState.isTradeFinderOpen or not runtimeState.parent12 then
                    continue
                end

                runtimeState.tradeListings =
                    runtimeState.mergePremiumListings(runtimeState.tradeListings)
                updateTradePlayersListIncremental()
            end
        end
    end)
end

runtimeState.startPremiumListingRefresh()
task.spawn(function()
    runtimeState.refreshPremiumUserList()

    while true do
        task.wait(300)
        runtimeState.refreshPremiumUserList()
    end
end)

runtimeState.updateMatchmakingButton = function()
    if not runtimeState.matchmakingButton or not runtimeState.matchmakingButton.Parent then
        return
    end

    if runtimeState.isMatchmakingActive then
        runtimeState.matchmakingButton.Text = "⏳ BUSCANDO ("
            .. runtimeState.matchmakingQueueSize
            .. ") - CANCELAR"
        runtimeState.matchmakingButton.BackgroundColor3 = Color3.fromRGB(255, 193, 7)
        runtimeState.matchmakingButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    else
        runtimeState.matchmakingButton.Text = "🎮 AUTO PVP MATCHMAKING"
        runtimeState.matchmakingButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        runtimeState.matchmakingButton.TextColor3 = Color3.fromRGB(100, 255, 100)
    end
end
runtimeState.leaveMatchmaking = function()
    if not runtimeState.isMatchmakingActive then
        return
    end

    if not runtimeState.socketConnection or not runtimeState.isSocketConnected then
        runtimeState.isMatchmakingActive = false
        runtimeState.updateMatchmakingButton()

        return
    end

    local Send2 = runtimeState.socketConnection.Send or runtimeState.socketConnection.send

    if Send2 then
        local json2 = HttpService:JSONEncode({
            type = "leave_matchmaking",
        })

        pcall(function()
            Send2(runtimeState.socketConnection, json2)
        end)
    end

    runtimeState.isMatchmakingActive = false
    runtimeState.matchmakingQueueSize = 0
    runtimeState.updateMatchmakingButton()
end
runtimeState.joinMatchmaking = function(selectedItem, itemType)
    if
        not runtimeState.socketConnection
        or not runtimeState.isSocketConnected
        or not runtimeState.isSocketAuthenticated
    then
        showNotification("❌ Error", "No hay conexión al servidor", 3, true)

        return false
    end

    if runtimeState.isMatchmakingActive then
        runtimeState.leaveMatchmaking()

        return false
    end

    if not selectedItem then
        showNotification("❌ Error", "Debes seleccionar un animal", 3, true)

        return false
    end

    local Send3 = runtimeState.socketConnection.Send or runtimeState.socketConnection.send

    if not Send3 then
        showNotification("❌ Error", "WebSocket no soporta envío", 3, true)

        return false
    end

    local json3 = HttpService:JSONEncode({
        type = "join_matchmaking",
        animal = selectedItem,
        animalData = itemType,
    })

    local function sendMatchmakingPacket()
        Send3(runtimeState.socketConnection, json3)
    end

    if not pcall(sendMatchmakingPacket) then
        showNotification("❌ Error", "Falló al entrar", 3, true)

        return false
    end

    runtimeState.isMatchmakingActive = true
    runtimeState.updateMatchmakingButton()
    showNotification(
        "🎮 Buscando",
        "Buscando oponente con " .. (itemType and itemType.displayName or selectedItem) .. "...",
        3
    )

    return true
end

runtimeState.zlChat = Instance.new("ScreenGui", game.CoreGui)

runtimeState.zlChat.Name = "ZLChat"
runtimeState.zlChat.ResetOnSpawn = false
runtimeState.zlChat.IgnoreGuiInset = true

runtimeState.pvPFinderButton = Instance.new("TextButton")

runtimeState.pvPFinderButton.Size = UDim2.new(0, 100, 0, 39)
runtimeState.pvPFinderButton.Position = UDim2.new(0.5, -5, 0, 10)
runtimeState.pvPFinderButton.Text = "PvP Finder"
runtimeState.pvPFinderButton.TextSize = 14
runtimeState.pvPFinderButton.Font = Enum.Font.GothamBold
runtimeState.pvPFinderButton.TextColor3 = Color3.fromRGB(255, 100, 100)
runtimeState.pvPFinderButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
runtimeState.pvPFinderButton.BackgroundTransparency = 0.25
runtimeState.pvPFinderButton.BorderSizePixel = 1
runtimeState.pvPFinderButton.Parent = runtimeState.zlChat

runtimeState.uiCorner = Instance.new("UICorner")

runtimeState.uiCorner.CornerRadius = UDim.new(0, 30)
runtimeState.uiCorner.Parent = runtimeState.pvPFinderButton

runtimeState.tradeFinderButton = Instance.new("TextButton")

runtimeState.tradeFinderButton.Size = UDim2.new(0, 100, 0, 39)
runtimeState.tradeFinderButton.Position = UDim2.new(0.5, 105, 0, 10)
runtimeState.tradeFinderButton.Text = "Trade Finder"
runtimeState.tradeFinderButton.TextSize = 14
runtimeState.tradeFinderButton.Font = Enum.Font.GothamBold
runtimeState.tradeFinderButton.TextColor3 = Color3.fromRGB(100, 200, 255)
runtimeState.tradeFinderButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
runtimeState.tradeFinderButton.BackgroundTransparency = 0.25
runtimeState.tradeFinderButton.BorderSizePixel = 1
runtimeState.tradeFinderButton.Parent = runtimeState.zlChat

runtimeState.uiCorner2 = Instance.new("UICorner")

runtimeState.uiCorner2.CornerRadius = UDim.new(0, 30)
runtimeState.uiCorner2.Parent = runtimeState.tradeFinderButton

runtimeState.parent16 = Instance.new("Frame")

runtimeState.parent16.Size = UDim2.new(0, 340, 0, 200)
runtimeState.parent16.Position = UDim2.new(0.5, -170, 0, 54)
runtimeState.parent16.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
runtimeState.parent16.BackgroundTransparency = 0.25
runtimeState.parent16.BorderSizePixel = 0
runtimeState.parent16.Visible = false
runtimeState.parent16.Parent = runtimeState.zlChat

runtimeState.parent17 = Instance.new("ScrollingFrame")

runtimeState.parent17.Size = UDim2.new(1, -10, 1, -45)
runtimeState.parent17.Position = UDim2.new(0, 5, 0, 5)
runtimeState.parent17.CanvasSize = UDim2.new(0, 0, 0, 0)
runtimeState.parent17.ScrollBarThickness = 3
runtimeState.parent17.BackgroundTransparency = 1
runtimeState.parent17.BorderSizePixel = 0
runtimeState.parent17.AutomaticCanvasSize = Enum.AutomaticSize.Y
runtimeState.parent17.ScrollingDirection = Enum.ScrollingDirection.Y
runtimeState.parent17.Parent = runtimeState.parent16

runtimeState.uiListLayout = Instance.new("UIListLayout")

runtimeState.uiListLayout.Padding = UDim.new(0, 3)
runtimeState.uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
runtimeState.uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
runtimeState.uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
runtimeState.uiListLayout.Parent = runtimeState.parent17

runtimeState.textBox = Instance.new("TextBox")

runtimeState.textBox.Size = UDim2.new(1, -65, 0, 35)
runtimeState.textBox.Position = UDim2.new(0, 5, 1, -40)
runtimeState.textBox.PlaceholderText = "Message..."
runtimeState.textBox.Text = ""
runtimeState.textBox.TextSize = 12
runtimeState.textBox.TextColor3 = Color3.new(1, 1, 1)
runtimeState.textBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
runtimeState.textBox.BorderSizePixel = 0
runtimeState.textBox.ClearTextOnFocus = false
runtimeState.textBox.Parent = runtimeState.parent16

runtimeState.sendButton = Instance.new("TextButton")

runtimeState.sendButton.Size = UDim2.new(0, 55, 0, 35)
runtimeState.sendButton.Position = UDim2.new(1, -60, 1, -40)
runtimeState.sendButton.Text = "Send"
runtimeState.sendButton.TextSize = 12
runtimeState.sendButton.TextColor3 = Color3.new(1, 1, 1)
runtimeState.sendButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
runtimeState.sendButton.BorderSizePixel = 0
runtimeState.sendButton.Parent = runtimeState.parent16
showNotification = function(title, message, duration)
    runtimeState.StarterGui:SetCore("SendNotification", {
        Title = title,
        Text = message,
        Duration = duration or 5,
    })
end

runtimeState.isInterfacePaused = false

runtimeState.parent18 = Instance.new("TextButton")

runtimeState.parent18.Size = UDim2.new(0, 40, 0, 39)
runtimeState.parent18.Position = UDim2.new(0.5, 215, 0, 10)
runtimeState.parent18.Text = "⏸"
runtimeState.parent18.TextSize = 16
runtimeState.parent18.Font = Enum.Font.GothamBold
runtimeState.parent18.TextColor3 = Color3.fromRGB(255, 215, 0)
runtimeState.parent18.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
runtimeState.parent18.BackgroundTransparency = 0.25
runtimeState.parent18.BorderSizePixel = 1
runtimeState.parent18.Parent = runtimeState.zlChat

runtimeState.uiCorner3 = Instance.new("UICorner")

runtimeState.uiCorner3.CornerRadius = UDim.new(0, 30)
runtimeState.uiCorner3.Parent = runtimeState.parent18

runtimeState.parent18.MouseButton1Click:Connect(function()
    runtimeState.isInterfacePaused = not runtimeState.isInterfacePaused

    local text = runtimeState.isInterfacePaused and "▶"

    runtimeState.parent18.Text = text or "⏸"
    runtimeState.parent18.TextColor3 = runtimeState.isInterfacePaused
            and Color3.fromRGB(100, 255, 100)
        or Color3.fromRGB(255, 215, 0)

    if not runtimeState.isInterfacePaused then
        task.spawn(function()
            if runtimeState.isPvpFinderOpen and updatePlayersListIncremental then
                updatePlayersListIncremental()
            end

            if runtimeState.isTradeFinderOpen and updateTradePlayersListIncremental then
                updateTradePlayersListIncremental()
            end
        end)
    end
end)

runtimeState.aquaticSettings = {
    Aquatic = "rbxassetid://100987404805977",
    ["Bunny Basket"] = "rbxassetid://103854752453800",
    Candy = "rbxassetid://95295980395057",
    Christmas = "rbxassetid://82581266228221",
    Cursed = "rbxassetid://103442397385310",
    Cyber = "rbxassetid://70704569365791",
    Diamond = "rbxassetid://129081602059395",
    Divine = "rbxassetid://123619895457714",
    Easter = "rbxassetid://101004973484528",
    Galaxy = "rbxassetid://106862562813227",
    Gingerbread = "rbxassetid://85315107374050",
    Gold = "rbxassetid://80252148814852",
    Halloween = "rbxassetid://78069578479722",
    Headless = "rbxassetid://127794717088326",
    ["John Pork"] = "rbxassetid://103526057900666",
    Lava = "rbxassetid://97577086368828",
    Lucky = "rbxassetid://99633507283702",
    Meowl = "rbxassetid://106055459107464",
    ["Pot of Gold"] = "rbxassetid://104285709377050",
    Radioactive = "rbxassetid://102411245785930",
    Rainbow = "rbxassetid://131742943178952",
    Octo = "rbxassetid://117203223532989",
    Rose = "rbxassetid://87697470314885",
    Skibidi = "rbxassetid://115813831981880",
    Spyder = "rbxassetid://119443420474301",
    Strawberry = "rbxassetid://121254385285365",
    Summer = "rbxassetid://121389162032475",
    Taco = "rbxassetid://109613830616820",
    Valentines = "rbxassetid://72064872429166",
    YinYang = "rbxassetid://123280721293513",
}
runtimeState.skinsSettings = {
    skins = nil,
    timestamp = 0,
}

runtimeState.saveOwnedSkinCache = function(skins)
    if not writefile then
        return
    end

    pcall(function()
        writefile("ZLChat_Skins.txt", HttpService:JSONEncode(skins))
    end)
end
runtimeState.loadOwnedSkinCache = function()
    if not readfile or not isfile then
        return nil
    end

    local ok5, result22 = pcall(function()
        if isfile("ZLChat_Skins.txt") then
            return HttpService:JSONDecode(readfile("ZLChat_Skins.txt"))
        end

        return nil
    end)

    if not ok5 or type(result22) ~= "table" then
        return nil
    end

    return result22
end
runtimeState.prepareSettingsForSkinScan = function()
    local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")

    if not PlayerGui then
        return false
    end

    local Settings = PlayerGui:FindFirstChild("Settings")

    if not Settings then
        return false
    end

    local Settings2 = Settings:FindFirstChild("Settings")

    if not Settings2 then
        return false
    end

    local Header = Settings2:FindFirstChild("Header")

    if not Header then
        return false
    end

    local Close = Header:FindFirstChild("Close")

    if not Close then
        return false
    end

    pcall(function()
        firesignal(Close.MouseButton1Click)
    end)
    pcall(function()
        firesignal(Close.Activated)
    end)

    return true
end
runtimeState.scanOwnedSkinButtons = function(container)
    local entries4 = {}
    local entries5 = {}

    for _5, descendant in ipairs(container:GetDescendants()) do
        if descendant:IsA("ImageButton") then
            if runtimeState.aquaticSettings[descendant.Name] and not entries5[descendant.Name] then
                entries5[descendant.Name] = true

                local Locked = descendant:FindFirstChild("Locked", true)

                if Locked == nil or Locked.Visible ~= true then
                    table.insert(entries4, {
                        name = descendant.Name,
                        image = runtimeState.aquaticSettings[descendant.Name],
                    })
                end
            end
        end
    end

    return entries4
end

getPlayerOwnedSkinsFromGUI = function(forceRefresh)
    if
        not forceRefresh
        and runtimeState.skinsSettings.skins
        and tick() - runtimeState.skinsSettings.timestamp < 300
    then
        return runtimeState.skinsSettings.skins
    end

    if not forceRefresh and not runtimeState.skinsSettings.skins then
        local skins2 = runtimeState.loadOwnedSkinCache()

        if skins2 then
            print("[Skins] Cargando desde archivo: " .. #skins2 .. " skins")
            runtimeState.skinsSettings.skins = skins2
            runtimeState.skinsSettings.timestamp = tick()

            return skins2
        end
    end

    local PlayerGui2 = LocalPlayer:FindFirstChild("PlayerGui")

    if not PlayerGui2 then
        return {}
    end

    local Settings3 = PlayerGui2:FindFirstChild("Settings")

    if not Settings3 then
        warn("[Skins] Settings no encontrado")

        return {}
    end

    local Settings22 = Settings3:FindFirstChild("Settings")

    if not Settings22 then
        warn("[Skins] Settings.Settings no encontrado")

        return {}
    end

    local isEnabled5 = false
    local result222, result23, result24 = ipairs(Settings22:GetDescendants())
    local generalizedIterator = createGeneralizedIterator(result222, result23, result24)

    while true do
        local result25 = table.pack(generalizedIterator())

        if not result25[1] then
            break
        end

        local result26 = result25[3]

        if result26:IsA("ImageButton") and runtimeState.aquaticSettings[result26.Name] then
            isEnabled5 = true

            break
        end
    end

    local skins3

    if isEnabled5 then
        skins3 = runtimeState.scanOwnedSkinButtons(Settings22)
    else
        local Visible = Settings22.Visible
        local Position = Settings22.Position
        local BackgroundTransparency = Settings22.BackgroundTransparency

        pcall(function()
            Settings22.Position = UDim2.new(0, 0, 0, -10000)
            Settings22.BackgroundTransparency = 1
        end)

        local entries6 = {}
        local result27, result28, result29 = ipairs(Settings22:GetDescendants())

        for _6, value7 in result27, result28, result29 do
            if value7:IsA("GuiObject") and value7.Visible then
                pcall(function()
                    entries6[value7] = true
                    value7.Visible = false
                end)
            end
        end

        if not Visible then
            runtimeState.prepareSettingsForSkinScan()

            local counter3 = 0

            while counter3 < 0.01 do
                local counter4 = 0
                local result30, result31, result32 = ipairs(Settings22:GetDescendants())

                for _7, value8 in result30, result31, result32 do
                    if value8:IsA("ImageButton") and runtimeState.aquaticSettings[value8.Name] then
                        counter4 += 1
                    end
                end

                if counter4 >= 5 then
                    break
                end

                task.wait(0.02)
                counter3 += 0.01
            end
        end

        skins3 = runtimeState.scanOwnedSkinButtons(Settings22)

        if not Visible then
            runtimeState.prepareSettingsForSkinScan()
        end

        pcall(function()
            Settings22.Position = Position
            Settings22.BackgroundTransparency = BackgroundTransparency
        end)

        local result33, result34, result35 = pairs(entries6)

        for index in result33, result34, result35 do
            if index and index.Parent then
                pcall(function()
                    index.Visible = true
                end)
            end
        end
    end

    runtimeState.skinsSettings.skins = skins3
    runtimeState.skinsSettings.timestamp = tick()
    runtimeState.saveOwnedSkinCache(skins3)

    return skins3
end

task.spawn(function()
    task.wait(0.1)
    pcall(function()
        getPlayerOwnedSkinsFromGUI()
    end)
end)

runtimeState.collectOwnedGear = function()
    local entries7 = {}
    local entries8 = {}
    local santaSSleighSettings = {
        ["Santa's Sleigh"] = "rbxassetid://106575011463424",
        ["Cupid's Wings"] = "rbxassetid://125592127726740",
        ["Witch's Broom"] = "rbxassetid://118466141203194",
        Waverider = "rbxassetid://125399512921257",
        ["Radioactive Airstrike"] = "rbxassetid://73753077277254",
        ["Yin Yang Lamp"] = "rbxassetid://106398585307279",
        ["Demon's Head"] = "rbxassetid://98312790037177",
        ["Lava Blaster"] = "rbxassetid://204508521",
        ["Blackhole Bomb"] = "rbxassetid://27295735",
    }
    local Backpack = LocalPlayer:FindFirstChild("Backpack")

    if Backpack then
        for _8, child in ipairs(Backpack:GetChildren()) do
            local Name2 = child.Name

            if child:IsA("Tool") and santaSSleighSettings[Name2] and not entries8[Name2] then
                entries8[Name2] = true
                table.insert(entries7, {
                    name = Name2,
                    image = santaSSleighSettings[Name2],
                    type = "gear",
                })
            end
        end
    else
        print("⚠️ Backpack no encontrado")
    end

    local Character = LocalPlayer.Character

    if Character then
        for _9, child2 in ipairs(Character:GetChildren()) do
            local Name22 = child2.Name

            if child2:IsA("Tool") and santaSSleighSettings[Name22] and not entries8[Name22] then
                entries8[Name22] = true
                table.insert(entries7, {
                    name = Name22,
                    image = santaSSleighSettings[Name22],
                    type = "gear",
                })
                print("✅ Gear encontrado (Character):", Name22)
            end
        end
    end

    print("📊 Gears poseídos:", #entries7)

    return entries7
end
runtimeState.canPublishListing = function()
    if not runtimeState.listingCooldownStartedAt then
        return true, 0, 0
    end

    local offset2 = os.time() - runtimeState.listingCooldownStartedAt
    local listingCooldownDuration = runtimeState.getListingCooldownDuration()

    if offset2 < listingCooldownDuration then
        return false,
            math.floor((listingCooldownDuration - offset2) / 60),
            (listingCooldownDuration - offset2) % 60
    end

    runtimeState.listingCooldownStartedAt = nil

    return true, 0, 0
end
runtimeState.startListingCooldown = function()
    runtimeState.listingCooldownStartedAt = os.time()

    local listingCooldownDuration2 = runtimeState.getListingCooldownDuration()

    task.delay(listingCooldownDuration2, function()
        if runtimeState.listingCooldownStartedAt then
            if listingCooldownDuration2 <= os.time() - runtimeState.listingCooldownStartedAt then
                runtimeState.listingCooldownStartedAt = nil
            end
        end
    end)
end

runtimeState.ballSettings = {
    Ball = {
        Display = "Ball",
        Icon = "rbxassetid://140558017167121",
        Color = Color3.fromRGB(255, 255, 255),
    },
    Burger = {
        Display = "Burger",
        Icon = "rbxassetid://137182370107419",
        Color = Color3.fromRGB(232, 163, 61),
    },
    ["Job Application"] = {
        Display = "Job Application",
        Icon = "rbxassetid://88671921613505",
        Color = Color3.fromRGB(255, 255, 255),
    },
    ["Raining Money"] = {
        Display = "Raining Money",
        Icon = "rbxassetid://84915251413289",
        Color = Color3.fromRGB(71, 255, 86),
    },
    Sun = {
        Display = "Sun",
        Icon = "rbxassetid://129835149959879",
        Color = Color3.fromRGB(255, 200, 0),
    },
    Bull = {
        Display = "Bull",
        Icon = "rbxassetid://97258838600234",
        Color = Color3.fromRGB(171, 87, 57),
    },
    ["Spooky Skeleton"] = {
        Display = "Spooky Skeleton",
        Icon = "rbxassetid://91343515842591",
        Color = Color3.fromRGB(255, 255, 255),
    },
    ["Vampire Skeleton"] = {
        Display = "Vampire Skeleton",
        Icon = "rbxassetid://91371356306138",
        Color = Color3.fromRGB(200, 16, 46),
    },
    ["Witch Skeleton"] = {
        Display = "Witch Skeleton",
        Icon = "rbxassetid://133356472546447",
        Color = Color3.fromRGB(155, 77, 255),
    },
    Bee = {
        Display = "Bee",
        Icon = "rbxassetid://89703136913431",
        Color = Color3.fromRGB(255, 255, 0),
    },
    ["Fire Bee"] = {
        Display = "Fire Bee",
        Icon = "rbxassetid://84904404144367",
        Color = Color3.fromRGB(255, 105, 27),
    },
    ["Ice Bee"] = {
        Display = "Ice Bee",
        Icon = "rbxassetid://101102666494424",
        Color = Color3.fromRGB(135, 229, 255),
    },
    ["Queen Bee"] = {
        Display = "Queen Bee",
        Icon = "rbxassetid://106126274341664",
        Color = Color3.fromRGB(255, 255, 0),
    },
    Taco = {
        Display = "Taco",
        Icon = "rbxassetid://89041930759464",
        Color = Color3.fromRGB(255, 222, 89),
    },
    Nyan = {
        Display = "Nyan",
        Icon = "rbxassetid://104229924295526",
        Color = Color3.fromRGB(238, 89, 255),
    },
    Galactic = {
        Display = "Galactic",
        Icon = "rbxassetid://99181785766598",
        Color = Color3.fromRGB(125, 89, 255),
    },
    Fireworks = {
        Display = "Fireworks",
        Icon = "rbxassetid://121100427764858",
        Color = Color3.fromRGB(255, 40, 40),
    },
    Zombie = {
        Display = "Zombie",
        Icon = "rbxassetid://110723387483939",
        Color = Color3.fromRGB(74, 255, 71),
    },
    Claws = {
        Display = "Claws",
        Icon = "rbxassetid://104964195846833",
        Color = Color3.fromRGB(235, 57, 26),
    },
    Glitched = {
        Display = "Glitched",
        Icon = "rbxassetid://121332433272976",
        Color = Color3.fromRGB(167, 94, 223),
    },
    Bubblegum = {
        Display = "Bubblegum",
        Icon = "rbxassetid://100601425541874",
        Color = Color3.fromRGB(240, 88, 254),
    },
    Fire = {
        Display = "Fire",
        Icon = "rbxassetid://118283346037788",
        Color = Color3.fromRGB(255, 170, 0),
    },
    Wet = {
        Display = "Wet",
        Icon = "rbxassetid://78474194088770",
        Color = Color3.fromRGB(30, 130, 220),
    },
    Snowy = {
        Display = "Snowy",
        Icon = "rbxassetid://83627475909869",
        Color = Color3.fromRGB(255, 255, 255),
    },
    Cometstruck = {
        Display = "Comet-struck",
        Icon = "rbxassetid://127455440418221",
        Color = Color3.fromRGB(175, 30, 220),
    },
    Explosive = {
        Display = "Explosive",
        Icon = "rbxassetid://97725744252608",
        Color = Color3.fromRGB(255, 170, 0),
    },
    Disco = {
        Display = "Disco",
        Icon = "rbxassetid://82620342632406",
        Color = Color3.fromRGB(232, 99, 255),
    },
    ["10B"] = {
        Display = "10B",
        Icon = "rbxassetid://134655415681926",
        Color = Color3.fromRGB(255, 40, 40),
    },
    ["Shark Fin"] = {
        Display = "Shark Fin",
        Icon = "rbxassetid://104985313532149",
        Color = Color3.fromRGB(30, 130, 220),
    },
    ["Matteo Hat"] = {
        Display = "Matteo Hat",
        Icon = "rbxassetid://115664804212096",
        Color = Color3.fromRGB(255, 150, 29),
    },
    Brazil = {
        Display = "Brazil",
        Icon = "rbxassetid://75650816341229",
        Color = Color3.fromRGB(0, 255, 0),
    },
    Sleepy = {
        Display = "Sleepy",
        Icon = "rbxassetid://115001117876534",
        Color = Color3.fromRGB(39, 71, 255),
    },
    Lightning = {
        Display = "Lightning",
        Icon = "rbxassetid://139729696247144",
        Color = Color3.fromRGB(0, 229, 255),
    },
    UFO = {
        Display = "UFO",
        Icon = "rbxassetid://110910518481052",
        Color = Color3.fromRGB(0, 255, 0),
    },
    Spider = {
        Display = "Spider",
        Icon = "rbxassetid://117478971325696",
        Color = Color3.fromRGB(255, 255, 255),
    },
    Strawberry = {
        Display = "Strawberry",
        Icon = "rbxassetid://84731118566493",
        Color = Color3.fromRGB(232, 38, 56),
    },
    Paint = {
        Display = "Paint",
        Icon = "rbxassetid://119591742504251",
        Color = Color3.fromRGB(255, 200, 0),
    },
    Skeleton = {
        Display = "Skeleton",
        Icon = "rbxassetid://89591838221335",
        Color = Color3.fromRGB(255, 255, 255),
    },
    Sombrero = {
        Display = "Sombrero",
        Icon = "rbxassetid://95128039793845",
        Color = Color3.fromRGB(250, 199, 17),
    },
    Tie = {
        Display = "... (337 KB over)
