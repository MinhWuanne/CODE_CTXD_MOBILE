local ItemData = class("ItemData")

function ItemData:ctor(data)
    for k, v in pairs(data) do
        self[k] = clone(v)
    end
end

return ItemData
