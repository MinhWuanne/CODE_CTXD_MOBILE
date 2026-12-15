
-- 用于通用标签
UITab = UITab or {}

-- ui    (父节点)
-- hor_w (长度)
-- title (标题数组)
-- func  (回调函数)
-- hor_w_hint (若传入该值表示需使用page可滑动的版本)
function UITab.MakeTabHor(ui, hor_w, title, func, hor_w_hint)
    assert(ui, "UITab.MakeTabHor ui error")
    --
    local tabs = {}
    --
    local ui_root_tab = wolf.UnitUIMgr:CreateUITemplate("ui_tab_hor")
    UIHelper.SetUISize(ui_root_tab, hor_w)
    --
    local ui_root_tab_right = wolf.UnitUIMgr:GetUINode(ui_root_tab, "right")
    ui_root_tab_right:SetLocalPos(cc.p(hor_w-207, 0))
    --
    hor_w = hor_w-44
    assert(hor_w > 0, "UITab.MakeTabHor hor_w error")
    if hor_w_hint and hor_w_hint <= hor_w then
        hor_w_hint = nil
    end
    --
    local ui_tab  = wolf.UnitUIMgr:GetUINode(ui_root_tab, "tab")
    local ui_page = wolf.UnitUIMgr:GetUINode(ui_root_tab, "page")
    if hor_w_hint then
        UIHelper.SetUISize(ui_tab,  hor_w_hint)
        UIHelper.SetUISize(ui_page, hor_w)
        --
        ui_tab:LeaveParent()
        ui_tab:SetLocalPos(cc.p(0,0))
        ui_page:AddPage(ui_tab)
    else
        UIHelper.SetUISize(ui_tab,  hor_w)
        UIHelper.SetUISize(ui_page, hor_w)
    end
    --
    ui:AddChild(ui_root_tab)
    --
    local num = #title
    local hor = 120
    if hor_w_hint then
        hor = hor_w_hint/num
    else
        hor = hor_w/num
    end
    assert(hor > 120, "UITab.MakeTabHor hor_w/num error")
    for i=1,num do
        local ui_tab_item = wolf.UnitUIMgr:CreateUITemplate("ui_tab_hor_item")
        UIHelper.SetUISize(ui_tab_item, hor)
        ui_tab_item:SetLocalPos(cc.p(hor*(num-i), 0))
        ui_tab:AddChild(ui_tab_item)
        --
        local ui_con_text = wolf.UnitUIMgr:GetUINode(ui_tab_item, "con_text")
        ui_con_text:SetLocalPos(cc.p((hor-120)*0.5, 0))
        --
        local ui_text_0 = wolf.UnitUIMgr:GetUINode(ui_con_text, "0/label")
        ui_text_0:SetTextStr(title[num-i+1])
        local ui_text_1 = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/label")
        ui_text_1:SetTextStr(title[num-i+1])
        --
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_0, function() ui_con_text:SetIndex(0) end)
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_1, function() ui_con_text:SetIndex(1) end)
        --
        tabs[num-i+1] = ui_tab_item
    end
    --
    if func and "function" == type(func) then
        ui_tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, func)
    end
    --
    ui_tab:MakeTab()
    ui_tab:InitTab(0)
    --
    return ui_tab, tabs, ui_page
end

-- ui    (父节点)
-- hor_w (长度)
-- title (标题数组)
-- func  (回调函数)
function UITab.MakeTabHorDlg(ui, hor_w, title, func)
    assert(ui, "UITab.MakeTabHorDlg ui error")
    --
    local tabs = {}
    --
    local ui_root_tab = wolf.UnitUIMgr:CreateUITemplate("ui_tab_hor_dlg")
    UIHelper.SetUISize(ui_root_tab, hor_w)
    --
    local ui_root_tab_bottom = wolf.UnitUIMgr:GetUINode(ui_root_tab, "bottom")
    UIHelper.SetUISize(ui_root_tab_bottom, hor_w)
    --
    hor_w = hor_w-30
    assert(hor_w > 0, "UITab.MakeTabHorDlg hor_w error")
    local ui_tab = wolf.UnitUIMgr:GetUINode(ui_root_tab, "tab")
    UIHelper.SetUISize(ui_tab, hor_w)
    --
    ui:AddChild(ui_root_tab)
    --
    local num = #title
    hor_w = hor_w/num
    if hor_w > 300 then hor_w = 300 end
    assert(hor_w > 150, "UITab.MakeTabHorDlg hor_w/num error")
    for i=1,num do
        local ui_tab_item = wolf.UnitUIMgr:CreateUITemplate("ui_tab_hor_item_dlg")
        UIHelper.SetUISize(ui_tab_item, hor_w)
        ui_tab_item:SetLocalPos(cc.p(hor_w*(num-i), 0))
        ui_tab:AddChild(ui_tab_item)
        --
        local ui_con_text = wolf.UnitUIMgr:GetUINode(ui_tab_item, "con_text")
        ui_con_text:SetLocalPos(cc.p((hor_w-150)*0.5, 0))
        --
        local ui_text_0 = wolf.UnitUIMgr:GetUINode(ui_con_text, "0/label")
        ui_text_0:SetTextStr(title[num-i+1])
        local ui_text_1 = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/label")
        ui_text_1:SetTextStr(title[num-i+1])
        --
        local ui_light = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/light")
        UIHelper.SetUISize(ui_light, hor_w-10)
        ui_light:SetLocalPos(cc.p(-(hor_w-150)*0.5 + 5, 0))
        --
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_0, function() ui_con_text:SetIndex(0) end)
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_1, function() ui_con_text:SetIndex(1) end)
        --
        tabs[num-i+1] = ui_tab_item
    end
    --
    if func and "function" == type(func) then
        ui_tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, func)
    end
    --
    ui_tab:MakeTab()
    ui_tab:InitTab(0)
    --
    return ui_tab, tabs
