local leader = "ctrl+s"

local function bind(key, action, args)
  rex.bind(leader .. ">" .. key, action, args)
end

-- Pass through / reload
bind(leader, "pane.send_key", { key = leader })
bind("r", "client.config.reload")

-- Sessions
bind("shift+n", "session.new")
bind("u", "session.switch")
rex.bind("ctrl+shift+[", "session.previous")
rex.bind("ctrl+shift+]", "session.next")

-- Tabs
bind("c", "client.tab.new")
bind("n", "client.tab.next")
bind("p", "client.tab.previous")
bind(",", "client.tab.rename")
bind("shift+7", "client.tab.close")
rex.bind("ctrl+shift+left", "client.tab.move", { direction = "backward" })
rex.bind("ctrl+shift+right", "client.tab.move", { direction = "forward" })

for tab_number = 1, 9 do
  bind(tostring(tab_number), "client.tab.goto", { index = tab_number })
end

-- Pane focus
bind("h", "pane.focus", { direction = "left" })
bind("j", "pane.focus", { direction = "down" })
bind("k", "pane.focus", { direction = "up" })
bind("l", "pane.focus", { direction = "right" })
rex.bind("ctrl+shift+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+shift+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+shift+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+shift+l", "pane.focus", { direction = "right" })

-- Splits
bind("v", "pane.split", { direction = "right" })
bind("s", "pane.split", { direction = "down" })

-- Resize
bind("shift+h", "pane.resize", { direction = "left" })
bind("shift+j", "pane.resize", { direction = "down" })
bind("shift+k", "pane.resize", { direction = "up" })
bind("shift+l", "pane.resize", { direction = "right" })

-- Pane actions
bind("e", "pane.close_others")
bind("z", "pane.zoom")
bind("[", "pane.copy_mode.enter")
