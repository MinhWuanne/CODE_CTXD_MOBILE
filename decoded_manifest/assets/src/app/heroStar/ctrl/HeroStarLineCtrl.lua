local HeroStarLineCtrl = class("HeroStarLineCtrl")

function HeroStarLineCtrl:ctor()
    self.LINECNT = 18
    self.lineList = {}
end

function HeroStarLineCtrl:Start()
    for i = 1, self.LINECNT, 1 do
        local line = require("src.app.technologyNew.view.TechnologyLine").new()
        line:SetTechBarImg("jiangxinglu_jihuo_guangzhu_bg1", "jiangxinglu_jihuo_guangzhu_bg2")
        line:GetTechBarObj():NotReleaseByParent()
        table.insert(self.lineList, line)
    end
end

function HeroStarLineCtrl:Over()
    for _, line in ipairs(self.lineList) do
        line:GetTechBarObj():LeaveParent()
        line:GetTechBarObj():UnActive()
    end
    self.lineList = {}
end

function HeroStarLineCtrl:BorrowLine()
    if #self.lineList > 0 then
        return table.remove(self.lineList, 1)  
    else
        local line = require("src.app.technologyNew.view.TechnologyLine").new()
        line:SetTechBarImg("jiangxinglu_jihuo_guangzhu_bg1", "jiangxinglu_jihuo_guangzhu_bg2")
        table.insert(self.lineList, line)
        return self:BorrowLine()
    end
end

function HeroStarLineCtrl:ReturnLine(line)
    line:GetTechBarObj():LeaveParent()
    table.insert(self.lineList, line)
end

return HeroStarLineCtrl