-- Small helpers every file uses.
local _, ns = ...

local function Pass(ok, ...)
  if ok then return ... end
  return nil
end

-- Calls a game function that Forever may block or not have; nil instead of an error.
function ns.Try(fn, ...)
  if type(fn) ~= "function" then return nil end
  return Pass(pcall(fn, ...))
end

function ns.Print(message)
  print(("|cff33ff99ForeverMap|r: %s"):format(message))
end
