# PaperWork
The damn bureaucracy is now in Garry's Mod!

[![Steam Subscriptions](https://img.shields.io/steam/subscriptions/1?logo=steam)](https://steamcommunity.com/sharedfiles/filedetails/?id=1)

## Console Variables
| Name | Description |
| -    | -           |
| `pw_html_render_resolution <int>` | Width of HTML panel and its texture |
| `pw_html_render_limit <int>`      | Limit of HTML panels |
| `pw_html_render_distance <int>`   | Render distance |

## API Extension
```lua
enum PaperWork.ORIENTATION {
    PORTRAIT
    ALBUM
}
```

Addon provides "pw_html_renderable" entity which can be used to draw any HTML content in 3D space