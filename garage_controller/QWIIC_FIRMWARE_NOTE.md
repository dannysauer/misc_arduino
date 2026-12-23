# ESPHome and the onboard STEMMA QT / Qwiic connector

The carrier intentionally has no separate Qwiic connector or I2C wiring. Plug the sensor chain into U2's onboard STEMMA QT connector.

On the ESP32 Feather V2, the onboard STEMMA QT supply shares a firmware-controlled power rail with the onboard NeoPixel. Arduino and CircuitPython enable that rail automatically. With ESPHome, verify that the board-specific NeoPixel/I2C power control is driven high if the I2C bus appears present but the attached sensors are not powered.

This note deliberately does not hard-code an ESPHome YAML fragment because component syntax can change between ESPHome releases. Use the current ESPHome GPIO/output documentation and the Adafruit Feather V2 board definition when implementing it.
