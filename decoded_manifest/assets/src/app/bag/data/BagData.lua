local BagData = class("BagData")

function BagData:ctor(data)
    for k, v in pairs(data) do
        self[k] = clone(v)
    end
end

return BagData
