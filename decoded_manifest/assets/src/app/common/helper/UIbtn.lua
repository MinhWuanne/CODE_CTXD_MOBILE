
-- 用于辅助btn
UIbtn = UIbtn or {}

-- ui   (按钮模板)
-- text (按钮文字)
-- func (按钮回调)
function UIbtn.MakeBtn(ui, text, func)
    assert(ui, "UIbtn.MakeBtn ui error")
    --
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    if func then
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    end
    --
    local label = wolf.UnitUIMgr:GetUINode(ui, "btn/label")
    label:SetTextStr(text)
end

function UIbtn.ForbidBtn(ui)
    assert(ui, "UIbtn.ForbidBtn ui error")
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:UIForbid()
end

function UIbtn.ActiveBtn(ui)
    assert(ui, "UIbtn.ActiveBtn ui error")
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:UIActive()
end

function UIbtn.MakeBtnLarge(ui, num, text, func)
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    if func then
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    end
    --
    for i=1,9 do
        local label = wolf.UnitUIMgr:GetUINode(ui, "btn/" .. i)
        if label then
            label:Hide()
        end
    end
    local label = wolf.UnitUIMgr:GetUINode(ui, "btn/" .. num)
    label:SetTextStr(text)
    label:Show()
end

function UIbtn.ForbidBtnLarge(ui)
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:UIForbid()
end

function UIbtn.ActiveBtnLarge(ui)
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:UIActive()
end
