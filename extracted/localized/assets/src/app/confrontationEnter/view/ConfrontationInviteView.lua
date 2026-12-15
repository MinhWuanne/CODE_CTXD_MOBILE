local ConfrontationInviteView = class("ConfrontationInviteView")

function ConfrontationInviteView:ctor(root,owner)
    self.root = root
    self.panel_pro = wolf.UnitUIMgr:GetUINode(root, "panel_pro")
    self.page = wolf.UnitUIMgr:GetUINode(self.panel_pro, "page")
    self.btn_engage = wolf.UnitUIMgr:GetUINode(self.panel_pro, "btn_engage")
    self.owner = owner
    local function Engage(  )
        self.owner:Engage()
    end
    UIbtn.MakeBtn(self.btn_engage, "cross_nation_confrontation_engage", Engage)
end

function ConfrontationInviteView:Start()

end

function ConfrontationInviteView:Over()

end

function ConfrontationInviteView:UpdateView( data )
    local enable_engage = not data.isSubcribe and data.state == 1
    wolf.UnitUIMgr:GetUINode(self.btn_engage, "btn"):SetUIState(enable_engage)

    self:ResetInviteList(data.subs)
    self:UpdatePro(data.energy)
end

function ConfrontationInviteView:ResetInviteList(list)
    self.page:ClearPage()
    for i = 1, #list do
        local data = list[i]
        local content = wolf.TranslateMgr:GetInstance():GetText("cross_nation_confrontation_engage_suc_tip")
        content = string.format(content,data.serverName..Utils.GetAliasByForceId(data.nationId))
        local str = Utils.GenerateHtmlStr({content,"new_touxiang_caozuo", 22})
        local richText = UIHelper.CreateRichText(str, 200)
        richText:SetHorAligment(HorAligment.left)
        self.page:AddPage(richText)
    end
end

function ConfrontationInviteView:UpdatePro( pro )
    local label = wolf.UnitUIMgr:GetUINode(self.root, "img_lion/img_bg/label")
    local str = wolf.TranslateMgr:GetInstance():GetText("cross_nation_confrontation_engage_pro_tip")
    str = string.format(str,pro)
    label:SetTextStr(str)
end

return ConfrontationInviteView