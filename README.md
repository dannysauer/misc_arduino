# misc_arduino

Miscellaneous Arduino and embedded projects.

## Projects

| Directory | Description |
|---|---|
| [`ac-controller/`](ac-controller/) | ESPHome firmware for XIAO ESP32S3 Sense — reads AC display via camera, controls AC via IR, integrates with Home Assistant |
| `Hello_World_LCD*/` | LCD hello-world sketches |
| `Lee_Retirement/` | Retirement countdown clock (Arduino Uno + LCD + DS1307 RTC) |
| `RTC_set/` | DS1307 RTC time-set utility |

## Checks

Commits run a few [pre-commit](https://pre-commit.com) hooks: whitespace
fixes, YAML syntax, markdownlint and shellcheck. A commit that changes the
enclosure's `.scad` files also regenerates its STLs, which needs OpenSCAD.
Set them up once:

```bash
pip install pre-commit
pre-commit install
```

pre-commit.ci runs the same hooks on pull requests, except the STL one.
