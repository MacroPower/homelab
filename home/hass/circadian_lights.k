# The circadian_lights package shifts the color temperature of the Hue bulbs
# in the primary bedroom, the bedroom hallway, and the primary bathroom with
# the sun. The bulbs stay at _CL_DAY_KELVIN while the sun is up. From sunset
# until the sun is _CL_DARK_DEPTH degrees below the horizon, they warm in
# step with the sun's elevation to _CL_NIGHT_KELVIN, and at dawn they cool
# again on the same curve. The filament bulbs stop at 2202 K, and the Hue
# integration clamps each command to the bulb's range.
#
# input_number.circadian_lights_kelvin holds the temperature that the
# package last applied. Every two minutes the update automation moves each
# bulb that is on and still at that temperature to the new one. A bulb at
# another temperature or in a color mode, such as after you pick a Hue scene,
# keeps its color until it turns off. When a bulb turns on, the turn-on
# automation sets it to the applied temperature, unless it came on in a color
# mode. The smart_bulb_switches package also sets the temperature in its own
# turn-on commands, so the bulbs do not come on at their old color first.
import haconfig.models.frontend
import haconfig.strings

_CL_DAY_KELVIN = 4000
_CL_NIGHT_KELVIN = 2000
# The degrees below the horizon at which the bulbs reach _CL_NIGHT_KELVIN.
# 18 is full dark, the end of astronomical twilight.
_CL_DARK_DEPTH = 18
# Hue stores a color temperature in mireds, so a bulb reports a value a few
# kelvin from the one it got. A bulb within this many kelvin of the applied
# temperature still follows the schedule.
_CL_TOLERANCE_KELVIN = 50
# Each step moves the bulbs over this many seconds, so the shift does not
# show.
_CL_TRANSITION = 30

_CL_HELPER = "input_number.circadian_lights_kelvin"
# The template that reads the applied temperature, for turn-on commands in
# other packages.
_CL_KELVIN = "{{ states('${_CL_HELPER}') | int(${_CL_DAY_KELVIN}) }}"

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

    # HA restores the value after a restart, because it has no `initial`.
    inputNumbers.circadian_lights_kelvin = {
        name = "Circadian lights color temperature"
        icon = "mdi:theme-light-dark"
        min = _CL_NIGHT_KELVIN
        max = _CL_DAY_KELVIN
        step = 1
        mode = "box"
        unit_of_measurement = "K"
    }

    automations.circadian_lights_update = {
        description = "Move the bedroom, hallway, and bathroom bulbs that follow the schedule to the color temperature for the sun's elevation."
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
                    target = strings.jinja("""\
                        {% set f = (state_attr('sun.sun', 'elevation') + ${_CL_DARK_DEPTH}) / ${_CL_DARK_DEPTH} %}
                        {{ (${_CL_NIGHT_KELVIN} + (${_CL_DAY_KELVIN} - ${_CL_NIGHT_KELVIN}) * ([[f, 0] | max, 1] | min)) | round(0) | int }}
                    """)
                }
            }
            {condition = "template", value_template = "{{ target != applied }}"}
            {
                variables.follow = strings.jinja("""\
                    {% set ns = namespace(out=[]) %}
                    {% for l in lights if is_state(l, 'on') and state_attr(l, 'color_mode') == 'color_temp' %}
                      {% if ((state_attr(l, 'color_temp_kelvin') | int(0)) - (${_clWant})) | abs <= ${_CL_TOLERANCE_KELVIN} %}
                        {% set ns.out = ns.out + [l] %}
                      {% endif %}
                    {% endfor %}
                    {{ ns.out }}
                """)
            }
            # One command at a time keeps the Hue bridge under its rate limit.
            {
                repeat = {
                    for_each = "{{ follow }}"
                    sequence = [
                        {
                            action = "light.turn_on"
                            target.entity_id = "{{ repeat.item }}"
                            data = {color_temp_kelvin = "{{ target }}", transition = _CL_TRANSITION}
                            continue_on_error = True
                        }
                    ]
                }
            }
            {action = "input_number.set_value", target.entity_id = _CL_HELPER, data.value = "{{ target }}"}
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