end

-- ui    (父节点)
-- hor_w (长度)
-- hor_h (高度)
-- title (标题数组)
-- func  (回调函数)
function UITab.MakeTabVer(ui, hor_w, hor_h, title, func)
    assert(ui, "UITab.MakeTabVer ui error")
    --
    if not hor_h then hor_h = 680 end
    --
    local tabs = {}
    --
    local ui_root_tab = wolf.UnitUIMgr:CreateUITemplate("ui_tab_ver")
    UIHelper.SetUISize(ui_root_tab, hor_w, hor_h)
    --
    local ui_root_tab_right = wolf.UnitUIMgr:GetUINode(ui_root_tab, "right")
    UIHelper.SetUISize(ui_root_tab_right, 29, hor_h)
    ui_root_tab_right:SetLocalPos(cc.p(hor_w-16, 0))
    --
    local num = #title
    --
    local hor_h_hint = 60+78*num+10*(num-1)
    if hor_h_hint <= hor_h then
        hor_h_hint = nil
    end
    --
    local ui_tab  = wolf.UnitUIMgr:GetUINode(ui_root_tab, "tab")
    local ui_page = wolf.UnitUIMgr:GetUINode(ui_root_tab, "page")
    if hor_h_hint then
        UIHelper.SetUISize(ui_tab,  hor_w-20, hor_h_hint)
        UIHelper.SetUISize(ui_page, hor_w-20, hor_h)
        --
        ui_tab:LeaveParent()
        ui_tab:SetLocalPos(cc.p(0,0))
        ui_page:AddPage(ui_tab)
        --
        hor_h = hor_h_hint
    else
        UIHelper.SetUISize(ui_tab,  hor_w-20, hor_h)
        UIHelper.SetUISize(ui_page, hor_w-20, hor_h)
    end
    --
    ui:AddChild(ui_root_tab)
    --
    for i=1,num do
        local item_w = hor_w-30
        --
        local ui_tab_item = wolf.UnitUIMgr:CreateUITemplate("ui_tab_ver_item")
        UIHelper.SetUISize(ui_tab_item, item_w)
        ui_tab_item:SetLocalPos(cc.p(10, hor_h-30-78*(num-i+1)-10*(num-i)))
        ui_tab:AddChild(ui_tab_item)
        --
        local ui_con_text = wolf.UnitUIMgr:GetUINode(ui_tab_item, "con_text")
        --
        local ui_text_0 = wolf.UnitUIMgr:GetUINode(ui_con_text, "0/label")
        UIHelper.SetUISize(ui_text_0, item_w-70)
        ui_text_0:SetTextStr(title[num-i+1])
        local ui_text_1 = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/label")
        UIHelper.SetUISize(ui_text_1, item_w-70)
        ui_text_1:SetTextStr(title[num-i+1])
        --
        local ui_image_0 = wolf.UnitUIMgr:GetUINode(ui_con_text, "0/image")
        UIHelper.SetUISize(ui_image_0, item_w)
        local ui_image_1 = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/image")
        UIHelper.SetUISize(ui_image_1, item_w+15)
        --
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_0, function() ui_con_text:SetIndex(0) end)
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_1, function() ui_con_text:SetIndex(1) end)
        --
        tabs[num-i+1] = ui_tab_item
    end
    --
    if func and "function" == type(func) then
        ui_tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, func)
    end
    --
    ui_tab:MakeTab()
    ui_tab:InitTab(0)
    --
    return ui_tab, tabs, ui_page
end

