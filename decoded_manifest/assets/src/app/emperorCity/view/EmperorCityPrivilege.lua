local EmperorCityPrivilege = class("EmperorCityPrivilege", require("src.app.common.view.UIDialogNew"))

--privilege
function EmperorCityPrivilege:ctor()
    self.super.ctor(self, DialogType.tishi)
    
    self.privilege = wolf.UnitUIMgr:GetUINode(EmperorCityMgr.top_ui_root, "Layout_privilege/Panel_privilege")
    self.privilege:Show()

    self.pri_current = 0
    self.pri_page = wolf.UnitUIMgr:GetUINode(self.privilege, "Page")

    self.pri_next_button = wolf.UnitUIMgr:GetUINode(self.privilege, "PushButton_next")
    self.pri_before_button = wolf.UnitUIMgr:GetUINode(self.privilege, "PushButton_before")
    local function nextPriButton()
        local pri_index = self.pri_current - 1
        local function Callback()
            self:ShowPri(pri_index)
        end
        EmperorCityMgr.GetPrivilege(pri_index, Callback)
    end
    local function beforePriButton()
        local pri_index = self.pri_current + 1
        local function Callback()
            self:ShowPri(pri_index)
        end
        EmperorCityMgr.GetPrivilege(pri_index, Callback)
    end
    wolf.UnitUIMgr:GetUINode(self.pri_next_button, "img2"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, nextPriButton)
    wolf.UnitUIMgr:GetUINode(self.pri_before_button, "img2"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, beforePriButton)
end

function EmperorCityPrivilege:Start(index)
    self.super.Start(self, self.privilege, "", true, true, false)

    self:ShowPri(index)
end

function EmperorCityPrivilege:Over()
    self.privilege:Hide()

    self.super.Over(self)
end

--privillege
function EmperorCityPrivilege:ShowPri(index)
    self.pri_current = index

    if EmperorCityData.MinOfficialLevel == index then
        self.pri_before_button:SetIndex(1)
        self.pri_next_button:SetIndex(0)
    elseif EmperorCityData.MaxOfficialLevel == index then
        self.pri_next_button:SetIndex(1)
        self.pri_before_button:SetIndex(0)
    else
        self.pri_before_button:SetIndex(1)
        self.pri_next_button:SetIndex(1)
    end

    local priLabel = wolf.TranslateMgr:GetInstance():GetText("emperor_pri_" .. index)
    self:SetTitle(priLabel)

    self.pri_page:ClearPage()
    for _,content in ipairs(EmperorCityMgr.privilege[index]) do
        local str = Utils.GenerateHtmlStr({content,"new_common_24", EmperorCityData.PriContentSize})
        local richText = UIHelper.CreateRichText(str, EmperorCityData.PriContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.pri_page:AddPage(richText)
    end
end

return EmperorCityPrivilege
