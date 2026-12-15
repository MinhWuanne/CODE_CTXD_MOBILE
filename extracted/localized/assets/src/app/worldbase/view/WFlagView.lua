--部队目标旗子
WFlagView = class("WFlagView")

function WFlagView:ctor()
    self.node  = display.newNode()
    self.node:NotReleaseByParent()

	--1.旗子
	self.flagamr = display.newDragonBones()
	self.flagamr:SetFileInfo("Data/Art/DragonBones/chaqi/chaqi.xml")
	self.flagamr:SetResData("chaqi/chaqi")
    self.flagamr:SetRenderLayer(1)
    self.node:AddChild(self.flagamr)
	--2.英雄头像
    self.tparmy = wolf.UnitUIMgr:CreateUITemplate("world_army_icon", true)
    self.tparmy:SetRenderLayer(2)
    self.tparmy:Hide()

    self.ivicon = wolf.UnitUIMgr:GetUINode(self.tparmy, "icon_clip/iv_icon")
    self.ivname = wolf.UnitUIMgr:GetUINode(self.tparmy, "lbname")
    self.tparmy:SetLocalPos(cc.p(-45,128))
    self.node:AddChild(self.tparmy)

    self.lasticon = ""
end

--添加父节点
function WFlagView:SetParent()
    WViewMgr.MindNd:AddChild(self.node)
end

--离开父节点
function WFlagView:LeaveParent()
    self.tparmy:SetLocalPos(cc.p(-45,128))
    self.flagamr:SetLocalPos(cc.p(0,0))
    self.flagamr:RemoveAllAction()
    self.node:LeaveParent()
end

--更新旗子位置
function WFlagView:UpdatePos(pos)
    self.node:SetLocalPos(pos)
end 

--设置英雄状态(移动|等待)
function WFlagView:Free()
    if self.node then
        self.node:UnActive()
        self.node = nil
    end
end

--显示
function WFlagView:PlayShow(heropic,heroname)
    if self.lasticon ~= heropic then
        self.lasticon = heropic
        UIicon.SetIcon(self.ivicon,102,heropic)
    end
    self.flagamr:Show()
    self.ivname:SetTextStr(heroname..Utils.GetString("world_ui_jinjun"))

    self.flagamr:Show()
    self.flagamr:Play()
    self.tparmy:Show()

    local topos = self.flagamr:GetLocalPos()
    self.flagamr:SetLocalPos(cc.pAdd(topos,cc.p(0,170)))
    self.tparmy:SetLocalPos(cc.pAdd(cc.pAdd(topos,cc.p(-45,128)),cc.p(0,170)))

    local action = wolf.DoEaseOut:Create(wolf.DoMoveTo:Create(0.08, topos), 0.08)
    action:AddEventLua(Evt.Evt_Core_DoAction_Over, function() self.flagamr:Play() end)
    self.flagamr:RunAction(action)
    self.tparmy:RunAction(wolf.DoEaseOut:Create(wolf.DoMoveTo:Create(0.08, cc.pAdd(topos,cc.p(-45,128))), 0.08))
end 

--显示
function WFlagView:Show(heropic,heroname)
    UIicon.SetIcon(self.ivicon,102,heropic)
    self.ivname:SetTextStr(heroname..Utils.GetString("world_ui_jinjun"))
    self.flagamr:Show()
    self.tparmy:Show()
end 

--显示
function WFlagView:Hide()
    self.flagamr:Stop()
    self.flagamr:Hide()
    self.tparmy:Hide()
end 