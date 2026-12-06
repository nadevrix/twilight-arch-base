#!/usr/bin/env python3
"""Disable Realtek Auto-Mute and unmute analog playback (HP ALC236)."""
from ctypes import CDLL, POINTER, c_char_p, c_int, c_long, c_size_t, c_uint, c_void_p, byref, create_string_buffer

alsa = CDLL("libasound.so.2")
alsa.snd_mixer_open.argtypes = [POINTER(c_void_p), c_int]
alsa.snd_mixer_open.restype = c_int
alsa.snd_mixer_attach.argtypes = [c_void_p, c_char_p]
alsa.snd_mixer_attach.restype = c_int
alsa.snd_mixer_selem_register.argtypes = [c_void_p, c_void_p, c_void_p]
alsa.snd_mixer_selem_register.restype = c_int
alsa.snd_mixer_load.argtypes = [c_void_p]
alsa.snd_mixer_load.restype = c_int
alsa.snd_mixer_first_elem.argtypes = [c_void_p]
alsa.snd_mixer_first_elem.restype = c_void_p
alsa.snd_mixer_elem_next.argtypes = [c_void_p]
alsa.snd_mixer_elem_next.restype = c_void_p
alsa.snd_mixer_selem_get_name.argtypes = [c_void_p]
alsa.snd_mixer_selem_get_name.restype = c_char_p
alsa.snd_mixer_selem_is_enumerated.argtypes = [c_void_p]
alsa.snd_mixer_selem_is_enumerated.restype = c_int
alsa.snd_mixer_selem_get_enum_items.argtypes = [c_void_p]
alsa.snd_mixer_selem_get_enum_items.restype = c_int
alsa.snd_mixer_selem_get_enum_item_name.argtypes = [c_void_p, c_uint, c_size_t, c_char_p]
alsa.snd_mixer_selem_get_enum_item_name.restype = c_int
alsa.snd_mixer_selem_set_enum_item.argtypes = [c_void_p, c_int, c_uint]
alsa.snd_mixer_selem_set_enum_item.restype = c_int
alsa.snd_mixer_selem_has_playback_switch.argtypes = [c_void_p]
alsa.snd_mixer_selem_has_playback_switch.restype = c_int
alsa.snd_mixer_selem_set_playback_switch_all.argtypes = [c_void_p, c_int]
alsa.snd_mixer_selem_set_playback_switch_all.restype = c_int
alsa.snd_mixer_close.argtypes = [c_void_p]

handle = c_void_p()
if alsa.snd_mixer_open(byref(handle), 0) != 0:
    raise SystemExit(1)
if alsa.snd_mixer_attach(handle, b"hw:0") != 0:
    raise SystemExit(1)
alsa.snd_mixer_selem_register(handle, None, None)
alsa.snd_mixer_load(handle)

elem = alsa.snd_mixer_first_elem(handle)
while elem:
    raw = alsa.snd_mixer_selem_get_name(elem)
    name = raw.decode() if raw else ""
    if name == "Auto-Mute Mode" and alsa.snd_mixer_selem_is_enumerated(elem):
        for i in range(alsa.snd_mixer_selem_get_enum_items(elem)):
            buf = create_string_buffer(128)
            alsa.snd_mixer_selem_get_enum_item_name(elem, i, 127, buf)
            if buf.value.decode().lower() == "disabled":
                alsa.snd_mixer_selem_set_enum_item(elem, 0, i)
                break
    if name in ("Speaker", "Headphone", "Master", "Bass Speaker") and alsa.snd_mixer_selem_has_playback_switch(elem):
        alsa.snd_mixer_selem_set_playback_switch_all(elem, 1)
    elem = alsa.snd_mixer_elem_next(elem)

alsa.snd_mixer_close(handle)
