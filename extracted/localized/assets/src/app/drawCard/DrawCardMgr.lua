require "src.app.drawCard.DrawCardConstants"
DrawCardMgr = tableEx("DrawCardMgr",DrawCardMgr)

DrawCardMgr.ShowBuyCoinTips = true

function DrawCardMgr.Init()
end

function DrawCardMgr.Free()
end

function DrawCardMgr.Start()
    Utils.SetLogTagEnable( "DrawCard",false )
    DrawCardMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/draw_card.layout")
    DrawCardMgr.tavernCtrl = (require "src.app.drawCard.ctrl.TavernCtrl").new()
    DrawCardMgr.tavernCtrl:Start()
    -- DrawCardMgr.ui = wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_draw_card")
    -- DrawCardMgr.ui:Hide()
    if not DrawCardMgr.drawCardCtrl then
        DrawCardMgr.drawCardCtrl = (require "src.app.drawCard.ctrl.DrawCardCtrl").new()
    end

    DrawCardMgr.drawCardCtrl:Start()
    -- DrawCardMgr.drawCardView = (require "src.app.drawCard.view.DrawCardView").new()
    -- DrawCardMgr.drawCardView:Start()
    DrawCardMgr.AddTitle()
    DrawCardMgr.isStarted = true
    GuideMgr.CheckShow()
end

function DrawCardMgr.Over()
    DrawCardMgr.drawCardCtrl:Over()
    DrawCardMgr.drawCardCtrl = nil

    DrawCardMgr.tavernCtrl:Over()
    DrawCardMgr.tavernCtrl = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI(DrawCardMgr.layout)
    DrawCardMgr.layout = nil

    DrawCardMgr.isStarted = false
end

function DrawCardMgr.AddTitle( )
    UITitle.SetTitle("DrawCardMgr", "draw_card.layout", 4, "title_jiuguan")
end

function DrawCardMgr.Update(delta)
    if DrawCardMgr.isStarted and DrawCardMgr.cardRotateView then
        DrawCardMgr.cardRotateView:Update(delta)
    end
end

