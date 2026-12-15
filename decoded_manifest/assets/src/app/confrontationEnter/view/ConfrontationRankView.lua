local ConfrontationRankView = class("ConfrontationRankView")

function ConfrontationRankView:ctor(root)
    self.root = root
    self.panel_rank = wolf.UnitUIMgr:GetUINode(root, "panel_rank")
    self.label_no_rank = wolf.UnitUIMgr:GetUINode(root, "label_no_rank")
    self.rank = wolf.UnitUIMgr:GetUINode(self.panel_rank, "rank")
    self.rank:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowRankItem(...)
    end)
    self.panel_rule = wolf.UnitUIMgr:GetUINode(root, "panel_rule")
    local btn_help = wolf.UnitUIMgr:GetUINode(self.panel_rank, "title/btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowRule()
    end)
    -- self.page = wolf.UnitUIMgr:GetUINode(self.panel_pro, "page")
    -- self.btn_engage = wolf.UnitUIMgr:GetUINode(self.panel_pro, "btn_engage")
    -- UIbtn.MakeBtn(self.btn_engage, "cross_nation_confrontation_engage", func)
end

function ConfrontationRankView:Start()

end

function ConfrontationRankView:Over()

end

function ConfrontationRankView:UpdateView( data )
    print("UpdateView")
    print(data)
    if not data then
        self.panel_rank:Hide()
        self.label_no_rank:Show()
        return
    end
    self.data = data
    self.rank:SetItemNum(#self.data)
end

function ConfrontationRankView:ShowRankItem( evt, index )
    local idx = nil
    local ui = nil

    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = self.box:GetItemControl(idx)
        ui = item
    end

    local data = self.data[idx + 1]
    local is_self = (data.serverId == PlayerData.serverId and  PlayerData.force == data.nationId)
    local img_force = wolf.UnitUIMgr:GetUINode(ui,"img_force")
    self:SetNationIcon(img_force,data.nationId)

    local label_server = wolf.UnitUIMgr:GetUINode(ui,"label_server")
    label_server:SetTextStr(data.serverName)

    local rank = wolf.UnitUIMgr:GetUINode(ui,"rank")
    self:SetRank(rank,data.rank)

    local label_score = wolf.UnitUIMgr:GetUINode(ui,"label_score")
    label_score:SetTextStr(data.score)

    local box_rwd = wolf.UnitUIMgr:GetUINode(ui,"box_rwd")
    self:SetReward(box_rwd,data.rewards)
    -- local function Selected( ui )
    --     local panel_select = wolf.UnitUIMgr:GetUINode(ui,"panel_select")
    --     panel_select:Show()
    -- end

    -- local function UnSelected( ui )
    --     local panel_select = wolf.UnitUIMgr:GetUINode(ui,"panel_select")
    --     panel_select:Hide()
    -- end

    -- local btn = wolf.UnitUIMgr:GetUINode(ui,"btn")
    -- btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    --     if self.idx then
    --         local item = self.box:GetItemControl(idx)
    --         UnSelected(item)
    --     end
    --     self.idx = idx
    --     Selected(ui)
    -- end)
    -- if self.idx == idx then
    --     Selected(ui)
    -- end


    local con_line = wolf.UnitUIMgr:GetUINode(ui,"con_line")
    if is_self then
        con_line:SetIndex(0)
    else
        con_line:SetIndex(1)
    end
end

function ConfrontationRankView:SetNationIcon( ui,force )
    ui:SetImageInfo("img_force_"..force)
end

function ConfrontationRankView:SetRank( ui,rank )
    local officer = wolf.UnitUIMgr:GetUINode(ui, "CC_officer")
    local num     = wolf.UnitUIMgr:GetUINode(ui, "num")
    local num_img = wolf.UnitUIMgr:GetUINode(ui, "img")
    local no_list = wolf.UnitUIMgr:GetUINode(ui, "no_list")
    local no_list_rang = wolf.UnitUIMgr:GetUINode(ui, "no_list_rang")

    num    :Hide()
    num_img:Hide()
    no_list:Hide()
    no_list_rang:Hide()

    if 0 == rank then
        no_list:Show()
        no_list_rang:Show()
    elseif rank >= 1 and rank <= 3 then
        num_img:Show()
        num_img:SetIndex(rank - 1)
    else
        num:Show()
        num:SetTextStr(rank)
    end
end

function ConfrontationRankView:SetReward( box,rewards )
    rewards = rewards or {}
    local function ShowReward( evt )
        local item = evt:GetData_object()
        local idx = item:GetIndex()
        local ui = item:GetUIControl()
        local data = rewards[idx + 1]
        data = UIicon.SacrificeRwdData(data)
        if not data.pic then
            data.pic = UIicon.GetPic( data.name )
        end
        data.usename = false
        UIicon.SetItem(ui,data)
    end
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        ShowReward(...)
    end)
    box:SetItemNum(#rewards)
end

function ConfrontationRankView:ShowRule(  )
    PageMgr.OpenView("src.app.confrontationEnter.view.ConfrontationRuleView",nil,{self.panel_rule})
end

return ConfrontationRankView