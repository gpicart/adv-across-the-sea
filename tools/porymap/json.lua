-- A Lua table as JSON: a list when it has a first item or is empty, an object
-- by its names otherwise.
local Json = {}

local function quoted(text)
  return '"' .. text:gsub('[%c"\\]', function(letter) return ("\\u%04x"):format(letter:byte()) end) .. '"'
end

local function list(value)
  local out = {}
  for i, item in ipairs(value) do out[i] = Json.write(item) end
  return "[" .. table.concat(out, ",") .. "]"
end

local function object(value)
  local names, out = {}, {}
  for name in pairs(value) do names[#names + 1] = name end
  table.sort(names)
  for i, name in ipairs(names) do out[i] = quoted(name) .. ":" .. Json.write(value[name]) end
  return "{" .. table.concat(out, ",") .. "}"
end

function Json.write(value)
  if type(value) == "table" then return (value[1] ~= nil or next(value) == nil) and list(value) or object(value) end
  return type(value) == "string" and quoted(value) or tostring(value)
end

return Json
