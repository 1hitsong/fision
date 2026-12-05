sub init()
    m.fadeAnimation = m.top.findNode("fadeAnimation")
    m.photoImage = m.top.findNode("photoImage")
    m.photoImage.uri = ""
    m.photoImage.observeField("loadStatus", "onPhotoLoadStatusChanged")

    m.count = 0

    m.screenTimer = m.top.findNode("screenTimer")
    m.screenTimer.duration = 1
    m.timerCount = -1
    m.screenTimer.observeField("fire", "onScreenTimerFire")
    m.screenTimer.control = "start"
end sub

sub onScreenTimerFire()
    m.timerCount++

    if m.timerCount = 10
        changeBackground()
        m.timerCount = -1
    end if
end sub

sub onPhotoLoadStatusChanged()
    if m.photoImage.bitmapHeight = 0 then return
    if m.photoImage.bitmapWidth = 0 then return

    imageTop = (1080 - m.photoImage.bitmapHeight) / 2
    imageLeft = (1920 - m.photoImage.bitmapWidth) / 2
    m.photoImage.translation = [imageLeft, imageTop]
    fadeAnimation()
end sub

sub changeBackground()
    if m.global.ImageCount = 0 then return

    if (m.count = m.global.ImageCount)
        m.count = -1
    end if
    m.count += 1

    serverImageURL = ""

    serverImage = m.global.ServerData.Items[m.count]
    if not isChainValid(serverImage, "Id") then return

    serverImageURL = m.global.ServerURL + "/items/" + serverImage.Id + "/images/primary/0?format=Webp&maxWidth=1920&maxHeight=1080"

    if isChainValid(serverImage, "ImageTags.Primary")
        serverImageURL += "&tag=" + serverImage.ImageTags.Primary
    end if

    m.photoImage.uri = serverImageURL
end sub

sub fadeAnimation() as void 'Function that starts the fadeAnimation transition animation
    m.fadeAnimation.control = "start"
end sub
