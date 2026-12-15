local RoleNameInfo = class("RoleNameInfo")

function RoleNameInfo:ctor(ui)
    self.ui = ui
    self.img_hero   = wolf.UnitUIMgr:GetUINode(self.ui, "img_hero")
    self.panel_info = wolf.UnitUIMgr:GetUINode(self.ui, "info")
    self.btn_confirm = wolf.UnitUIMgr:GetUINode(self.panel_info, "btn_confirm")
    self.btn_random  = wolf.UnitUIMgr:GetUINode(self.panel_info, "btn_random")
    self.editbox     = wolf.UnitUIMgr:GetUINode(self.panel_info, "editbox")

    self.champId = 40
    --
    self.btn_random:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:GetRandomName()
    end)
    UIbtn.MakeBtn(self.btn_confirm, "san_slg_common_confirm", function()
        self:ConfirmName()
    end)
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.EnterCountrySelect)
end

function RoleNameInfo:Start(callback)
    self.callback = callback
    if false and "Korea" == ProductLine.UseNation and ProductLine.UseHarmoniousActress == false then
        self.champId = 201
    end
    UICreature.Set("RoleNameInfo", self.img_hero, false, self.champId, HeroConfig.TARGET.Creature, true, nil, false)
    self.ui:Show()
end

function RoleNameInfo:Over()
    UICreature.Release("RoleNameInfo")
    self.callback = nil
    self.ui:Hide()
end

function RoleNameInfo:GetRandomName()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.editbox:SetText(recv_data.data.name)
        end
    end
    Network.Send_A("getRandomName", {}, Recv)
end

function RoleNameInfo:ConfirmName()
    local name = self.editbox:GetText()
    if "" == name then
        MessageInfo.ShowMsgError("country_select_set_name_err")
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                if self.callback then
                    self.callback()
                end
            end
        end
        Network.Send_A("changePlayerName", {playerName = name}, Recv)
    end
end

return RoleNameInfo