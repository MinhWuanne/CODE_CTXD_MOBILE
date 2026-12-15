local HeroStarListCtrl = class("HeroStarListCtrl")

function HeroStarListCtrl:ctor()
	self.list = {}
	self.convertCnt = {}
end

function HeroStarListCtrl:Start()
    local function Response()
    	self:ResponseStarData()
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_HeroStar, Response)
end

function HeroStarListCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Recycle_HeroStar)
end

function HeroStarListCtrl:ResponseStarData()
	if 0 == #self.list then
		local function Recv(evt_data)
		    local recv_data = Network.RecvEvt(evt_data)
		    if UserDefine.MsgRecvOK == recv_data.state then
		    	for _, info in ipairs(recv_data.data) do
		    		local heroStar = require("src.app.recycle.data.HeroStarData").new()
		    		heroStar:SetData(info)
		    		table.insert(self.list, heroStar)
		    	end
		    	self:ResponseChipData()
	            -- DoEvent.ResponseEvent(Evt.Evt_Recycle_HeroStar, self.list)
	        else
	            DoEvent.ResponseEvent(Evt.Evt_Recycle_HeroStar)
		    end
		end
		Network.Send_A("heroStar@getCanDecomposeStar", {}, Recv)
	else
        DoEvent.ResponseEvent(Evt.Evt_Recycle_HeroStar, self.list)
	end
end

function HeroStarListCtrl:ResponseChipData()
	local function Recv(evt_data)
	    local recv_data = Network.RecvEvt(evt_data)
	    if UserDefine.MsgRecvOK == recv_data.state then
	    	for _, info in ipairs(recv_data.data) do
	    		local heroStar = require("src.app.recycle.data.HeroStarData").new()
	    		heroStar:SetData(info)
	    		table.insert(self.list, heroStar)
	    		self.convertCnt[heroStar.bagVid] = heroStar.returnedItem[1].num*heroStar.hasItem.num
	    	end
            DoEvent.ResponseEvent(Evt.Evt_Recycle_HeroStar, self.list)
        else
            DoEvent.ResponseEvent(Evt.Evt_Recycle_HeroStar)
	    end
	end
	Network.Send_A("heroStar@getCanDecomposeChip", {}, Recv)
end

function HeroStarListCtrl:GetList()
	return self.list
end

function HeroStarListCtrl:RemoveInfoByVid(vid)
	for idx, info in ipairs(self.list) do
		if vid == info.bagVid then
			table.remove(self.list, idx)
			break
		end
	end
end

function HeroStarListCtrl:DeclineItemNumByVid(vid, num)
	for idx, info in ipairs(self.list) do
		if vid == info.bagVid then
			info.hasItem.num = info.hasItem.num - num
			if info.hasItem.num <= 0 then
				self:RemoveInfoByVid(vid)
			end
			break
		end
	end
end

return HeroStarListCtrl