-- ui    (父节点)
-- hor_w (长度)
-- hor_h (高度)
-- title (标题数组)
-- func  (回调函数)
function UITab.MakeTabVerR(ui, hor_w, hor_h, title, func)
    assert(ui, "UITab.MakeTabVerR ui error")
    --
    if not hor_h then hor_h = 640 end
    --
    local tabs = {}
    --
    local ui_root_tab = wolf.UnitUIMgr:CreateUITemplate("ui_tab_ver_r")
    UIHelper.SetUISize(ui_root_tab, hor_w, hor_h)
    --
    local num = #title
    --
    local hor_h_hint = 60+78*num+10*(num-1)
    if hor_h_hint <= hor_h then
        hor_h_hint = nil
    end
    --
    local ui_tab  = wolf.UnitUIMgr:GetUINode(ui_root_tab, "tab")
    local ui_page = wolf.UnitUIMgr:GetUINode(ui_root_tab, "page")
    if hor_h_hint then
        UIHelper.SetUISize(ui_tab,  hor_w, hor_h_hint)
        UIHelper.SetUISize(ui_page, hor_w, hor_h)
        --
        ui_tab:LeaveParent()
        ui_tab:SetLocalPos(cc.p(0,0))
        ui_page:AddPage(ui_tab)
        --
        hor_h = hor_h_hint
    else
        UIHelper.SetUISize(ui_tab,  hor_w, hor_h)
        UIHelper.SetUISize(ui_page, hor_w, hor_h)
    end
    --
    ui:AddChild(ui_root_tab)
    --
    for i=1,num do
        local item_w = hor_w-10
        --
        local ui_tab_item = wolf.UnitUIMgr:CreateUITemplate("ui_tab_ver_r_item")
        UIHelper.SetUISize(ui_tab_item, item_w)
        ui_tab_item:SetLocalPos(cc.p(0, hor_h-30-78*(num-i+1)-10*(num-i)))
        ui_tab:AddChild(ui_tab_item)
        --
        local ui_con_text = wolf.UnitUIMgr:GetUINode(ui_tab_item, "con_text")
        --
        local ui_text_0 = wolf.UnitUIMgr:GetUINode(ui_con_text, "0/label")
        UIHelper.SetUISize(ui_text_0, item_w-5)
        ui_text_0:SetTextStr(title[num-i+1])
        local ui_text_1 = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/label")
        UIHelper.SetUISize(ui_text_1, item_w-5)
        ui_text_1:SetTextStr(title[num-i+1])
        --
        local ui_image_0 = wolf.UnitUIMgr:GetUINode(ui_con_text, "0/image")
        UIHelper.SetUISize(ui_image_0, item_w)
        local ui_image_1 = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/image")
        UIHelper.SetUISize(ui_image_1, item_w+15)
        --
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_0, function() ui_con_text:SetIndex(0) end)
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_1, function() ui_con_text:SetIndex(1) end)
        --
        tabs[num-i+1] = ui_tab_item
    end
    --
    if func and "function" == type(func) then
        ui_tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, func)
    end
    --
    ui_tab:MakeTab()
    ui_tab:InitTab(0)
    --
    return ui_tab, tabs, ui_page
end

-- ui    (父节点)
-- hor_w (长度)
-- hor_h (高度)
-- title (标题数组)
-- func  (回调函数)
function UITab.MakeTabVerDlg(ui, hor_w, hor_h, title, func)
    assert(ui, "UITab.MakeTabVerDlg ui error")
    --
    if not hor_h then hor_h = 680 end
    --
    local tabs = {}
    --
    local ui_root_tab = wolf.UnitUIMgr:CreateUITemplate("ui_tab_ver_dlg")
    UIHelper.SetUISize(ui_root_tab, hor_w, hor_h)
    --
    local ui_root_tab_right = wolf.UnitUIMgr:GetUINode(ui_root_tab, "right")
    UIHelper.SetUISize(ui_root_tab_right, hor_h, 16)
    ui_root_tab_right:SetLocalPos(cc.p(hor_w+2, 0))
    --
    local ui_tab = wolf.UnitUIMgr:GetUINode(ui_root_tab, "tab")
    UIHelper.SetUISize(ui_tab, hor_w, hor_h)
    --
    ui:AddChild(ui_root_tab)
    --
    local num = #title
    for i=1,num do
        local item_w = hor_w-10
        --
        local ui_tab_item = wolf.UnitUIMgr:CreateUITemplate("ui_tab_ver_item_dlg")
        UIHelper.SetUISize(ui_tab_item, item_w)
        ui_tab_item:SetLocalPos(cc.p(10, hor_h-30-53*(num-i+1)-10*(num-i)))
        ui_tab:AddChild(ui_tab_item)
        --
        local ui_con_text = wolf.UnitUIMgr:GetUINode(ui_tab_item, "con_text")
        --
        local ui_text_0 = wolf.UnitUIMgr:GetUINode(ui_con_text, "0/label")
        UIHelper.SetUISize(ui_text_0, item_w)
        ui_text_0:SetTextStr(title[num-i+1])
        local ui_text_1 = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/label")
        UIHelper.SetUISize(ui_text_1, item_w)
        ui_text_1:SetTextStr(title[num-i+1])
        --
        local ui_image_0 = wolf.UnitUIMgr:GetUINode(ui_con_text, "0/image")
        UIHelper.SetUISize(ui_image_0, item_w)
        local ui_image_1 = wolf.UnitUIMgr:GetUINode(ui_con_text, "1/image")
        UIHelper.SetUISize(ui_image_1, item_w+2)
        --
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_0, function() ui_con_text:SetIndex(0) end)
        ui_tab_item:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_1, function() ui_con_text:SetIndex(1) end)
        --
        tabs[num-i+1] = ui_tab_item
    end
    --
    if func and "function" == type(func) then
        ui_tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, func)
    end
    --
    ui_tab:MakeTab()
    ui_tab:InitTab(0)
    --
    return ui_tab, tabs
end
