// palette.js is written by modules/home-manager/programs/claude.nix.
type Digit = '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9' | 'A' | 'B' | 'C' | 'D' | 'E' | 'F'

export declare const scheme: string
export declare const mode: 'light' | 'dark'
export declare const colors: Record<`base0${Digit}`, string>
