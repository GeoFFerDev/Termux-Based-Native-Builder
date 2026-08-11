# Design reference · A reusable Material 3 teal palette

This is a **generic, reusable design token set** for native Compose apps — a
low-glare teal/mint scheme that's easy on the eyes in both light and dark mode.
Borrow it or adapt it. (No app code — just the palette + rationale.)

## Why teal
Teal sits near the middle of the visible spectrum (lowest blue-light strain),
reads well in daylight and at night, and pairs cleanly with both light and dark
surfaces. It avoids the harshness of pure white/violet contrast.

## Dark mode (cool, low-glare)
| Token | Hex | Use |
|---|---|---|
| background | `#0A0F1C` | app bg |
| surface | `rgba(14,21,38,0.9)` | scrims |
| card | `#121928` | cards |
| surfaceMid | `#182031` | raised surfaces |
| surfaceHigh | `#223047` | dialogs/menus |
| border | `rgba(201,228,220,0.2)` | outlines |
| text | `#F1F7F7` | primary text |
| textSecondary | `#BDCCC9` | secondary text |
| textMuted | `#94A6A2` | captions/labels |
| **accent** | `#35D0B4` | accented text/fills |
| accentGradient | `#1FA88F` | gradient partner |
| onAccent | `#062B24` | text on accent |

## Light mode (airy, gentle)
| Token | Hex | Use |
|---|---|---|
| background | `#F5F8F7` | app bg |
| card | `#FFFFFF` | cards |
| surfaceMid | `#E7ECE9` | raised surfaces |
| border | `rgba(16,57,66,0.15)` | outlines |
| text | `#102B2E` | primary text |
| textSecondary | `#47615F` | secondary text |
| textMuted | `#6E8480` | captions |
| **accent** | `#0E8A74` | accented text (readable on white) |
| accentGradient | `#0FAF93` | gradient partner |
| onAccent | `#FFFFFF` | text on accent |

## Notes
- Light-mode **accent is darker** (`#0E8A74`) so accent text reads on white.
- Dark-mode **muted text is bright enough** (`#94A6A2`) to read in daylight.
- Semantic colors: mint `#34D399` for success, amber `#FBBF24` for warn,
  red `#F87171` for error — used only where meaningful, not decoratively.
- Avoid pure black backgrounds and high-saturation neon accents for eye comfort.