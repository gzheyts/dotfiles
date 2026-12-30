# Nord theme for ranger — self-written (no upstream nord port exists).
# Palette: https://www.nordtheme.com/docs/colors-and-palettes
# Colors are approximated to 256-color (xterm) indices; the original 24-bit
# hex values are given in comments. Accurate truecolor was deliberately
# avoided: ranger's curses UI is safest with 256-color palettes.

from ranger.gui.color import bold, default, default_colors, normal, reverse
from ranger.gui.colorscheme import ColorScheme

# Polar Night (backgrounds)
NORD0 = 235    # #2E3440
NORD1 = 236    # #3B4252
NORD2 = 237    # #434C5E
NORD3 = 238    # #4C566A
# Snow Storm (foregrounds)
NORD4 = 253    # #D8DEE9
NORD5 = 254    # #E5E9F0
NORD6 = 255    # #ECEFF4
# Frost (cool accents)
NORD7 = 109    # #8FBCBB
NORD8 = 110    # #88C0D0
NORD9 = 111    # #81A1C1
NORD10 = 67    # #5E81AC
# Aurora (warm accents)
NORD11 = 131   # #BF616A
NORD12 = 173   # #D08770
NORD13 = 179   # #EBCB8B
NORD14 = 108   # #A3BE8C
NORD15 = 139   # #B48EAD


class Nord(ColorScheme):
    progress_bar_color = NORD8

    def use(self, context):
        fg, bg, attr = default_colors

        if context.reset:
            return default_colors

        elif context.in_browser:
            if context.selected:
                bg = NORD1
                fg = NORD6
                attr = normal
            else:
                attr = normal

            if context.empty or context.error:
                bg = NORD11
                fg = NORD0

            if context.border:
                fg = NORD3

            if context.media:
                if context.image:
                    fg = NORD13
                elif context.video:
                    fg = NORD11
                elif context.audio:
                    fg = NORD7
                else:
                    fg = NORD14

            if context.container:
                attr |= bold
                fg = NORD15

            if context.directory:
                attr |= bold
                fg = NORD8

            elif context.executable and not any((
                    context.media, context.container, context.fifo,
                    context.socket)):
                attr |= bold
                fg = NORD14

            if context.socket:
                fg = NORD15
                attr |= bold

            if context.fifo or context.device:
                fg = NORD13
                if context.device:
                    attr |= bold

            if context.link:
                fg = NORD8 if context.good else NORD11

            if context.tag_marker and not context.selected:
                attr |= bold
                if fg in (NORD11, NORD15, NORD12):
                    fg = NORD6
                else:
                    fg = NORD11

            if not context.selected and (context.cut or context.copied):
                fg = NORD3
                attr |= bold

            if context.main_column:
                if context.selected:
                    attr |= bold
                if context.marked:
                    attr |= bold
                    fg = NORD13

            if context.badinfo:
                if attr & reverse:
                    bg = NORD11
                else:
                    fg = NORD11

            if context.inactive_pane:
                fg = NORD3

        elif context.in_titlebar:
            attr |= bold
            if context.hostname:
                fg = NORD11 if context.bad else NORD14
            elif context.directory:
                fg = NORD8
            elif context.tab:
                if context.good:
                    bg = NORD9
            elif context.link:
                fg = NORD7

        elif context.in_statusbar:
            if context.permissions:
                if context.good:
                    fg = NORD14
                elif context.bad:
                    bg = NORD11
                    fg = NORD6

            if context.marked:
                attr |= bold | reverse
                fg = NORD13

            if context.frozen:
                attr |= bold | reverse
                fg = NORD7

            if context.message:
                if context.bad:
                    attr |= bold
                    fg = NORD11

            if context.loaded:
                bg = self.progress_bar_color

            if context.vcsinfo:
                fg = NORD9
                attr &= ~bold

            if context.vcscommit:
                fg = NORD13
                attr &= ~bold

            if context.vcsdate:
                fg = NORD7
                attr &= ~bold

        if context.text and context.highlight:
            attr |= reverse

        if context.in_taskview:
            if context.title:
                fg = NORD8

            if context.selected:
                attr |= reverse

            if context.loaded:
                if context.selected:
                    fg = self.progress_bar_color
                else:
                    bg = self.progress_bar_color

        if context.vcsfile and not context.selected:
            attr &= ~bold
            if context.vcsconflict:
                fg = NORD11
            elif context.vcschanged:
                fg = NORD13
            elif context.vcsunknown:
                fg = NORD11
            elif context.vcsstaged:
                fg = NORD14
            elif context.vcssync:
                fg = NORD14
            elif context.vcsignored:
                fg = default

        elif context.vcsremote and not context.selected:
            attr &= ~bold
            if context.vcssync or context.vcsnone:
                fg = NORD14
            elif context.vcsbehind:
                fg = NORD11
            elif context.vcsahead:
                fg = NORD7
            elif context.vcsdiverged:
                fg = NORD15
            elif context.vcsunknown:
                fg = NORD11

        return fg, bg, attr
