SCardPool = SCardPool or {}

local path1 = "Data/Art/Frame/pic/miniCard.module"
local path2 = "Data/Art/BG/card_donghua_kuang.png"

SCardView = class("SCardView")
function SCardView:ctor() 
    self.rtview = display.newModule()
    self.rtview:NotReleaseByParent()
    self.rtview:SetFileInfo(path1)
    self.rtview:SetResData(ShowCfg.herolist[math.random(1,#ShowCfg.herolist)])
    self.rtview:SetLocalScale(0.7)

    self.frame = display.newFrame()
    self.frame:NotReleaseByParent()
    self.frame:SetImage(path2)
    self.frame:SetAnchorPoint(cc.p(0.5,0.5))
    self.frame:SetLocalScale(cc.p(0.64,0.72))
    self.rtview:AddChild(self.frame)

    self.rtview:SetVisible(false)
end

function SCardView:SetParent(parent)
    if parent then
        parent:AddChild(self.rtview)
    end
end

function SCardView:Show(from,to,rotate,scale,cb)
    self.rtview:SetLocalPos(from)
    self.rtview:SetLocalScale(cc.p(0.2,0.2))
    self.rtview:SetVisible(true)
    self.rtview:SetLocalAlpha(255)
  
    local a1  = wolf.DoSpawn:Create(wolf.DoMoveBy:Create(2.5,cc.pSub(to,from)),wolf.DoScaleTo:Create(2.5,1),
        wolf.DoEaseExponentialIn:Create(wolf.DoFadeOut:Create(2.5)))
    local seq = wolf.DoSequence:Create(a1,wolf.DoCallFunc:Create(function ()
        if cb then cb() end
    end))
    self.rtview:RunAction(seq)  
end

function SCardView:LeaveParent()
    if self.rtview then
        self.rtview:SetVisible(false)
        self.rtview:LeaveParent()
        self.rtview:SetLocalRotate(0)
        self.rtview:SetLocalScale(cc.p(1,1))
        self.rtview:SetLocalPos(cc.p(0,0))
    end
end

function SCardView:Free()
    if self.rtview then
        self:LeaveParent()
        self.rtview:SetResData("")
        self.rtview:UnActive()
        self.rtview = nil
    end
    if self.frame then
        self.frame:LeaveParent()
        self.frame:SetResData("")
        self.frame:UnActive()
        self.frame = nil
    end
end

function SCardPool.Init()

end

function SCardPool.Start()
    SCardPool.viewpool = {}
    for idx=1,SCardMgr.NUM do
        table.insert(SCardPool.viewpool,SCardView.new())
    end
end

function SCardPool.Over()
    if SCardPool.viewpool then
        for k,rp in pairs(SCardPool.viewpool) do
            rp:Free()
        end
    end
    SCardPool.viewpool = {}
end

function SCardPool.Free()
end

function SCardPool.BorrowCard(parent)
    if #SCardPool.viewpool > 0 then
        local cardview = table.remove(SCardPool.viewpool)
        -- print("借出卡牌,剩余:"..#SCardPool.viewpool)
        cardview:SetParent(parent)
        return cardview
    else
        local cardview = SCardView.new()
        cardview:SetParent(parent)
        table.insert(SCardPool.viewpool,cardview)
        return SCardPool.BorrowCard()
    end
end

function SCardPool.ReturnCard(cardview)
    cardview:LeaveParent()
    table.insert(SCardPool.viewpool, cardview)
    -- print("归还卡牌,剩余:"..#SCardPool.viewpool)
end



