local requestInfos = {}
requestInfos.registerID = {sign = "player@registerID",params = {name = "姓名",id = "身份证"}}

local AddictionData = class("AddictionData")

function AddictionData:ctor(  )
end


function AddictionData:RegisterIdentification( name,id )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			self:RegisterSucc()
		else
			self.is_ok = false
			print(recv_data.data.msg)
		end
		IndulgingDefierControl.NetWorkDidFinished()
	end
	
	requestInfos.registerID.params.name = name
	requestInfos.registerID.params.id = id

	Network.Send_A(requestInfos.registerID.sign,requestInfos.registerID.params,recv)
end

function AddictionData:RegisterSucc( )
	self.is_ok = true
end


return AddictionData
