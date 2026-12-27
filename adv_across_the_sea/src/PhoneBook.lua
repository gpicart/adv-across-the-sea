-- The PHONE's pages and its cursors.  Pure Lua: a page is a region, with the
-- three tabs of src/PhoneTabs.lua, and a road can be opened to see who is on
-- it.  Each list keeps where its cursor was.
local folder = (...):gsub("[^.]+$", "")
local ListCursor = require(folder .. "ListCursor")
local PhoneTabs = require(folder .. "PhoneTabs")

local PhoneBook = {}
PhoneBook.__index = PhoneBook

local function newList(items) return { items = items, chosen = 1, top = 0 } end

local function newPage(page)
  local lists, tabs = {}, PhoneTabs.of(page.contacts)
  for index, id in ipairs(PhoneTabs.ORDER) do lists[index] = newList(tabs[id]) end
  return { id = page.id, name = page.name, lists = lists, tab = 1 }
end

-- `pages`: { id, name, contacts }, those with nobody left out; `rows`: how
-- many are seen at once in a tab, and `rows.road`, on an open road; `first`:
-- the id of the page to open.
function PhoneBook.new(pages, rows, first)
  local self = setmetatable({ pages = {}, rows = rows, at = 1 }, PhoneBook)
  for _, page in ipairs(pages) do
    if #page.contacts > 0 then
      self.pages[#self.pages + 1] = newPage(page)
      if page.id == first then self.at = #self.pages end
    end
  end
  return self
end

function PhoneBook:page() return self.pages[self.at] end

-- What is seen, and how many rows it has.
function PhoneBook:list()
  local page = self:page()
  if page.road then return page.road, self.rows.road end
  return page.lists[page.tab], self.rows.tab
end

-- What the cursor is on, a contact or a road; nil in an empty tab.
function PhoneBook:item()
  local list = self:list()
  return list.items[list.chosen]
end

-- Who the cursor is on.
function PhoneBook:contact()
  local item = self:item()
  return item and not item.contacts and item or nil
end

-- Up and down; whether it moved.
function PhoneBook:move(by, held)
  local list, rows = self:list()
  return ListCursor.move(list, #list.items, rows, by, held)
end

-- To the tab beside.  An open road closes.
function PhoneBook:turnTab(by)
  local page = self:page()
  page.road = nil
  page.tab = (page.tab - 1 + by) % #page.lists + 1
  return true
end

-- To another region; whether there is one.
function PhoneBook:turn(by)
  if #self.pages < 2 then return false end
  self.at = (self.at - 1 + by) % #self.pages + 1
  return true
end

-- The road under the cursor; whether there is one.
function PhoneBook:open()
  local item = self:item()
  if not (item and item.contacts) then return false end
  local road = newList(item.contacts)
  road.id, road.name = item.id, item.name
  self:page().road = road
  return true
end

-- Back to the roads; whether one was open.
function PhoneBook:close()
  local page = self:page()
  local wasOpen = page.road ~= nil
  page.road = nil
  return wasOpen
end

local function placeOf(items, id)
  for index, item in ipairs(items) do
    if id and item.id == id then return index end
  end
end

-- New items in a list, with the cursor on whoever it was on.
local function refill(list, items, rows)
  local held = list.items[list.chosen]
  list.items = items
  list.chosen = placeOf(items, held and held.id) or math.max(1, math.min(list.chosen, #items))
  ListCursor.follow(list, #items, rows)
end

function PhoneBook:refreshPage(page, contacts)
  local tabs = PhoneTabs.of(contacts)
  for index, id in ipairs(PhoneTabs.ORDER) do refill(page.lists[index], tabs[id], self.rows.tab) end
  if not page.road then return end
  local index = placeOf(tabs.roads, page.road.id)
  if index then
    refill(page.road, tabs.roads[index].contacts, self.rows.road)
  else
    page.road = nil
  end
end

-- The contacts are asked again after a call, which can change them.
function PhoneBook:refresh(contactsOf)
  for _, page in ipairs(self.pages) do self:refreshPage(page, contactsOf(page.id)) end
end

-- As src/PhoneScreen.lua draws it.
function PhoneBook:view()
  local page, list = self:page(), self:list()
  return { region = page.name, regions = #self.pages, tab = PhoneTabs.ORDER[page.tab],
    road = page.road and page.road.name, items = list.items, chosen = list.chosen, top = list.top }
end

return PhoneBook
