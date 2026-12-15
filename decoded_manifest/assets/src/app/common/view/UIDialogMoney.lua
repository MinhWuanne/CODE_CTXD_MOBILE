local UIDialogMoney = class("UIDialogMoney", require("src.app.common.view.UIDialogNew"))

function UIDialogMoney:ctor()
    self.super.ctor(self, DialogType.tishi)
end

-- money        (充值类型，common.lua DialogMoney)
-- read_text    (文字内容，富文本)
function UIDialogMoney:Start(money, read_text,type,item_datas)
    type = type or 1
    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/ui_dialog_money.layout")
    self.root   = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")
    local rich_text = wolf.UnitUIMgr:GetUINode(self.root, "rich_text")
    rich_text:SetTextStr(read_text)

    local title = "kindom_battle_dialogbox_title"
    local btn_text = "san_slg_btn_common_ok"

    if type == 1 then
        title = "san_slg_common_charge"
        btn_text = "san_slg_common_charge"
    elseif type == 2 then
        title = "title_jisi"
        btn_text = "sacrifice_to_sacrifice"
    end

    self.super.Start(self, self.root)
    self.super.SetTitle(self, title)
    local function Close(  )
        PageMgr.CloseView()
    end

    self.hideFunc = nil
    local function Buy()
        PageMgr.CloseView()
        if type == 1 then
            self.hideFunc = function ( ... )
                PageMgr.OpenMgr("ChargeMgr")
            end
        elseif type == 2 then
            self.hideFunc = function ( ... )
                PageMgr.OpenMgr("SacrificeMgr")
            end
        else

            self.hideFunc = function ( ... )
                PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SacrificeRwdData(item_datas)))
            end
        end
    end
    self:SetBtn(btn_text, Buy)--策划给的样图只显示一个充值按钮
    -- self:SetBtn(btn_text, Buy,"san_slg_common_cancel",Close)
end

function UIDialogMoney:Over()
    self.super.Over(self)
end

function UIDialogMoney:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
    if self.hideFunc then
        self.hideFunc()
    end
end

return UIDialogMoney
