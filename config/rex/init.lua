-- Migrated from kitty (/Users/sandeep/.config/kitty/kitty.conf)

-- kitty.conf:2145 map kitty_mod+t set_tab_title
rex.bind("ctrl+shift+t", "client.tab.rename")

-- kitty.conf:2408 and 2519 map kitty_mod+r / ctrl+shift+r load_config_file
rex.bind("ctrl+shift+r", "client.config.reload")

-- kitty.conf:2482-2483 word movement sent as alt+b / alt+f
rex.bind("alt+left", "pane.send_key", { key = "alt+b" })
rex.bind("alt+right", "pane.send_key", { key = "alt+f" })

-- kitty.conf:2505-2508 resize_window
rex.bind("ctrl+shift+up", "pane.resize", { direction = "up", amount = 5 })
rex.bind("ctrl+shift+down", "pane.resize", { direction = "down", amount = 5 })
rex.bind("ctrl+shift+left", "pane.resize", { direction = "left", amount = 5 })
rex.bind("ctrl+shift+right", "pane.resize", { direction = "right", amount = 5 })

-- kitty.conf:2511-2512 launch --location=hsplit / vsplit
rex.bind("shift+cmd+enter", "pane.split", { direction = "down" })
rex.bind("cmd+enter", "pane.split", { direction = "right" })

-- kitty.conf:2527 map shift+enter send_text all \e\r
rex.bind("shift+enter", "pane.send_key", { key = "alt+enter" })

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: f20f6874e5632524
dofile("/Users/sandeep/.config/rex/plugins/leaf/init.lua").setup({ bin = { "/Users/sandeep/.local/bin/leaf" } })
-- open: idle classic extensions:fd19da63781f056d
-- <<< leaf <<<
