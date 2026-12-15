--世界服用池
PPoolMgr = PPoolMgr or {}

PPoolMgr.LIMITS = {
    ["Hand"]  = 1,
}

function PPoolMgr.Init()
    --城市bb
    PPoolMgr.handpool  = {}
    for idx=1,PPoolMgr.LIMITS["Hand"] do
        table.insert(PPoolMgr.handpool,PHandView.new())
    end
end

function PPoolMgr.Start()
end

function PPoolMgr.Over()
end

function PPoolMgr.Free()
    local function Free(pool)
        for k,item in pairs(pool) do
            item:Free()
        end
    end
    Free(PPoolMgr.handpool)
end

--借出手操
function PPoolMgr.BorrowHand()
    if #PPoolMgr.handpool > 0 then
        local handview = table.remove(PPoolMgr.handpool)
        handview:SetParent()
        -- print("借出手操,剩余:"..#PPoolMgr.handpool)
        return handview
    else
        table.insert(PPoolMgr.handpool,PHandView.new())
        return PPoolMgr.BorrowHand()
    end
end

--归还手操
function PPoolMgr.ReturnHand(handview)
    if handview then
        handview:LeaveParent()
        table.insert(PPoolMgr.handpool, handview)
        -- print("归还手操,剩余:"..#PPoolMgr.handpool)
    end
end


--释放池子资源
function PPoolMgr.FreeRes(pool)
    if pool == nil then return end
    for k,model in pairs(pool) do
        model:FreeRes()
    end
end

--加载池子资源
function PPoolMgr.LoadRes(pool)
    if pool == nil then return end
    for k,model in pairs(pool) do
        model:LoadRes()
    end
end

