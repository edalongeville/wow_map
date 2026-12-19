-- Small helpers every file uses.
local _, ns = ...

-- Calls a game function that Forever may block or not have; nil instead of an error.
function ns.Try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b = pcall(fn, ...)
  if ok then return a, b end
  return nil
end

function ns.Print(message)
  print(("|cff33ff99ForeverMap|r: %s"):format(message))
end
