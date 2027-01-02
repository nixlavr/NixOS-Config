import type { Register } from 'claude-code'

import { theme, unpainted } from './theme.js'

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    if (theme === undefined || unpainted !== undefined) {
      $.ui.toast(`Stylix theme not applied: ${unpainted}`)
    } else {
      await $.theme.set({ colors: theme })
    }

    return next(e)
  })
}
