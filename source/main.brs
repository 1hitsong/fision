sub RunScreenSaver()
    screen = createObject("roSGScreen")
    port = createObject("roMessagePort")
    screen.setMessagePort(port)

    setupGlobalVariables(screen)

    m.global.ServerData = requestGet(m.global.ServerURL + "/items/?userId=" + m.global.UserID + "&includeItemTypes=Photo&recursive=true&limit=200&sortBy=Random&apikey=" + m.global.Token + "&fields=PrimaryImageAspectRatio,Width,Height")

    if isChainValid(m.global.ServerData, "Items")
        m.global.ImageCount = m.global.ServerData.Items.count()
    end if

    screen.createScene("PhotoFade")
    screen.show()

    while(true)
        msg = wait(0, port)
        if isValid(msg)
            msgType = type(msg)
            if isStringEqual(msgType, "roSGScreenEvent")
                if msg.isScreenClosed() then return
            end if
        end if
    end while
end sub

sub setupGlobalVariables(screen)
    m.global = screen.getGlobalNode()

    registrySettings = CreateObject("roRegistrySection", "fision")

    m.global.addFields({
        ImageCount: 0,
        ServerData: {},
        ServerURL: registrySettings.Read("serverURL"),
        Token: registrySettings.Read("token"),
        UserID: registrySettings.Read("userId")
    })
end sub

sub RunScreenSaverSettings()
    screen = CreateObject("roSGScreen")
    port = CreateObject("roMessagePort")
    screen.setMessagePort(port)
    screen.CreateScene("ScreensaverSettingsScene")
    screen.Show()

    while true
        msg = wait(0, port)
        msgType = type(msg)
        if isStringEqual(msgType, "roSGScreenEvent")
            if msg.isScreenClosed() then exit while
        end if
    end while
end sub