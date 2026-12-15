
Waiting = Waiting or {}

-----

local waiting_count = 0

-----

function Waiting.Init()
    print('Waiting.Init')
    --
    Waiting.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/waiting.layout", true)
    wolf.UnitUIMgr:GetInstance():SetUILevel(Waiting.ui_root, 10)
    if not Waiting.ui_root then
        print('Waiting init failed')
        return
    end
    Waiting.ui_root:Hide()
    --
    Waiting.ui_waiting = wolf.UnitUIMgr:GetUINode(Waiting.ui_root, "layout_waiting/waiting")
    Waiting.ui_tips    = wolf.UnitUIMgr:GetUINode(Waiting.ui_root, "layout_tips/tips")
    --
    print('Waiting init success')
end

-- tips : 右下角可选提示信息
function Waiting.Show(tips)
    Waiting.ui_root:Show()
    --
    Waiting.ui_waiting:Hide()
    Waiting.ui_waiting:PlayShow()
    --
    if not tips or type(tips) ~= type(tips) then
        tips = ""
    end
    Waiting.ui_tips:SetTextStr(tips)
    Waiting.ui_tips:Hide()
    Waiting.ui_tips:PlayShow()
    --
    waiting_count = waiting_count+1
end

function Waiting.Hide()
    if waiting_count > 0 then
        waiting_count = waiting_count-1
        if 0 == waiting_count then       
            Waiting.ui_root:Hide()
            Waiting.ui_waiting:Hide()
            Waiting.ui_tips:Hide()
        end
    else
        print("Waiting.Hide error")
    end
end
