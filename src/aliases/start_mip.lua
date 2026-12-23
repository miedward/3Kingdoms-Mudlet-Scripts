local mip = ThreeKlient.mip
mip.resetSession()
local code = math.random(10000, 30000)
mip.sessionCode = string.format("%05d", code)
send("3klient " .. code .. "~mudlet", false)
send("3klient LINEFEED on", false)
