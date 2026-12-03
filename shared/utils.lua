Utils = Utils or {}

function Utils.Debug(msg, ...)
    if not Config or not Config.Debug then return end

    local side = IsDuplicityVersion() and 'SERVER' or 'CLIENT'
    local formatted = select('#', ...) > 0 and tostring(msg):format(...) or tostring(msg)

    print(('^3[yoda-courier-contracts:%s:DEBUG]^7 %s'):format(side, formatted))
end

function Utils.Error(msg, ...)
    local side = IsDuplicityVersion() and 'SERVER' or 'CLIENT'
    local formatted = select('#', ...) > 0 and tostring(msg):format(...) or tostring(msg)

    print(('^1[yoda-courier-contracts:%s:ERROR]^7 %s'):format(side, formatted))
end