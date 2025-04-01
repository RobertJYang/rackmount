local alternative_names = Input

local result = {}
for match in (alternative_names..','):gmatch("(.-)"..',') do
    table.insert(result, match)
end

return result