local probe = require(game:GetService("ReplicatedStorage"):WaitForChild("MutantFactoryShared"):WaitForChild("SyncProbe"))
assert(probe.marker == "MF_SHARED_SYNC_OK")
print("MF_CLIENT_SYNC_OK", probe.marker)
