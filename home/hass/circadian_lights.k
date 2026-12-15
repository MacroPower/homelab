# The circadian_lights package sets the color temperature and the brightness
# of the Hue bulbs in the primary bedroom, the bedroom hallway, and the
# primary bathroom by the time of day.
#
# The color follows the sun. The bulbs stay at _CL_DAY_KELVIN while the sun
# is up. From sunset until the sun is _CL_DARK_DEPTH degrees below the
# horizon, they warm in step with the sun's elevation to _CL_NIGHT_KELVIN,
# and at dawn they cool again on the same curve. The filament bulbs stop at
# 2202 K, and the Hue integration clamps each command to the bulb's range.
#
# The brightness follows the clock in the evening and the sun in the
# morning. The bulbs stay at 100% until _CL_DIM_START_HOUR, dim evenly to
# _CL_NIGHT_BRIGHTNESS by midnight, and stay there until dawn. From dawn
# they brighten on the color's curve, back to 100% at sunrise.
#
# input_number.circadian_lights_kelvin and
# input_number.circadian_lights_brightness hold the values that the package
# last applied. Every two minutes the update automation moves each bulb that
# is on and still at an applied value to the new one, separately for the
# color and the brightness. A bulb that you set to another color or
# brightness, such as with a Hue scene or a paddle hold, keeps that value
# until it turns off. When a bulb turns on, the turn-on automation sets it to
# the applied color, unless it came on in a color mode. The
# smart_bulb_switches package sets the applied color and brightness in its
# own turn-on commands, so the bulbs do not come on at their old values
# first.
import haconfig.models.frontend
import haconfig.strings

_CL_DAY_KELVIN = 4000
_CL_NIGHT_KELVIN = 2000
# The degrees below the horizon at which the bulbs reach _CL_NIGHT_KELVIN.
# 18 is full dark, the end of astronomical twilight.
_CL_DARK_DEPTH = 18
# The hour, from 12 to 23, inclusive, at which the evening dim starts. The
# dim ends at midnight.
_CL_DIM_START_HOUR = 22
# The brightness, in percent, at the end of the evening dim.
_CL_NIGHT_BRIGHTNESS = 20
# Hue stores a color temperature in mireds, so a bulb reports a value a few
# kelvin from the one it got. A bulb within this many kelvin of the applied
# temperature still follows the schedule.
_CL_TOLERANCE_KELVIN = 50
# The same tolerance for brightness, on HA's scale from 0 to 255.
_CL_TOLERANCE_BRIGHTNESS = 3
# Each step moves the bulbs over this many seconds, so the shift does not
# show.
_CL_TRANSITION = 30

_CL_HELPER = "input_number.circadian_lights_kelvin"
_CL_BRIGHTNESS_HELPER = "input_number.circadian_lights_brightness"
# The templates that read the applied values, for turn-on commands in other
# packages.
_CL_KELVIN = "{{ states('${_CL_HELPER}') | int(${_CL_DAY_KELVIN}) }}"
_CL_BRIGHTNESS = "{{ states('${_CL_BRIGHTNESS_HELPER}') | int(100) }}"

_clLights = [
    # Primary bedroom
    "light.hue_color_downlight_1"
    "light.hue_color_downlight_2"
    "light.hue_color_downlight_3"
    "light.hue_color_downlight_4"
    "light.hue_color_spotlight_1"
    "light.hue_color_spotlight_2"
    # Bedroom hallway
    "light.hue_color_downlight_5"
    "light.hue_color_downlight_6"
    "light.hue_color_downlight_7"
    # Primary bathroom
    "light.hue_color_downlight_8"
    "light.hue_color_downlight_9"
    "light.hue_color_downlight_10"
    "light.hue_color_lamp_10"
    "light.hue_filament_bulb_1"
    "light.hue_filament_bulb_2"
    "light.hue_filament_bulb_3"
    "light.hue_filament_bulb_4"
]

# _clWant renders the applied temperature, clamped to the range of the
# light that Jinja variable `l` names.
_clWant = "[[applied, state_attr(l, 'min_color_temp_kelvin') | int(0)] | max, state_attr(l, 'max_color_temp_kelvin') | int(100000)] | min"

