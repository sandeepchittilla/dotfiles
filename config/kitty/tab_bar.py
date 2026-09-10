# Custom tab title renderer, used by tab_title_template via {custom}.
#
# Shows the manually set tab title (ctrl+shift+t) when there is one,
# otherwise falls back to the working directory of the active window
# plus the foreground process when it is not a plain shell.

import os

from kitty.boss import get_boss

HOME = os.path.expanduser('~')
SHELLS = ('zsh', 'bash', 'fish', 'sh')


def shorten_path(wd):
    if not wd:
        return '~'
    short = wd.replace(HOME, '~', 1)
    if short.count('/') <= 2:
        return short
    return '…/' + '/'.join(wd.split('/')[-2:])


def draw_title(data):
    fmt = data['fmt']
    tab_id = data['tab_id']
    boss = get_boss()
    tab = boss.tab_for_id(tab_id)

    manual_name = (getattr(tab, 'name', '') if tab else '') or ''
    tab_manager = boss.os_window_map.get(tab.os_window_id) if tab else None
    is_active = tab_manager is not None and tab_manager.active_tab is tab

    if manual_name:
        body = manual_name
    else:
        body = shorten_path(data['tab'].active_wd)
        exe = data['tab'].active_oldest_exe.lstrip('-')
        if exe and exe not in SHELLS:
            body += ' · ' + exe

    if is_active:
        dark = fmt.fg._2d353b
        return f' {dark}{fmt.bold}{data["index"]}: {body}{fmt.nobold}'
    return f' {fmt.fg._a7c080}{data["index"]}{fmt.fg.tab}: {fmt.fg._dbbc7f}{body}{fmt.fg.tab}'
