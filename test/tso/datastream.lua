-- test/tso/datastream.lua -- the extended attributes in the data stream of
-- the list panels are valid: every pair of SFE, MF and SA is checked against
-- the 3270 rules by mbt's t:badattrs. x3270 ignores an undefined value, IBM
-- Personal Communications refuses the screen with PROG753 and shows the title
-- only (#82). Needs an mbt with t:badattrs; an older one skips the test.
local panels = {
  { "LOG",    "SDSF SYSLOG" },
  { "DA",     "SDSF DA " },
  { "I",      "SDSF INPUT QUEUE DISPLAY" },
  { "O",      "SDSF OUTPUT ALL CLASSES" },
  { "H",      "SDSF HELD OUTPUT DISPLAY" },
  { "ST",     "SDSF STATUS DISPLAY" },
  { "PR",     "SDSF PRINTER DISPLAY" },
  { "INIT",   "SDSF INITIATOR DISPLAY" },
}

local failures = {}

local function check(t, what)
  for _, v in ipairs(t:badattrs()) do
    failures[#failures + 1] = what .. ": " .. v
  end
end

local function body(t)
  check(t, "SDSF primary option menu")
  for _, p in ipairs(panels) do
    t:type(p[1]):enter()
    t:expect(p[2])
    check(t, p[1])
    t:pf(8)
    check(t, p[1] .. " PF8")
    t:pf(7)
    check(t, p[1] .. " PF7")
    t:pf(3)
    t:expect("SDSF PRIMARY OPTION MENU")
    check(t, p[1] .. " END")
  end
end

return function(t)
  if not t.badattrs then
    print("this mbt has no t:badattrs: skipped")
    return
  end
  t:logon(); t:clear()
  t:type("ISPF"):enter()
  t:expect("Primary Option Menu")
  t:badattrs() -- the ISPF logo and menu are not ours; start counting here
  t:type("S"):enter()
  t:expect("SDSF PRIMARY OPTION MENU")
  local ok, err = pcall(body, t)
  if not ok then
    pcall(function() t:pf(3); t:pf(3); t:pf(3) end)
    pcall(function() t:logoff() end)
    error(err, 0)
  end
  t:pf(3)
  t:expect("Primary Option Menu")
  t:type("X"):enter()
  t:logoff()
  if #failures > 0 then
    error("invalid extended attribute in the data stream:\n  " .. table.concat(failures, "\n  "), 0)
  end
end
