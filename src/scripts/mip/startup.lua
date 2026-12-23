ThreeKlient = ThreeKlient or {}
ThreeKlient.config = ThreeKlient.config or {user = "ThreeKlient"}

registerNamedEventHandler(ThreeKlient.config.user, "MIP connection", "sysConnectionEvent", function()
  ThreeKlient.mip.resetSession()
  enableTrigger("startup")
end)

registerNamedEventHandler(ThreeKlient.config.user, "MIP disconnection", "sysDisconnectionEvent", function()
  ThreeKlient.mip.resetSession()
  enableTrigger("startup")
end)
