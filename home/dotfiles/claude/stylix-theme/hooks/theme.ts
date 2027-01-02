import type { ThemeColors } from 'claude-code'

import { makeColors } from './make-colors.js'
import { colors as c, mode, scheme } from './palette.js'

const isDark = mode === 'dark'

const channels = (color: string) => [1, 3, 5].map(at => parseInt(color.slice(at, at + 2), 16))

const brightness = (color: string) => {
  const [r = 0, g = 0, b = 0] = channels(color)

  return 0.2126 * r + 0.7152 * g + 0.0722 * b
}

// "color" with "share" (0 to 1) of "other" mixed in.
function mix(color: string, other: string, share: number): string {
  const to = channels(other)

  return (
    '#' +
    channels(color)
      .map((v, i) => Math.round(v + ((to[i] ?? v) - v) * share).toString(16).padStart(2, '0'))
      .join('')
  )
}

// Darkest first. makeColors wants both groups in order, and not every scheme has them so.
const sorted = (...list: string[]) => [...list].sort((a, b) => brightness(a) - brightness(b))

// "share" is how far to go from the scheme's own colors towards more contrast: text
// towards white (black in a light scheme), and panels towards the background.
function build(share: number) {
  const panel = (color: string) => mix(color, c.base00, share)
  const words = (color: string) => mix(color, isDark ? '#ffffff' : '#000000', share)

  // The background stays the darkest surface in a dark scheme and the lightest in a light one.
  const lighter = (color: string) => (brightness(color) < brightness(c.base00) ? c.base00 : color)
  const [low = c.base00, high = c.base00] = sorted(lighter(panel(c.base01)), lighter(panel(c.base02)))
  const [page = c.base00, card = c.base00] = sorted(panel(c.base01), c.base00)
  const surfaces = isDark
    ? { 'surface-0': c.base00, 'surface-1': low, 'surface-2': high }
    : { 'surface-0': page, 'surface-1': card, 'surface-2': card }

  const text = sorted(words(c.base04), words(c.base05), words(isDark ? c.base06 : c.base05))
  const [primary = c.base05, secondary = c.base05, muted = c.base04] = isDark ? text.reverse() : text

  const made = makeColors({
    label: `Stylix ${scheme}`,
    only: mode,
    roles: { accent: c.base0D, danger: c.base08, success: c.base0B, warning: c.base0A, pro: c.base0E },
    [mode]: {
      gray: {
        anchors: { ...surfaces, 'text-primary': primary, 'text-secondary': secondary, 'text-muted': muted },
      },
      git: {
        added: c.base0B,
        removed: c.base08,
        modified: c.base0A,
        merged: c.base0E,
        closed: c.base08,
        conflicting: c.base09,
        draft: c.base04,
      },
    },
  })

  return {
    theme: made.theme,
    share,
    // The desktop app ignores a theme with a line like this.
    unpainted: made.problems.find(line => line.startsWith("Desktop won't paint")),
  }
}

// makeColors throws on colors it cannot order, which a larger share may also solve.
function attempt(share: number): { theme?: ThemeColors; share: number; unpainted?: string } {
  try {
    return build(share)
  } catch (error) {
    return { share, unpainted: error instanceof Error ? error.message : String(error) }
  }
}

// Change the scheme only as far as the app needs to accept it.
let result = attempt(0)

for (let step = 1; result.unpainted !== undefined && step <= 9; step++) {
  result = attempt(step / 10)
}

export const { theme, share, unpainted } = result
