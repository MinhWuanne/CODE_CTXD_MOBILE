local KindomGroupRankData = class("KindomGroupRankData")

function KindomGroupRankData:ctor(data)
    for k,v in pairs(data) do
        self[k] = clone(v)
    end
end

return KindomGroupRankData
