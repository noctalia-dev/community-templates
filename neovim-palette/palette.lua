return {
  mode = "{{ mode }}",
  dark = {
<* for name, value in colors *>
    ["{{ name }}"] = "{{ value.dark.hex }}",
<* endfor *>
  },
  light = {
<* for name, value in colors *>
    ["{{ name }}"] = "{{ value.light.hex }}",
<* endfor *>
  },
}
