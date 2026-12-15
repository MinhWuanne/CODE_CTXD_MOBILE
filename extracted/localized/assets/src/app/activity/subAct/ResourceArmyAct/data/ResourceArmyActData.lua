local ResourceArmyActData = class("ResourceArmyActData")

function ResourceArmyActData:ctor(owner)
	self.owner = owner
	self.taskDatas = nil
end

function ResourceArmyActData:LoadActivityDatas(callback)
	if not self.taskDatas then
		local function Recv(evt_data)
			local recv_data = Network.RecvEvt(evt_data)
			if UserDefine.MsgRecvOK == recv_data.state then
				self.taskDatas = recv_data.data
				if callback then
					callback(self.taskDatas)
				end
			else
			end
		end
		Network.Send_A("resourceArmy@getActivityInfo", {}, Recv)
	else
		if callback then
			callback()
		end
	end
end

return ResourceArmyActData