circadian_lights = frontend.Package {
    name = "circadian_lights"

    # HA restores each value after a restart, because neither sets
    # `initial`.
    inputNumbers = {
        circadian_lights_kelvin = {
            name = "Circadian lights color temperature"
            icon = "mdi:theme-light-dark"
            min = _CL_NIGHT_KELVIN
            max = _CL_DAY_KELVIN
            step = 1
            mode = "box"
            unit_of_measurement = "K"
        }
        circadian_lights_brightness = {
            name = "Circadian lights brightness"
            icon = "mdi:brightness-6"
            min = _CL_NIGHT_BRIGHTNESS
            max = 100
            step = 1
            mode = "box"
            unit_of_measurement = "%"
        }
    }

    automations.circadian_lights_update = {
        description = "Move the bedroom, hallway, and bathroom bulbs that follow the schedule to the color temperature and brightness for the time of day."
        mode = "single"
        triggers = [
            {trigger = "time_pattern", minutes = "/2"}
            {trigger = "homeassistant", event = "start"}
        ]
        conditions = [
            {condition = "template", value_template = "{{ state_attr('sun.sun', 'elevation') is number }}"}
        ]
        actions = [
            {
                variables = {
                    lights = _clLights
                    applied = "{{ states('${_CL_HELPER}') | int(0) }}"
                    applied_pct = "{{ states('${_CL_BRIGHTNESS_HELPER}') | int(0) }}"
                    # 1 while the sun is up, 0 from full dark until dawn.
                    sun = strings.jinja("""\
                        {% set f = (state_attr('sun.sun', 'elevation') + ${_CL_DARK_DEPTH}) / ${_CL_DARK_DEPTH} %}
                        {{ [[f, 0] | max, 1] | min }}
                    """)
                    target = "{{ (${_CL_NIGHT_KELVIN} + (${_CL_DAY_KELVIN} - ${_CL_NIGHT_KELVIN}) * sun) | round(0) | int }}"
                    # Afternoon and evening follow the clock, and the night
                    # and morning follow the sun.
                    target_pct = strings.jinja("""\
                        {% set h = now().hour + now().minute / 60 %}
                        {% set f = [[(24 - h) / (24 - ${_CL_DIM_START_HOUR}), 0] | max, 1] | min if h >= 12 else sun %}
                        {{ (${_CL_NIGHT_BRIGHTNESS} + (100 - ${_CL_NIGHT_BRIGHTNESS}) * f) | round(0) | int }}
                    """)
                }
            }
            {condition = "template", value_template = "{{ target != applied or target_pct != applied_pct }}"}
            {
                variables.steps = strings.jinja("""\
                    {% set ns = namespace(out=[]) %}
                    {% for l in lights if is_state(l, 'on') %}
                      {% set color = target != applied
                         and state_attr(l, 'color_mode') == 'color_temp'
                         and ((state_attr(l, 'color_temp_kelvin') | int(0)) - (${_clWant})) | abs <= ${_CL_TOLERANCE_KELVIN} %}
                      {% set level = target_pct != applied_pct
                         and ((state_attr(l, 'brightness') | int(-1000)) - (applied_pct * 255 / 100) | round(0)) | abs <= ${_CL_TOLERANCE_BRIGHTNESS} %}
                      {% set data = dict(transition=${_CL_TRANSITION}) %}
                      {% if color %}{% set data = dict(data, color_temp_kelvin=target) %}{% endif %}
                      {% if level %}{% set data = dict(data, brightness_pct=target_pct) %}{% endif %}
                      {% if color or level %}
                        {% set ns.out = ns.out + [dict(entity_id=l, data=data)] %}
                      {% endif %}
                    {% endfor %}
                    {{ ns.out }}
                """)
            }
            # One command at a time keeps the Hue bridge under its rate limit.
            {
                repeat = {
                    for_each = "{{ steps }}"
                    sequence = [
                        {
                            action = "light.turn_on"
                            target.entity_id = "{{ repeat.item.entity_id }}"
                            data = "{{ repeat.item.data }}"
                            continue_on_error = True
                        }
                    ]
                }
            }
            {action = "input_number.set_value", target.entity_id = _CL_HELPER, data.value = "{{ target }}"}
            {action = "input_number.set_value", target.entity_id = _CL_BRIGHTNESS_HELPER, data.value = "{{ target_pct }}"}
        ]
    }

    automations.circadian_lights_turn_on = {
        description = "Set a bedroom, hallway, or bathroom bulb that turns on to the applied color temperature, unless it came on in a color mode."
        mode = "parallel"
        triggers = [
            {trigger = "state", entity_id = _clLights, from = ["off", "unavailable"], to = "on"}
        ]
        actions = [
            {variables = {l = "{{ trigger.entity_id }}", applied = "{{ states('${_CL_HELPER}') | int(0) }}"}}
            {
                condition = "template"
                value_template = strings.jinja("""\
                    {{ applied > 0
                       and state_attr(l, 'color_mode') == 'color_temp'
                       and ((state_attr(l, 'color_temp_kelvin') | int(0)) - (${_clWant})) | abs > ${_CL_TOLERANCE_KELVIN} }}
                """)
            }
            {action = "light.turn_on", target.entity_id = "{{ l }}", data = {color_temp_kelvin = "{{ applied }}", transition = 1}}
        ]
    }
}
