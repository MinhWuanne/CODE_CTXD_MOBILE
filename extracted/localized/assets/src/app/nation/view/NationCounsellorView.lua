local NationCounsellorView = class("NationCounsellorView")

--rule
function NationCounsellorView:ctor()
    self.root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/nation_tip.layout")
    self.ui = wolf.UnitUIMgr:GetUINode(self.root, "Layout_tip")
    local panel_union_tip = wolf.UnitUIMgr:GetUINode(self.ui, "panel_union_tip")
    panel_union_tip:Hide()
    self.panel = wolf.UnitUIMgr:GetUINode(self.ui, "panel_counsellor")
    
    local EditBox_input = wolf.UnitUIMgr:GetUINode(self.panel, "Panel_editBox/EditBox_input")
    -- EditBox_input:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
    --     isWrite = true
    -- end)
    local rich_tip = wolf.UnitUIMgr:GetUINode(self.panel, "rich_tip")
    rich_tip:SetTextStr(" ")
    EditBox_input:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        local name = EditBox_input:GetText()
        -- Utils.DebugLog("NationMgr","Evt_Core_UI_EditBox_Edit_End")
        -- Utils.DebugLog("NationMgr",text)
        
        local recv = function ( evt_data )
            local recv_data = Network.RecvEvt(evt_data)
            local data = nil
            if UserDefine.MsgRecvOK == recv_data.state then
                data = recv_data.data
            end
            self:SetNameTips(data)
        end

        -- checkRequestParams(requestInfos.getList)
        local net_parms = {}
        net_parms.name = name
        local ret = Network.Send_A_2("player@isExitedName",net_parms,recv)
        if ret == -1 then

        end
    end)

    local btn_close = wolf.UnitUIMgr:GetUINode(self.panel, "btn_close")
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        EditBox_input:SetText("")
        PageMgr.CloseView()
    end)

    local btn_send = wolf.UnitUIMgr:GetUINode(self.panel, "btn_send")
    UIbtn.MakeBtn(btn_send, "nation_appointment", function (  )

        if not self.suc then
            MessageInfo.ShowMsgError("nation_appointment_error_tip")
            return
        end

        local name = EditBox_input:GetText()
        local recv = function ( evt_data )
            local recv_data = Network.RecvEvt(evt_data)
            local data = nil
            if UserDefine.MsgRecvOK == recv_data.state then
                EditBox_input:SetText("")
                MessageInfo.ShowMsgNormal("nation_appointment_suc")
                PageMgr.CloseView()
                NationMgr.LoadViewInfo()
            else
                -- MessageInfo.ShowMsgNormal(recv_data.data.msg)
            end
        end

        -- checkRequestParams(requestInfos.getList)
        local net_parms = {}
        net_parms.name = name
        local ret = Network.Send_A_2("nation@appointmentCounsellor",net_parms,recv)
        if ret == -1 then

        end
    end)
    self.panel:Show()
end

function NationCounsellorView:Start()
    self.ui:Show()
end

function NationCounsellorView:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.root)
end

function NationCounsellorView:SetNameTips( data )
    
    local rich_tip = wolf.UnitUIMgr:GetUINode(self.panel, "rich_tip")
    local texts = "nation_appointment_name_ok"
    local temple = "new_ts2"
    self.suc = true

    if not data then
        self.suc = false
        texts = "nation_appointment_name_error"
        temple = "new_common2"
    end

    texts = Utils.GenerateHtmlStr(
            {texts,temple,20}
        )
    rich_tip:SetTextStr(texts)
    rich_tip:Show()
end

return NationCounsellorView