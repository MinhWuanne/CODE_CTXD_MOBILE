local EquipmentGemInfoView = class("EquipmentGemInfoView",require("src.app.common.view.UIDialogNew"))

function EquipmentGemInfoView:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.ui = root
    self.ui:Show()

    self.gemPos = 1
    self.gemItemList = {}
    self.equipGemList = {}
    self.gemholes  = {}
    self.gemstones = {}
    self.curEquipInfo = nil
    self.idx = 0
    self.gemAttrs = {}

	self.btn_left  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_left/btn_left")
    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchEquip("PREV")
    end)
	self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "panel_left/btn_right")
    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchEquip("NEXT")
    end)

    self.icon_equip = wolf.UnitUIMgr:GetUINode(self.ui, "panel_left/icon_equip")
    self.panel_gems = wolf.UnitUIMgr:GetUINode(self.ui, "panel_left/panel_gems")
    self.panel_attr = wolf.UnitUIMgr:GetUINode(self.ui, "panel_right/panel_attr")
end

function EquipmentGemInfoView:Start(playerId, heroVid, equipPos)
    self.super.Start(self, self.ui, "player_info_tab_gem", true)
    self.playerId    = playerId
    self.heroVid    = heroVid
    -- self.bagVid   = bagVid
    self.equipPos   = equipPos

    self:GetGemInfo(heroVid)
end

function EquipmentGemInfoView:Over()
    self.ui:Hide()
    self.super.Over(self)
end

-- 获得装备的宝石详细信息
function EquipmentGemInfoView:GetGemInfo()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local datas = recv_data.data.equips
            self.equipGemList = datas
            for i=1, #datas do
                for j=1,#datas[i].gemstones do
                    for _, attr in ipairs(datas[i].gemstones[j].attrs) do
                        if attr.delta then
                            if not attr.attrDef then
                                local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
                                attr.attrDef = attrDef
                            end
                            attr.attrDef:SetData(attr.delta)
                        end
                    end
                end

                if self.equipPos == datas[i].equipPos then
                    self.idx = i;
                    self.curEquipInfo = datas[i]
                    -- break
                end
            end

	        self:UpdateEquipInfo()
	        self.ui:Show()
        end               
    end
    Network.Send_A("gem@getLineUpStoneInfo", {playerId = self.playerId, heroVid = self.heroVid}, Recv)
end

function EquipmentGemInfoView:UpdateEquipInfo()
    UIicon.SetIcon(self.icon_equip, self.curEquipInfo.type, self.curEquipInfo.pic)
    self:SetBtnStatus()

    self:UpdateGemInfo()
    self:UpdateStoneAttrInfo()
end

function EquipmentGemInfoView:UpdateGemInfo()
    for i = 1, 6 do
        self:UpdateGem(i)
    end
end

function EquipmentGemInfoView:UpdateGem(pos)
    local icon_gem = wolf.UnitUIMgr:GetUINode(self.panel_gems, tostring(pos))
    --
    local status = GemMgr.GemItemStatus.NONE
	if pos <= self.curEquipInfo.gemholes then
		local gemInfo = self:GetSelcetGemInfo(pos)
		if gemInfo then
			status = GemMgr.GemItemStatus.DRESS
		else
			status = GemMgr.GemItemStatus.HAVE
		end
	end

    local function ClickFunc()
        self.gemItemList[self.gemPos]:SelectItem(false)
        self.gemPos = pos
        self.gemItemList[self.gemPos]:SelectItem(true)
        self:UpdateStoneAttrInfo()
    end
    if not self.gemItemList[pos] then
        self.gemItemList[pos] = require("src.app.gem.view.GemItem").new(icon_gem)
    end

    local info = {}
    for i=1,#self.curEquipInfo.gemstones do
    	local data = self.curEquipInfo.gemstones[i]
    	if data.pos == pos then
            info.quality = data.itemInfo.quality
            info.pic = data.itemInfo.pic
            info.lv = data.lv
    		break
    	end
    end


    self.gemItemList[pos]:Start(info, pos, status, nil, ClickFunc)

    if -1 ~= self.gemPos and self.gemPos == pos and GemMgr.GemItemStatus.DRESS == status then
        self.gemItemList[pos]:SelectItem(true)
    else
        self.gemItemList[pos]:SelectItem(false)
    end
end


function EquipmentGemInfoView:GetSelcetGemInfo(pos)
	for _, info in ipairs(self.curEquipInfo.gemstones) do
		if info.pos == pos then
			return info
		end
	end
	return nil
end

function EquipmentGemInfoView:UpdateStoneAttrInfo()
    local gemInfo = self:GetSelcetGemInfo(self.gemPos)
    local rich_title = wolf.UnitUIMgr:GetUINode(self.panel_attr, "rich_title")
    local lbl_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr, "attr/lbl_attr")
    if gemInfo == nil then
        rich_title:SetTextStr(Utils.GenerateHtmlStr({"--", "new_common2", 22}))
        lbl_attr:SetTextStr("--")

        for i = 1, 3 do
            wolf.UnitUIMgr:GetUINode(self.panel_attr, "attr/lbl_addition"..i):SetTextStr("--")
        end
        return
    end

    local str = string.format(Utils.GetString("gem_info_2"), "new_"..Utils.GetQuality(gemInfo.itemInfo.quality).."2", gemInfo.itemInfo.name, gemInfo.lv)
    rich_title:SetTextStr(str)

	lbl_attr:SetTextStr(gemInfo.attrs[1].attrDef:GetNameString()..gemInfo.attrs[1].attrDef:GetValueString())
	--
	for i = 1, 3 do
		local lbl_addition = wolf.UnitUIMgr:GetUINode(self.panel_attr, "attr/lbl_addition"..i)
		lbl_addition:SetTextStr(gemInfo.attrs[i+1].attrDef:GetNameString()..gemInfo.attrs[i+1].attrDef:GetValueString())
        if gemInfo.attrs[i+1].isActivated then
            lbl_addition:SetTextTemplate("new_tuzhang4")
        else
            lbl_addition:SetTextTemplate("new_tuzhang3")
        end
	end
end

function EquipmentGemInfoView:SwitchEquip(tag)
    if "PREV" == tag then
        self.idx = self.idx - 1
    elseif "NEXT" == tag then
        self.idx = self.idx + 1
    end
    self:SetBtnStatus()
    if 0 < self.idx and #self.equipGemList >= self.idx then
    	for i=1,#self.equipGemList do
    		if self.equipGemList[i].equipPos == self.equipGemList[self.idx].equipPos then
		    	self.curEquipInfo = self.equipGemList[i]
		    	break
    		end
    	end
        self.gemPos = 1
        self:UpdateEquipInfo()
    end
end

function EquipmentGemInfoView:SetBtnStatus()
    if #self.equipGemList == 1 then
        self.btn_left:SetUIState(false)
        self.btn_right:SetUIState(false)
    else
        if self.idx <= 1 then
            self.btn_left:SetUIState(false)
            self.btn_right:SetUIState(true)
        elseif self.idx >= #self.equipGemList then
            self.btn_left:SetUIState(true)
            self.btn_right:SetUIState(false)
        else
            self.btn_left:SetUIState(true)
            self.btn_right:SetUIState(true)
        end
    end
end

return EquipmentGemInfoView