local LanguageView = class("LanguageView", require("src.app.common.view.UIDialogNew"))

-- 各个地区语言支持列表
-- <Translate ID="1" file="zh_CN.xml" />
-- <Translate ID="2" file="zh_HK.ini" />
-- <Translate ID="3" file="en_US.ini" />
-- <Translate ID="4" file="zh_VN.ini" />
-- <Translate ID="5" file="zh_KOR.ini" />
-- <Translate ID="6" file="zh_IDN.ini" />
-- <Translate ID="7" file="zh_IDEN.ini" />
-- <Translate ID="8" file="zh_JP.ini" />
local languages = {
    ["1"] = { "1", "2", "3", "4", "5", "6"},
    ["2"] = { "2", },
    ["3"] = { "3", "6", },
    ["4"] = { "4", },
    ["5"] = { "5", },
    ["6"] = { "7", "6",}, 
    ["7"] = { "7", "6",},
    ["8"] = { "8", },
    ["511"] = {"7", "6"},
    ["512"] = {"7", "6"},
    ["611"] = {"1", "7"},
    ["612"] = {"1", "7"},
    ["901"] = {"7"},
}

function LanguageView:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/language.layout", true)
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")

    self.box_check = wolf.UnitUIMgr:GetUINode(self.root, "box_check")
    self.box_check:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:_UpdateCheckboxItem(event)
    end)
    
    local button_change = wolf.UnitUIMgr:GetUINode(self.root, "dialog/btn")
    button_change:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_OnClickChange() end)
end

function LanguageView:Start()
    self.super.Start(self, self.root, "language_title", true, true, false)
    self.language_type = ClientLocalData.UserInfo.language
    self.languages = languages[ConstantConfig.buildChannel]
    if not self.languages then
        self.languages = languages[self.language_type]
    end

    self.root:Show()
    --
    
    self.toggle_enable = true
    self.box_check:SetItemNum(#self.languages)
end

function LanguageView:Over()
    self.root:Hide()

    self.super.Over(self)
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/language.layout")
end

function LanguageView:_UpdateCheckboxItem(event)
    local item = event:GetData_object()
    local ui   = item:GetUIControl()
    --
    local language_type = self.languages[item:GetIndex() + 1]
    wolf.UnitUIMgr:GetUINode(ui, "Label"):SetTextStr("not_translate_language_" .. tostring(language_type))
    --
    local toggle_button = wolf.UnitUIMgr:GetUINode(ui, "ToggleButton")
    if self.language_type == language_type then
        toggle_button:SetStatus(1)
    else
        toggle_button:SetStatus(0)
    end
    toggle_button:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function()
        if self.toggle_enable == true then
            self.language_type = 0
        end
    end)
    toggle_button:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function()
        if self.toggle_enable == true then
            self.language_type = language_type
            self.toggle_enable = false
            self.box_check:RefreshItem()
            self.toggle_enable = true
        end
    end)
end

function LanguageView:_OnClickChange()
    local need_restart = false
    if self.language_type ~= 0 and self.language_type ~= ClientLocalData.UserInfo.language then
        -- 保存选中语言
        ClientLocalData.UserInfo.language = self.language_type
        ClientLocalData.SaveUserInfo()
        --
        need_restart = true
        -- 设置SDK语言
        local args = {}
        args[1] = ClientLocalData.UserInfo.language
        SdkMgr.CallFunction("setSdkLanguage", SdkMgr.cjson.encode(args))
    end
    --
    PageMgr.CloseView()
    --
    if need_restart == true then
        Utils.Delay(function ( ... ) AppSystem.RestartLua() end, 0.2)
    end
end

return LanguageView
