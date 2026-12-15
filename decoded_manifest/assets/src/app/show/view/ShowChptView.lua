local ShowChptView = class("ShowChptView")

function ShowChptView:ctor()
    
end

function ShowChptView:Start()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/show_chapters.layout",true)
    local curtain1 = wolf.UnitUIMgr:GetUINode(self.ui, "curtain1") 
    local curtain2 = wolf.UnitUIMgr:GetUINode(self.ui, "curtain2") 
    local curtain3 = wolf.UnitUIMgr:GetUINode(self.ui, "curtain3") 
    local curtain4 = wolf.UnitUIMgr:GetUINode(self.ui, "curtain4") 
    local iveye    = wolf.UnitUIMgr:GetUINode(curtain3, "iveye") 

    curtain1:Hide()
    curtain2:Hide()
    curtain3:Hide()
    curtain4:Hide()

    UIHelper.SetUISize(wolf.UnitUIMgr:GetUINode(curtain1, "c"), WViewMgr.Width/WViewMgr.Scale, WViewMgr.Height/WViewMgr.Scale)
    UIHelper.SetUISize(wolf.UnitUIMgr:GetUINode(curtain4, "c"), WViewMgr.Width/WViewMgr.Scale, WViewMgr.Height/WViewMgr.Scale)
    UIHelper.SetUISize(wolf.UnitUIMgr:GetUINode(curtain2, "c"), WViewMgr.Width/WViewMgr.Scale, WViewMgr.Height/WViewMgr.Scale)

    local function Continue3()
        TrackerMgr.SendClickStoryEvent()
        StoryMgr.Show(10563,ShowMgr.GoSelectCountry)
    end

    local function Continue2()
        curtain2:Hide()
        curtain3:Show()
        local act = iveye:GetImage():GetAction()
        act:Play()
        local function OnOver()
            StoryMgr.Show(10561,function ( ... )
                curtain3:Hide()
                curtain4:PlayShow()
                curtain4:AddEventLua(Evt.Evt_Core_UI_Show_Over, function ()
                    wolf.UnitUIMgr:GetUINode(curtain4, "tbtn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Continue3)
                    wolf.UnitUIMgr:GetUINode(curtain4, "lbtip"):Show()
                end)
            end)
        end
        act:AddEventLua(Evt.Evt_Core_Action_Over, OnOver)
        TrackerMgr.SendClickStoryEvent()
    end

    local function Continue1()
        curtain1:Hide()
        curtain2:PlayShow()
        curtain2:AddEventLua(Evt.Evt_Core_UI_Show_Over, function ()
            wolf.UnitUIMgr:GetUINode(curtain2, "tbtn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Continue2)
            wolf.UnitUIMgr:GetUINode(curtain2, "lbtip"):Show()
            -- TrackerMgr.SendClickStoryEvent()
        end)
        TrackerMgr.SendClickStoryEvent()
    end

    local bg1 = wolf.UnitUIMgr:GetUINode(curtain1, "title1bg")
    local bg2 = wolf.UnitUIMgr:GetUINode(curtain1, "title2bg")
    bg1:Hide()
    bg2:Hide()

    curtain1:PlayShow()
    curtain1:AddEventLua(Evt.Evt_Core_UI_Show_Over, function ()
        bg1:PlayShow()
        bg2:PlayShow()

        bg1:AddEventLua(Evt.Evt_Core_UI_Show_Over, function () 
            bg1:SetLocalScale(cc.p(1,-1))
            bg1:SetLocalSkew(cc.p(25,0))
            bg1:SetLocalDeltaPos(cc.p(0,10+145))
            bg1:SetLocalColor({r = 0, g = 0, b = 0, a = 30})
        end)

        bg2:AddEventLua(Evt.Evt_Core_UI_Show_Over, function () 
            bg2:SetLocalScale(cc.p(1,-1))
            bg2:SetLocalSkew(cc.p(40,0))
            bg2:SetLocalDeltaPos(cc.p(0,10+90))
            bg2:SetLocalColor({r = 0, g = 0, b = 0, a = 30})
        end)

        wolf.UnitUIMgr:GetUINode(curtain1, "tbtn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Continue1)
        wolf.UnitUIMgr:GetUINode(curtain1, "lbtip"):Show()
        TrackerMgr.SendClickStoryEvent()
    end)
end

function ShowChptView:Over()
    if self.ui then
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/show_chapters.layout")
        self.ui = nil
    end
end

return ShowChptView



