-- The PHONE's pages and its cursor.  Pure Lua: a page is a region with its
-- contacts, and each one keeps where its cursor was.
local PhoneBook = {}
PhoneBook.__index = PhoneBook

-- `pages`: { id, name, contacts }, those with nobody left out; `rows`: how
-- many contacts are seen at once; `first`: the id of the page to open.
function PhoneBook.new(pages, rows, first)
  local self = setmetatable({ pages = {}, rows = rows, at = 1 }, PhoneBook)
  for _, page in ipairs(pages) do
    if #page.contacts > 0 then
      self.pages[#self.pages + 1] = { id = page.id, name = page.name, contacts = page.contacts, chosen = 1, top = 0 }
      if page.id == first then self.at = #self.pages end
    end
  end
  return self
end

function PhoneBook:page() return self.pages[self.at] end

function PhoneBook:contact()
  local page = self:page()
  return page and page.contacts[page.chosen]
end

-- The page scrolls only as far as it takes to see the cursor.
local function follow(page, rows)
  local last = math.max(0, #page.contacts - rows)
  page.top = math.min(last, math.max(page.chosen - rows, math.min(page.top, page.chosen - 1)))
end

-- Up and down.  From one end it goes round to the other, but not while the
-- button is `held`.  Whether it moved.
function PhoneBook:move(by, held)
  local page = self:page()
  local to = page.chosen + by
  if to < 1 or to > #page.contacts then
    if held or #page.contacts < 2 then return false end
    to = to < 1 and #page.contacts or 1
  end
  page.chosen = to
  follow(page, self.rows)
  return true
end

-- To another region; whether there is one.
function PhoneBook:turn(by)
  if #self.pages < 2 then return false end
  self.at = (self.at - 1 + by) % #self.pages + 1
  return true
end

local function placeOf(contacts, id)
  for index, contact in ipairs(contacts) do
    if id and contact.id == id then return index end
  end
end

-- The contacts are asked again after a call, which can change them and their
-- order.  The cursor stays on whoever it was on.
function PhoneBook:refresh(contactsOf)
  for _, page in ipairs(self.pages) do
    local id = page.contacts[page.chosen].id
    page.contacts = contactsOf(page.id)
    page.chosen = placeOf(page.contacts, id) or math.max(1, math.min(page.chosen, #page.contacts))
    follow(page, self.rows)
  end
end

-- As src/PhoneScreen.lua draws it.
function PhoneBook:view()
  local page = self:page()
  return { region = page.name, regions = #self.pages, contacts = page.contacts, chosen = page.chosen, top = page.top }
end

return PhoneBook
