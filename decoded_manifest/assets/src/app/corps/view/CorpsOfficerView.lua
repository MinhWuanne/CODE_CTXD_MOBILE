local CorpsOfficerView =  class("CorpsOfficerView", require "src.app.common.view.UIDialogNew")

function CorpsOfficerView:ctor(owner)
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/corps_officer.layout")
    self.root  = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/root")
    self.owner = owner
    self.owner.view = self
    self.panel_list = wolf.UnitUIMgr:GetUINode(self.root, "panel_list")
    self.btn_close_btn = wolf.UnitUIMgr:GetUINode(self.root, "btn_close_btn")
    self.btn_close_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(event)
        self:HidePopView()
    end)
    self.box = wolf.UnitUIMgr:GetUINode(self.root, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowOfficerItem(event)
    end)

    self._cb = function (  )
        self.owner.view = nil
        self.owner.Over()
    end
    self.super.ctor(self, DialogType.tishi)

    local btn_candidate = wolf.UnitUIMgr:GetUINode(self.root, "btn_candidate")
    UIbtn.MakeBtn(btn_candidate, "corps_lead_apply", function ( ... )
        self.owner.TryToApplyCorps()
    end)
    wolf.UnitUIMgr:GetUINode(btn_candidate, "btn/image"):Hide()
    local pos = wolf.UnitUIMgr:GetUINode(btn_candidate, "btn/label"):GetLocalPos()
    wolf.UnitUIMgr:GetUINode(btn_candidate, "btn/label"):SetLocalPos(cc.p(pos.x - 15,pos.y))

    local btn_corps = wolf.UnitUIMgr:GetUINode(self.root, "btn_corps")
    UIbtn.MakeBtn(btn_corps, "corps_join", function ( ... )
        self._cb = function (  )
            self.owner.view = nil
            self.owner.Over()
            PageMgr.OpenMgr("CorpsMgr")
        end
        PageMgr.CloseView()
    end)
    wolf.UnitUIMgr:GetUINode(btn_corps, "btn/image"):Hide()
    local pos = wolf.UnitUIMgr:GetUINode(btn_corps, "btn/label"):GetLocalPos()
    wolf.UnitUIMgr:GetUINode(btn_corps, "btn/label"):SetLocalPos(cc.p(pos.x - 15,pos.y))
end

function CorpsOfficerView:Start( datas )
    self.super.Start(self, self.root, "corps_lead", nil, nil, nil)
    self:UpdateView(datas)
end

function CorpsOfficerView:UpdateView( datas )
    self.datas = datas.legionLeaders
    self.isApplying = datas.isApplying
    self.is_red = RedPointMgr.GetFuncState(RedPointType.JTSQ)
    self.isLeaderOrOfficer = datas.isLeaderOrOfficer
    self.box:SetItemNum(#self.datas)
    self:HidePopView()
    local btn_candidate = wolf.UnitUIMgr:GetUINode(self.root, "btn_candidate")
    if self.isApplying then
        UIbtn.MakeBtn(btn_candidate, "team_join_info_20", function ( ... )
            
        end)
        btn_candidate:SetUIState(false)
        wolf.UnitUIMgr:GetUINode(btn_candidate, "btn"):SetUIState(false)
    else
        UIbtn.MakeBtn(btn_candidate, "corps_lead_apply", function ( ... )
            self.owner.TryToApplyCorps()
        end)
        wolf.UnitUIMgr:GetUINode(btn_candidate, "btn/image"):Hide()
        btn_candidate:SetUIState(true)
        wolf.UnitUIMgr:GetUINode(btn_candidate, "btn"):SetUIState(true)
    end

    local btn_candidate = wolf.UnitUIMgr:GetUINode(self.root, "btn_candidate")
    if not self.isLeaderOrOfficer then
        btn_candidate:Show()
    else
        btn_candidate:Hide()
    end
end

function CorpsOfficerView:Over( )
    self.super.Over(self)
    self._cb()
end

function CorpsOfficerView:OnHideOver(  )
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end
--[[
    +data+legionLeaders+1+legionState [1]
                   | +playerUid [010005865142]
                   | +hasLeader [true]
                   | +pic [caiwenji]
                   | +legionName [fromserver_series_legion_5]
                   | +leaderLv [69]
                   | +limitIntro [T_LEGOIN_1013]
                   | +legionType [5]
                   | +isOnline [true]
                   | +leaderName [阚勒]
                   +2+hasLeader [false]
                   | +legionState [1]
                   | +legionType [2]
                   | +limitIntro [T_LEGOIN_1013]
                   | +legionName [fromserver_series_legion_2]
                   +3+hasLeader [false]
                   | +legionState [1]
                   | +legionType [1]
                   | +limitIntro [T_LEGOIN_1013]
                   | +legionName [fromserver_series_legion_1]
                   +4+hasLeader [false]
                   | +legionState [1]
                   | +legionType [3]
                   | +limitIntro [T_LEGOIN_1013]
                   | +legionName [fromserver_series_legion_3]
                   +5+hasLeader [false]
                     +legionState [1]
                     +legionType [4]
                     +limitIntro [T_LEGOIN_1013]
                     +legionName [fromserver_series_legion_4]
]]
function CorpsOfficerView:ShowOfficerItem( evt )
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    local data = self.datas[index]
    local legionState = data.legionState
    local hasLeader   = data.hasLeader
    local limit_intro = data.limitIntro

    local img_btn       = wolf.UnitUIMgr:GetUINode(ui, "img_btn")
    local img_red       = wolf.UnitUIMgr:GetUINode(img_btn, "img_red")
    local hero          = wolf.UnitUIMgr:GetUINode(ui, "hero")
    local lbl_name      = wolf.UnitUIMgr:GetUINode(ui, "lbl_name")
    local label_limit   = wolf.UnitUIMgr:GetUINode(ui, "label_limit")
    local btn_look      = wolf.UnitUIMgr:GetUINode(ui, "btn_look")
    label_limit:SetTextStr(limit_intro)
    img_btn:Hide()
    hero:Hide()
    lbl_name:Hide()
    btn_look:Hide()
    label_limit:Show()
    if legionState == 1 then
        if data.hasLeader then
            Utils.SetHeroFrameAction(hero, data.pic)
            hero:Show()
            local onlineTexts = nil
            local template = nil
            if data.isOnline then
                onlineTexts = "corps_lead_online_state"
                template    = "new_ts2"
            else
                onlineTexts = "corps_lead_offline_state"
                template    = "new_ts4"
            end
            local name_str = Utils.GenerateHtmlStr(
                    {data.leaderName.."  "..data.leaderLv..Utils.GetString("emperor_rule_info_7"), "new_common", 21},
                    {onlineTexts, template, 21}
                )
            lbl_name:SetTextStr(name_str)
            lbl_name:Show()
            img_btn:Hide()
        else
            local btn = wolf.UnitUIMgr:GetUINode(img_btn, "btn")
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                self.click_idx = index
                self.click_btn = btn
                self.owner.TryToGetMemberList()
            end)
            img_btn:Show()
            if self.is_red then
                img_red:Show()
            else
                img_red:Hide()
            end
        end
        label_limit:Hide()
    end

    local label = wolf.UnitUIMgr:GetUINode(ui, "img_official/label")
    label:SetTextStr(data.legionName)

    local btn_off = wolf.UnitUIMgr:GetUINode(ui, "btn_off")
    UIbtn.MakeBtn(btn_off, "corps_lead_off_field", function ( ... )
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("", "corps_off_field_confirm_tip", nil--[[txt2]], "san_slg_common_ok", function ( ... )
                self.owner.TryToOffField(data.legionType)
            end))
    end)
    local fg = wolf.UnitUIMgr:GetUINode(ui, "fg")
    local is_show_off = self.isLeaderOrOfficer and data.playerUid

    if is_show_off and data.playerUid ~= PlayerData.uniqueId and ((PlayerData.officialLv > 3 or PlayerData.officialLv == 0) and not PlayerData.isCounsellor ) then
        is_show_off = false
    end

    if not is_show_off then
        btn_off:Hide()
        fg:Hide()
        
        if img_btn:IsVisible() and (PlayerData.officialLv > 3 or PlayerData.officialLv == 0) and not PlayerData.isCounsellor then
            img_btn:Hide()
        end
    else
        btn_off:Show()
        fg:Show()
    end
