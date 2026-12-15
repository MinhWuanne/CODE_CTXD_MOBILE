local UISimpleRewardView = class("UISimpleRewardView")

function UISimpleRewardView:ctor(  )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/ui_simple_reward.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/root")
    self.root:SetLocalAlpha(0)
    -- self:ChangeAnchorPoint()
end

function UISimpleRewardView:ChangeAnchorPoint( )

    local Change = nil
    Change = function ( root , parent )
        local child_count = root:GetChildNum()
        local child = nil
        self:ChangeAnchorPointToCenter(root,parent)
        for i=0,child_count - 1 do
            child = root:GetChildAt(i)
            Change(child,root)
        end
    end

    Change(self.root)
end

function UISimpleRewardView:ChangeAnchorPointToCenter( ui , parent )
    local size = ui:GetSize()
    local pos = ui:GetLocalPos()

    if parent then
        pos.x = pos.x - parent:GetSize().x / 2
        pos.y = pos.y - parent:GetSize().y / 2
    end

    ui:SetAnchorPoint(cc.p(0.5,0.5))
    ui:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
end

function UISimpleRewardView:Start( rewards,callBack )
    AudioMgr.PlaySound(AudioMgr.UISound.NewTask)

    local box_item = wolf.UnitUIMgr:GetUINode(self.root, "box_item")

    local function ShowItem( evt )
        local item = evt:GetData_object()
        local idx = item:GetIndex()
        local ui = item:GetUIControl()
        local reward = rewards[idx + 1]
        reward.tip = false
        UIicon.SetItem(ui, reward)
    end

    box_item:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ShowItem)

    local count = #rewards
    box_item:SetItemNum(count)

    self.callBack = callBack

    self.heros = {}

    for i=1,#rewards do
        local reward = rewards[i]
        local champId = reward.champId
        if champId then
            self.heros[#self.heros + 1] = champId
        end
    end

    self:ShowHeroView()
end

function UISimpleRewardView:ShowHeroView( )
    local champId = self.heros[1]

    if not champId then
        self:StartShow()
        return
    end 
    table.remove(self.heros,1)
    PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(champId,function ( ... )
        self:ShowHeroView()
    end))
end

function UISimpleRewardView:StartShow( )
    local time_fade_in = 0.3
    local time_show = 1.0
    local time_fade_out = 0.5

    local actions = {}
    local dis = self.root:GetSize().y / 2 -self.root:GetLocalPos().y
    local fade_in = wolf.DoFadeIn:Create(time_fade_in)
    local move = wolf.DoMoveTo:Create(time_fade_in, cc.p(self.root:GetLocalPos().x,-self.root:GetSize().y / 2))
    local spawn = wolf.DoSpawn:Create(fade_in, move)
    local delay = wolf.DoDelayTime:Create(time_show)
    local fade_out = wolf.DoFadeOut:Create(time_fade_out)
    local _move = wolf.DoMoveBy:Create(time_fade_out, cc.p(0,dis))
    local _spawn = wolf.DoSpawn:Create(fade_out, _move)
    local calfuc = wolf.DoCallFunc:Create(function ( ... )
        self:HideOver()
    end)
    actions[#actions + 1] = spawn
    actions[#actions + 1] = delay
    actions[#actions + 1] = _spawn
    actions[#actions + 1] = calfuc
    local action = wolf.DoSequence:Create(unpack(actions))
    self.root:RunAction(action)
end

function UISimpleRewardView:Stop( )
    self.root:RemoveAllAction()
end

function UISimpleRewardView:HideOver(  )
    self:Stop()
    self:Over()
end

function UISimpleRewardView:Over( )
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.ui)
    if self.callBack then
        self.callBack()
    end
end

return UISimpleRewardView