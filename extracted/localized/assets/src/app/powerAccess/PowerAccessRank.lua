local PowerAccessRank = class("PowerAccessRank", require("src.app.common.view.UIDialogNew"))

function PowerAccessRank:ctor(ui)
	self.ui = ui

	self.rankList = {}
	self.netId = nil

	self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:SetBoxItem(evt) end)

    self.super.ctor(self, DialogType.tishi)
end

function PowerAccessRank:Start(callback)
	self.callback = callback
	self:GetRankInfo()
    self.super.Start(self, self.ui, "role_power_fightpower_rank", true, true, false)
end

function PowerAccessRank:Over()
	Network.Remove_B(self.netId)
    DownloadMgr.DeleteAllDownload("PowerAccessRank")
    self.super.Over(self)
end

function PowerAccessRank:SetBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

	local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
	local panel_mine = wolf.UnitUIMgr:GetUINode(ui, "panel_mine")
	local img_rank = wolf.UnitUIMgr:GetUINode(ui, "rank/img")
	local lbl_rank = wolf.UnitUIMgr:GetUINode(ui, "rank/lbl_rank")
	local icon_hero = wolf.UnitUIMgr:GetUINode(ui, "player/icon")
	local lbl_name = wolf.UnitUIMgr:GetUINode(ui, "player/name")
	local lbl_lv = wolf.UnitUIMgr:GetUINode(ui, "player/level")
	local lbl_vip = wolf.UnitUIMgr:GetUINode(ui, "player/lbl_vip")
	local lbl_fp = wolf.UnitUIMgr:GetUINode(ui, "num/num")
	local img_bg = wolf.UnitUIMgr:GetUINode(ui, "bg")

	local info = self.rankList[index]
	img_rank:SetVisible(info.rank<=3)
	lbl_rank:SetVisible(info.rank>3)
	if info.rank <= 3 then
		img_rank:SetImageInfo("icon_paihang_"..info.rank)
	else
		lbl_rank:SetTextStr(info.rank)
	end
	-- 隐藏VIP
	lbl_vip:Hide()
	wolf.UnitUIMgr:GetUINode(ui, "player/vip"):Hide()
	lbl_lv:Hide()
	--
	panel_mine:SetVisible(info.playerId==PlayerData.id)
	img_bg:SetImageInfo(((info.playerId==PlayerData.id) and "huangcheng_paihangbang_ziji_bg" or "huangcheng_paihangbang_wanjia_bg"))
	lbl_vip:SetTextStr(info.vipLv)
	lbl_fp:SetTextStr(Utils.NumberFormat(info.fightPower))
	lbl_name:SetTextStr(info.playerName)
	UIicon.SetItem(icon_hero, UIicon.RolePics(info))
	DownloadMgr.AddDownloadPic("PowerAccessRank", info.pic, icon_hero, index)

	UIbtn.MakeBtn(btn, "role_power_choice_target", function()
		PageMgr.CloseView()
		if self.callback then
			self.callback(info.playerId)
		end
	end)
end

function PowerAccessRank:GetRankInfo()
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.rankList = recv_data.data
        	local idx = 0
        	for i, info in ipairs(self.rankList) do
        		if info.playerId==PlayerData.id then
        			idx = i-1
        		end
        	end
        	self.box:SetItemNum(#self.rankList)
        	self.box:SetFirstItem(idx)
        end
	end
	self.netId = Network.Send_B("getForceFightRandInfo", {}, Recv)
end

return PowerAccessRank