end

function CorpsOfficerView:ShowPopView( datas )
    local function PanelShow( evt )
        local item = evt:GetData_object()
        local ui = item:GetUIControl()
        local index = item:GetIndex() + 1
        local data  = datas.applicantList[index]

        local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
        label_name:SetTextStr(data.applicantName .. " " .. data.applicantLv .. Utils.GetString("san_slg_common_lv_2"))
        local btn_search = wolf.UnitUIMgr:GetUINode(ui, "btn_search")
        btn_search:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.NORMAL,data.playerId)
        end)
        local btn_confirm = wolf.UnitUIMgr:GetUINode(ui, "btn_confirm")
        UIbtn.MakeBtn(btn_confirm, "corps_lead_pop_confirm", function ( ... )
             self.owner.RequestSetCorpsLead(self.datas[self.click_idx].legionType,data.uniqueId)
        end)
    end

    local top_btn = wolf.UnitUIMgr:GetUINode(self.panel_list, "top_btn")
    local down_btn = wolf.UnitUIMgr:GetUINode(self.panel_list, "down_btn")
    local box = wolf.UnitUIMgr:GetUINode(self.panel_list, "box")
    UIHelper.SetBoxLRBtnActive(top_btn, down_btn, box, 80)
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, PanelShow)
    box:SetItemNum(#datas.applicantList)
    self:SetPopViewPos()
    self.panel_list:Show()
    self.btn_close_btn:Show()
end

function CorpsOfficerView:SetPopViewPos(  )
    local pos = self.click_btn:GetWorldPos()
    local size = self.click_btn:GetSize()
    size.x = size.x * self.click_btn:GetWorldScale().x
    size.y = size.y * self.click_btn:GetWorldScale().y
    pos    = cc.p(pos.x + size.x / 2,pos.y + size.y / 2)

    size = self.panel_list:GetSize()
    size.x = size.x * self.panel_list:GetWorldScale().x
    size.y = size.y * self.panel_list:GetWorldScale().y
    pos    = cc.p(pos.x - size.x / 2,pos.y - size.y / 2)


    pos.x = math.min(pos.x,wolf.SystemData:GetScreenW() - size.x)
    pos.x = math.max(pos.x,20)

    --右
    if pos.x < 0 then
        pos.x = pos.x + 120
    end
    --上
    if pos.y > wolf.SystemData:GetScreenH() - size.y then
        pos.y = pos.y - size.y - 20
    end

    pos.y = math.max(pos.y,0)

    self.panel_list:SetWorldPos(pos)
end

function CorpsOfficerView:HidePopView(  )
    self.panel_list:Hide()
    self.btn_close_btn:Hide()
end

function CorpsOfficerView:Select( idx )
    local result = false
    if self.select_idx == idx then
        self.select_idx = -1
    else
        self.select_idx = idx
        if self.img_yes then
            self.img_yes:Hide()
        end
        result = true
    end
    self.img_yes = nil
    return result
end

return CorpsOfficerView